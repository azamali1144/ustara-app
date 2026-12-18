/**
 * Stage 2 server functions: referrals, stock, review replies, smart
 * rebooking and the WhatsApp booking assistant.
 */
import { getAuth } from "firebase-admin/auth";
import { FieldValue, getFirestore, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall, onRequest } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { defineSecret } from "firebase-functions/params";

import { AssistantTool, generateText, runAssistant } from "./ai";
import { rebookNudge } from "./growth";
import { alertOwner, messageCustomer } from "./notify";
import { barberFreeAt, DEFAULT_SETTINGS, fastestBarber, formatRs, freeSlots, pkDayRange, Settings, withinOpeningHours } from "./rules";

const GEMINI_API_KEY = defineSecret("GEMINI_API_KEY");
const GROQ_API_KEY = defineSecret("GROQ_API_KEY");
const WHATSAPP_TOKEN = defineSecret("WHATSAPP_TOKEN");
const WHATSAPP_VERIFY_TOKEN = defineSecret("WHATSAPP_VERIFY_TOKEN");

const db = () => getFirestore();
const str = (v: unknown, max = 200) => (typeof v === "string" ? v.trim().slice(0, max) : "");
const int = (v: unknown) => (typeof v === "number" && Number.isFinite(v) ? Math.round(v) : 0);

async function settings(): Promise<Settings & { referralReward: number }> {
  const s = await db().doc("settings/shop").get();
  return { ...DEFAULT_SETTINGS, referralReward: 200, ...(s.data() as Partial<Settings> | undefined) };
}

function roleOf(token: Record<string, unknown> | undefined): string {
  return (token?.role as string | undefined) ?? "customer";
}

// ---------------------------------------------------------------------------
// Referrals: both people get the reward as credit on their next bill.

export const applyReferral = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Please sign in");
  if (roleOf(req.auth.token) !== "customer") throw new HttpsError("permission-denied", "Customers only");
  const code = str(req.data?.code, 20).toUpperCase();
  const s = await settings();
  // Codes are derived from name + id; store each customer's code on first use.
  const match = await db().collection("users").where("referralCode", "==", code).limit(1).get();
  if (match.empty || match.docs[0].id === req.auth.uid) throw new HttpsError("not-found", "Code not found");
  const referrerId = match.docs[0].id;
  const mineRef = db().doc(`loyalty/${req.auth.uid}`);
  const theirsRef = db().doc(`loyalty/${referrerId}`);
  await db().runTransaction(async (t) => {
    const mine = await t.get(mineRef);
    if (mine.get("referredBy") || (mine.get("visits") ?? 0) > 1) {
      throw new HttpsError("failed-precondition", "Referral codes are for new customers");
    }
    t.set(mineRef, { credit: FieldValue.increment(s.referralReward), referredBy: code }, { merge: true });
    t.set(theirsRef, { credit: FieldValue.increment(s.referralReward), referrals: FieldValue.increment(1) }, { merge: true });
  });
  return {};
});

// ---------------------------------------------------------------------------
// Stock

export const stockUpdate = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Please sign in");
  const role = roleOf(req.auth.token);
  if (role !== "partner" && role !== "admin") throw new HttpsError("permission-denied", "Partner or owner only");
  const itemId = str(req.data?.itemId, 128);
  if (!itemId) {
    const name = str(req.data?.name, 60);
    if (!name) throw new HttpsError("invalid-argument", "Name the item");
    await db().collection("stock").add({
      name,
      quantity: Math.max(0, int(req.data?.quantity)),
      reorderAt: Math.max(0, int(req.data?.reorderAt)),
      unit: str(req.data?.unit, 12),
    });
    return {};
  }
  const ref = db().doc(`stock/${itemId}`);
  let alert: string | null = null;
  await db().runTransaction(async (t) => {
    const s = await t.get(ref);
    if (!s.exists) throw new HttpsError("not-found", "Item not found");
    const before = s.get("quantity") as number;
    const after = Math.max(0, before + int(req.data?.delta));
    const reorderAt = s.get("reorderAt") as number;
    if (after <= reorderAt && before > reorderAt) alert = `${s.get("name")} is low: ${after} ${s.get("unit") ?? ""} left`;
    t.update(ref, { quantity: after, updatedAt: Timestamp.now(), updatedBy: req.auth!.uid });
  });
  if (alert) await alertOwner("lowStock", alert);
  return {};
});

