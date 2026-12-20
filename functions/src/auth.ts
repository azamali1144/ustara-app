/**
 * Phone sign-in without paid Firebase SMS.
 *
 * 1. authStart { phone }   the server makes a 6-digit code and texts it from
 *                          the shop's Android phone (sms.ts). If the phone is
 *                          off, people who saved an email (the owner) can
 *                          ask for it by email instead: { phone, by: "email" }.
 * 2. authVerify { phone, code }  checks it and returns a Firebase custom
 *                          token; the app signs in with it (free on Spark)
 *                          and then calls onboard as before.
 *
 * Test numbers (no SMS sent): TEST_PHONES="+923001234567:123456,..."
 */
import { createHmac, randomInt, timingSafeEqual } from "node:crypto";
import { getAuth } from "firebase-admin/auth";
import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { sendMail, mailReady } from "./mail";
import { HttpsError, onCall } from "./platform/https";
import { normalizePkPhone, sendSms, smsReady } from "./sms";

const CODE_MINUTES = 10;
const MAX_TRIES = 5;
const RESEND_SECONDS = 45;
const PER_PHONE_PER_HOUR = 5;
const PER_IP_PER_HOUR = 20;

const db = () => getFirestore();

export function testPhones(env = process.env.TEST_PHONES ?? ""): Map<string, string> {
  const m = new Map<string, string>();
  for (const pair of env.split(",")) {
    const [p, c] = pair.split(":").map((x) => x?.trim());
    const phone = normalizePkPhone(p);
    if (phone && /^\d{6}$/.test(c ?? "")) m.set(phone, c!);
  }
  return m;
}

function secret(): string {
  return process.env.OTP_SECRET || process.env.FIREBASE_SERVICE_ACCOUNT || "ustara-local";
}

export function codeHash(phone: string, code: string): string {
  return createHmac("sha256", secret()).update(`${phone}:${code}`).digest("hex");
}

function sameHash(a: string, b: string): boolean {
  const x = Buffer.from(a, "hex");
  const y = Buffer.from(b, "hex");
  return x.length === y.length && timingSafeEqual(x, y);
}

/** Masks an email for the screen: a***@gmail.com */
export function maskEmail(e: string): string {
  const [user, domain] = e.split("@");
  return `${user.slice(0, 1)}***@${domain}`;
}

/** Counts events in the last hour; throws when over the limit. */
async function limit(key: string, max: number, now: number): Promise<void> {
  const ref = db().doc(`authLimits/${key}`);
  await db().runTransaction(async (t) => {
    const s = await t.get(ref);
    const recent = ((s.get("at") as number[] | undefined) ?? []).filter((x) => x > now - 3600_000);
    if (recent.length >= max) throw new HttpsError("resource-exhausted", "Too many codes. Please wait an hour and try again.");
    t.set(ref, { at: [...recent, now], expiresAt: Timestamp.fromMillis(now + 3600_000) });
  });
}

async function emailFor(phone: string): Promise<string> {
  const q = await db().collection("users").where("phone", "==", phone).limit(1).get();
  const e = String(q.docs[0]?.get("email") ?? "").trim();
  return /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(e) ? e : "";
}

export const authStart = onCall(async (req) => {
  const phone = normalizePkPhone(req.data?.phone);
  if (!phone) throw new HttpsError("invalid-argument", "Phone must look like 0300 1234567");
  const now = Date.now();
  const tests = testPhones();
  const ref = db().doc(`otp/${phone}`);

  if (tests.has(phone)) {
    await ref.set({ hash: codeHash(phone, tests.get(phone)!), expiresAt: Timestamp.fromMillis(now + CODE_MINUTES * 60_000), tries: 0, sentAt: now });
    return { sentBy: "test" };
  }

  const prev = await ref.get();
  if (prev.exists && now - (prev.get("sentAt") ?? 0) < RESEND_SECONDS * 1000) {
    throw new HttpsError("resource-exhausted", `Please wait ${RESEND_SECONDS} seconds before asking for a new code.`);
  }
  await limit(`ip_${(req.ip || "unknown").replace(/[^a-zA-Z0-9]/g, "_")}`, PER_IP_PER_HOUR, now);
  await limit(`phone_${phone.slice(1)}`, PER_PHONE_PER_HOUR, now);

  const code = String(randomInt(0, 1_000_000)).padStart(6, "0");
  await ref.set({ hash: codeHash(phone, code), expiresAt: Timestamp.fromMillis(now + CODE_MINUTES * 60_000), tries: 0, sentAt: now });

  const text = `USTARA code: ${code}\nValid ${CODE_MINUTES} minutes. Do not share it with anyone.`;
  const wantsEmail = req.data?.by === "email";
  if (!wantsEmail && (await sendSms(phone, text))) return { sentBy: "sms" };

  // SMS phone off or not set up: use the saved email, if there is one.
  const email = await emailFor(phone);
  if (email && mailReady()) {
    await sendMail(email, `USTARA sign-in code ${code}`, text);
    return { sentBy: "email", email: maskEmail(email) };
  }
  await ref.delete();
  if (!smsReady()) throw new HttpsError("failed-precondition", "Sign-in codes are not set up yet. Please message the shop on WhatsApp.");
  throw new HttpsError("unavailable", "Could not send the code right now. Please try again in a minute.");
});

export const authVerify = onCall(async (req) => {
  const phone = normalizePkPhone(req.data?.phone);
  const code = String(req.data?.code ?? "").replace(/\D/g, "");
  if (!phone || code.length !== 6) throw new HttpsError("invalid-argument", "Enter the 6-digit code");
  const ref = db().doc(`otp/${phone}`);
  const ok = await db().runTransaction(async (t) => {
    const s = await t.get(ref);
    if (!s.exists) throw new HttpsError("not-found", "Request a code first");
    if ((s.get("expiresAt") as Timestamp).toMillis() < Date.now()) {
      t.delete(ref);
      return "expired" as const;
    }
    const tries = (s.get("tries") ?? 0) + 1;
    if (sameHash(s.get("hash"), codeHash(phone, code))) {
      t.delete(ref);
      return "ok" as const;
    }
    if (tries >= MAX_TRIES) t.delete(ref);
    else t.update(ref, { tries });
    return "wrong" as const;
  });
  if (ok === "expired") throw new HttpsError("deadline-exceeded", "That code has expired. Request a new one.");
  if (ok === "wrong") throw new HttpsError("permission-denied", "Wrong code. Please check the SMS and try again.");

  // One Firebase account per phone number, the same one the app uses.
  const user = await getAuth()
    .getUserByPhoneNumber(phone)
    .catch(() => getAuth().createUser({ phoneNumber: phone }));
  const token = await getAuth().createCustomToken(user.uid);
  return { token };
});
