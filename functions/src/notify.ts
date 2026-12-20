/**
 * Sends customer and owner messages. Every customer message passes the
 * no-spam policy first; messages held by quiet hours wait in "outbox" and
 * are sent by the outbox job.
 *
 * Channels, all free unless you choose otherwise:
 * - Firebase push (free on the Spark plan) first.
 * - SMS from the shop's own Android phone (sms.ts) for the few kinds a
 *   customer is waiting for (SMS_KINDS), when push did not reach them, for
 *   example customers who use the website and have no app.
 * - WhatsApp Cloud API only if WHATSAPP_TOKEN and WHATSAPP_PHONE_ID are
 *   set (Meta charges for template messages, so it is off by default).
 */
import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { CustomerMessageState, decide, emptyState, MessageKind, recordSent } from "./messagePolicy";
import { sendSms } from "./sms";

const WHATSAPP_KINDS: ReadonlySet<MessageKind> = new Set(["bookingConfirmed", "receipt", "rebookingNudge", "birthday"]);

/** Kinds worth a text when push fails. Change with SMS_KINDS="a,b,c" (or "none"). */
export function smsKinds(env = process.env.SMS_KINDS): ReadonlySet<string> {
  const list = env === undefined || env.trim() === "" ? "queueAlert,bookingConfirmed,reminder" : env;
  return new Set(list.split(",").map((x) => x.trim()).filter((x) => x && x !== "none"));
}

export interface OutgoingMessage {
  kind: MessageKind;
  title: string;
  body: string;
  /** WhatsApp template name and its body parameters, if this kind uses WhatsApp. */
  whatsapp?: { template: string; params: string[] };
  data?: Record<string, string>;
  /** Owner's campaign with "also by SMS" ticked. */
  allowSms?: boolean;
}

async function pushTo(uid: string, title: string, body: string, data?: Record<string, string>): Promise<boolean> {
  const user = await getFirestore().doc(`users/${uid}`).get();
  const tokens: string[] = user.get("fcmTokens") ?? [];
  if (tokens.length === 0) return false;
  const res = await getMessaging().sendEachForMulticast({ tokens, notification: { title, body }, data });
  const dead = res.responses.flatMap((r, i) => (r.success ? [] : [tokens[i]]));
  if (dead.length) {
    await user.ref.update({ fcmTokens: tokens.filter((t) => !dead.includes(t)) });
  }
  return res.successCount > 0;
}

async function whatsappTo(phone: string, template: string, params: string[], language: string): Promise<boolean> {
  const token = process.env.WHATSAPP_TOKEN;
  const phoneId = process.env.WHATSAPP_PHONE_ID;
  if (!token || !phoneId || !phone) return false;
  const r = await fetch(`https://graph.facebook.com/v21.0/${phoneId}/messages`, {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      messaging_product: "whatsapp",
      to: phone.replace(/^\+/, ""),
      type: "template",
      template: {
        name: template,
        language: { code: language === "ur" ? "ur" : "en" },
        components: [{ type: "body", parameters: params.map((text) => ({ type: "text", text })) }],
      },
    }),
  });
  if (!r.ok) console.warn("WhatsApp send failed", r.status, await r.text());
  return r.ok;
}

/** Sends to a customer if the policy allows; otherwise queues or drops it. */
export async function messageCustomer(uid: string, msg: OutgoingMessage, now = Date.now()): Promise<string> {
  const db = getFirestore();
  const stateRef = db.doc(`messageState/${uid}`);
  const user = await db.doc(`users/${uid}`).get();
  const snap = await stateRef.get();
  const state: CustomerMessageState = {
    ...emptyState(),
    ...(snap.data() as Partial<CustomerMessageState> | undefined),
    promotionsOptIn: user.get("promotionsOptIn") ?? true,
  };
  const decision = decide(msg.kind, state, now);
  if (!decision.send) {
    if (decision.retryAt) {
      await db.collection("outbox").add({ uid, msg, sendAt: Timestamp.fromMillis(decision.retryAt) });
      return "queued";
    }
    return `skipped: ${decision.reason}`;
  }
  let sent = false;
  if (msg.whatsapp && WHATSAPP_KINDS.has(msg.kind)) {
    sent = await whatsappTo(user.get("phone"), msg.whatsapp.template, msg.whatsapp.params, user.get("language") ?? "en");
  }
  if (!sent || msg.kind === "bookingConfirmed") sent = (await pushTo(uid, msg.title, msg.body, msg.data)) || sent;
  if (!sent && (smsKinds().has(msg.kind) || msg.allowSms)) sent = await sendSms(user.get("phone") ?? "", `USTARA: ${msg.title}. ${msg.body}`);
  await stateRef.set(recordSent(msg.kind, state, now), { merge: true });
  return sent ? "sent" : "no channel";
}

/** Owner-only alerts: stored in "alerts" and pushed to every admin. */
export async function alertOwner(kind: string, message: string): Promise<void> {
  const db = getFirestore();
  await db.collection("alerts").add({ kind, message, createdAt: Timestamp.now() });
  const admins = await db.collection("users").where("role", "==", "admin").get();
  await Promise.all(admins.docs.map((d) => pushTo(d.id, "USTARA alert", message, { kind })));
}

/** Pushes and WhatsApps the owner (daily summary). */
export async function messageOwner(title: string, body: string): Promise<void> {
  const admins = await getFirestore().collection("users").where("role", "==", "admin").get();
  await Promise.all(
    admins.docs.map(async (d) => {
      await pushTo(d.id, title, body);
      await whatsappTo(d.get("phone"), process.env.WHATSAPP_SUMMARY_TEMPLATE || "daily_summary", [body], d.get("language") ?? "en");
    }),
  );
}