// ---------------------------------------------------------------------------
// Review helper

export const draftReviewReply = onCall({ secrets: [GEMINI_API_KEY, GROQ_API_KEY] }, async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Please sign in");
  const role = roleOf(req.auth.token);
  if (role !== "partner" && role !== "admin") throw new HttpsError("permission-denied", "Partner or owner only");
  const review = str(req.data?.review, 2000);
  if (!review) throw new HttpsError("invalid-argument", "Paste a review");
  const lang = str(req.data?.language, 5) === "ur" ? "Urdu" : "English";
  const reply = await generateText(
    `You write short, warm replies from USTARA Barber Co. (a barber shop in Pakistan) to customer reviews, in ${lang}.
Thank them by first name if given. For complaints: apologise once, do not argue or make excuses, invite them to WhatsApp the shop so it can be put right. 2 to 3 sentences, no hashtags, no emojis.`,
    review,
  );
  return {
    reply:
      reply ??
      "Thank you for taking the time to write to us. We have shared this with the team, and we would like to hear more on WhatsApp so we can make your next visit even better.",
  };
});

// ---------------------------------------------------------------------------
// Smart rebooking: one nudge when the usual gap has passed, "we miss you"
// two weeks later. Runs daily at 11 am Pakistan time.

export const rebookingNudges = onSchedule(
  { schedule: "0 11 * * *", timeZone: "Asia/Karachi", secrets: [WHATSAPP_TOKEN] },
  async () => {
    const now = Date.now();
    const since = Timestamp.fromMillis(now - 180 * 86_400_000);
    const bills = await db().collection("bills").where("createdAt", ">=", since).get();
    const visits = new Map<string, number[]>();
    for (const b of bills.docs) {
      if (b.get("voided")) continue;
      const id = b.get("customerId") as string;
      if (id.startsWith("walkin-")) continue;
      visits.set(id, [...(visits.get(id) ?? []), (b.get("createdAt") as Timestamp).toMillis()]);
    }
    const upcoming = await db().collection("bookings").where("status", "==", "booked").where("start", ">=", Timestamp.fromMillis(now)).get();
    const hasUpcoming = new Set(upcoming.docs.map((d) => d.get("customerId") as string));
    for (const [uid, v] of visits) {
      const nudge = rebookNudge(v, now, hasUpcoming.has(uid));
      if (nudge === "none") continue;
      const user = await db().doc(`users/${uid}`).get();
      const name = (user.get("name") as string | undefined)?.split(" ")[0] ?? "";
      if (nudge === "reminder") {
        await messageCustomer(uid, {
          kind: "rebookingNudge",
          title: "Time for a fresh cut?",
          body: `${name ? `${name}, ` : ""}book again in one tap with the same barber.`,
          whatsapp: { template: "rebooking_nudge", params: [name] },
        });
      } else {
        await messageCustomer(uid, {
          kind: "promotion",
          title: "We miss you at USTARA",
          body: "Come back this week for a free hot towel with your cut.",
        });
      }
    }
  },
);

// ---------------------------------------------------------------------------
// WhatsApp booking assistant (WhatsApp Cloud API webhook).
// Answers prices, timings and location, books slots, and hands over to the
// partner when unsure. Replies within the customer's 24-hour window are free.

async function sendWhatsAppText(to: string, text: string): Promise<void> {
  const token = process.env.WHATSAPP_TOKEN;
  const phoneId = process.env.WHATSAPP_PHONE_ID;
  if (!token || !phoneId) return;
  await fetch(`https://graph.facebook.com/v21.0/${phoneId}/messages`, {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify({ messaging_product: "whatsapp", to, type: "text", text: { body: text.slice(0, 4000) } }),
  });
}

async function customerForPhone(phone: string, name: string): Promise<string> {
  const found = await db().collection("users").where("phone", "==", phone).limit(1).get();
  if (!found.empty) return found.docs[0].id;
  const u = await getAuth()
    .createUser({ phoneNumber: phone, displayName: name || undefined })
    .catch(async () => getAuth().getUserByPhoneNumber(phone));
  await db().doc(`users/${u.uid}`).set(
    { phone, name, role: "customer", language: "ur", promotionsOptIn: true, registeredAt: Timestamp.now(), registeredBy: "whatsapp" },
    { merge: true },
  );
  return u.uid;
}

function pkTime(ms: number): string {
  return new Date(ms).toLocaleString("en-PK", { timeZone: "Asia/Karachi", weekday: "short", day: "numeric", month: "short", hour: "numeric", minute: "2-digit" });
}

export const whatsappWebhook = onRequest(
  { secrets: [GEMINI_API_KEY, WHATSAPP_TOKEN, WHATSAPP_VERIFY_TOKEN], region: "asia-south1" },
  async (req, res) => {
    if (req.method === "GET") {
      const ok = req.query["hub.mode"] === "subscribe" && req.query["hub.verify_token"] === process.env.WHATSAPP_VERIFY_TOKEN;
      res.status(ok ? 200 : 403).send(ok ? String(req.query["hub.challenge"]) : "forbidden");
      return;
    }
    res.status(200).send("ok"); // acknowledge fast; Meta retries slow webhooks

    const change = req.body?.entry?.[0]?.changes?.[0]?.value;
    const msg = change?.messages?.[0];
    if (!msg || msg.type !== "text") return;
    const from: string = `+${msg.from}`;
    const name: string = change?.contacts?.[0]?.profile?.name ?? "";
    const text: string = str(msg.text?.body, 1000);

    const chatRef = db().doc(`chats/${msg.from}`);
    const chat = await chatRef.get();
    if (chat.get("needsHuman")) {
      await chatRef.set({ lastMessage: text, updatedAt: Timestamp.now() }, { merge: true });
      return; // a person is handling it
    }
    const history: { role: "user" | "model"; text: string }[] = [...(chat.get("history") ?? []), { role: "user", text }].slice(-12);

    const s = await settings();
    const services = await db().collection("services").where("active", "==", true).get();
    const serviceList = services.docs.map((d) => ({ id: d.id, name: d.get("nameEn"), price: d.get("price"), minutes: d.get("minutes") }));
    const barbersSnap = await db().collection("barbers").where("active", "==", true).get();
    const barbers = barbersSnap.docs.map((d) => ({ id: d.id, name: d.get("name") as string, active: true, onBreak: !!d.get("onBreak") }));
    const shop = (await db().doc("settings/shop").get()).data() ?? {};
    let handedOver = false;

    const minutesFor = (ids: string[]) => ids.reduce((m, id) => m + (serviceList.find((x) => x.id === id)?.minutes ?? 0), 0) || 30;
    const dayBookings = async (ms: number) => {
      const { start, end } = pkDayRange(ms);
      const q = await db().collection("bookings").where("start", ">=", Timestamp.fromMillis(start)).where("start", "<", Timestamp.fromMillis(end)).get();
      return q.docs.map((d) => ({ barberId: d.get("barberId") ?? null, start: (d.get("start") as Timestamp).toMillis(), minutes: d.get("minutes"), status: d.get("status") }));
    };

    const tools: AssistantTool[] = [
      {
        name: "find_slots",
        description: "Free booking times on a date (YYYY-MM-DD, Pakistan time) for the given services.",
        parameters: { type: "OBJECT", properties: { date: { type: "STRING" }, serviceIds: { type: "ARRAY", items: { type: "STRING" } } }, required: ["date", "serviceIds"] },
        run: async (a) => {
          const day = Date.parse(`${str(a.date, 10)}T12:00:00+05:00`);
          if (!Number.isFinite(day)) return { error: "bad date" };
          const ids = (a.serviceIds as string[]) ?? [];
          const slots = freeSlots(day, minutesFor(ids), barbers, await dayBookings(day), s, Date.now(), 30);
          return { slots: slots.slice(0, 12).map((t) => ({ iso: new Date(t).toISOString(), label: pkTime(t) })) };
        },
      },
      {
        name: "book_slot",
        description: "Book the customer at an ISO time from find_slots. Only after the customer clearly confirmed the time and services.",
        parameters: { type: "OBJECT", properties: { iso: { type: "STRING" }, serviceIds: { type: "ARRAY", items: { type: "STRING" } }, barberName: { type: "STRING" } }, required: ["iso", "serviceIds"] },
        run: async (a) => {
          const start = Date.parse(str(a.iso, 40));
          const ids = ((a.serviceIds as string[]) ?? []).filter((id) => serviceList.some((x) => x.id === id));
          if (!Number.isFinite(start) || start < Date.now() || ids.length === 0) return { error: "invalid time or services" };
          const minutes = minutesFor(ids);
          if (!withinOpeningHours(start, minutes, s)) return { error: "outside opening hours" };
          const wanted = barbers.find((b) => b.name.toLowerCase() === str(a.barberName, 40).toLowerCase())?.id ?? null;
          const customerId = await customerForPhone(from, name);
          const ref = db().collection("bookings").doc();
          await db().runTransaction(async (t) => {
            const { start: from0, end } = pkDayRange(start);
            const q = await t.get(db().collection("bookings").where("start", ">=", Timestamp.fromMillis(from0)).where("start", "<", Timestamp.fromMillis(end)));
            const existing = q.docs.map((d) => ({ barberId: d.get("barberId") ?? null, start: (d.get("start") as Timestamp).toMillis(), minutes: d.get("minutes"), status: d.get("status") }));
            const barberId = wanted ?? fastestBarber(start, minutes, barbers, existing);
            if (!barberId || !barberFreeAt(barberId, start, minutes, existing)) throw new Error("slot taken");
            t.create(ref, { customerId, customerName: name || from, serviceIds: ids, start: Timestamp.fromMillis(start), minutes, barberId, status: "booked", source: "whatsapp", notes: "", createdAt: Timestamp.now() });
          });
          return { booked: pkTime(start) };
        },
      },
      {
        name: "hand_over",
        description: "Pass the chat to the shop manager: complaints, group or groom packages, anything unsure.",
        parameters: { type: "OBJECT", properties: { reason: { type: "STRING" } }, required: ["reason"] },
        run: async () => {
          handedOver = true;
          return { ok: true };
        },
      },
    ];

    const today = pkDayRange(Date.now()).key;
    const system = `You are the WhatsApp assistant for USTARA Barber Co., a barber shop in Pakistan. Today is ${today} (Pakistan time).
Reply briefly in the customer's language (Urdu, Roman Urdu or English). Be warm and clear.
Opening hours ${s.openHour}:00 to ${s.closeHour}:00 every day. ${shop.address ? `Address: ${shop.address}.` : ""} ${shop.mapsLink ? `Map: ${shop.mapsLink}.` : ""}
Services and prices: ${serviceList.map((x) => `${x.id} = ${x.name} ${formatRs(x.price)} (${x.minutes} min)`).join("; ")}.
Barbers: ${barbers.map((b) => b.name).join(", ")}.
To book: agree the services and day, call find_slots, offer 2 or 3 times, and call book_slot only after the customer confirms one.
Never invent prices, times or offers. If unsure, for complaints, or for groom or group packages, call hand_over and say the manager will reply soon.`;

    let reply: string | null = null;
    try {
      reply = await runAssistant(system, history, tools);
    } catch (e) {
      console.warn("assistant failed", (e as Error).message);
    }
    if (!reply) handedOver = true;
    const finalReply = reply ?? "Thank you! Our manager will reply to you shortly.";
    await sendWhatsAppText(msg.from, finalReply);
    await chatRef.set(
      {
        customerName: name || from,
        phone: from,
        lastMessage: text,
        history: [...history, { role: "model", text: finalReply }].slice(-12),
        needsHuman: handedOver,
        updatedAt: Timestamp.now(),
      },
      { merge: true },
    );
  },
);
