/**
 * Stage 3 server functions: memberships, deposits, Ask the shop, groom
 * packages and the door-camera people counter.
 */
import { FieldValue, getFirestore, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall, onRequest } from "firebase-functions/v2/https";
import { defineSecret } from "firebase-functions/params";

import { generateText } from "./ai";
import { messageCustomer } from "./notify";
import { formatRs, pkDayRange } from "./rules";
import { addMonth, shopStats, suggestedQuote } from "./scale";

const GEMINI_API_KEY = defineSecret("GEMINI_API_KEY");
const GROQ_API_KEY = defineSecret("GROQ_API_KEY");
const COUNTER_KEY = defineSecret("PEOPLE_COUNTER_KEY");

const db = () => getFirestore();
const str = (v: unknown, max = 200) => (typeof v === "string" ? v.trim().slice(0, max) : "");
const int = (v: unknown) => (typeof v === "number" && Number.isFinite(v) ? Math.round(v) : 0);
const METHODS = ["cash", "jazzCash", "easypaisa", "raast", "card"];

function need(req: { auth?: { uid: string; token: Record<string, unknown> } }, roles: string[]) {
  if (!req.auth) throw new HttpsError("unauthenticated", "Please sign in");
  const role = (req.auth.token.role as string | undefined) ?? "customer";
  if (!roles.includes(role)) throw new HttpsError("permission-denied", "Your role cannot do this");
  return { uid: req.auth.uid, role, branchId: (req.auth.token.branchId as string | undefined) ?? "main" };
}

// ---------------------------------------------------------------------------
// Memberships: the customer asks, the counter takes payment and starts it.

export const membership = onCall(async (req) => {
  const action = str(req.data?.action, 20);
  if (action === "request") {
    const me = need(req, ["customer"]);
    const plan = await db().doc(`membershipPlans/${str(req.data?.planId, 60)}`).get();
    if (!plan.exists || plan.get("active") === false) throw new HttpsError("not-found", "Plan not found");
    const user = await db().doc(`users/${me.uid}`).get();
    const ref = db().doc(`memberships/${me.uid}`);
    const existing = await ref.get();
    if (existing.get("status") === "active" && (existing.get("validUntil") as Timestamp).toMillis() > Date.now()) {
      throw new HttpsError("already-exists", "Membership already active");
    }
    await ref.set({
      planId: plan.id,
      status: "requested",
      customerName: user.get("name") ?? "",
      unlimitedBeard: plan.get("unlimitedBeard") ?? true,
      requestedAt: Timestamp.now(),
    });
    return {};
  }
  if (action === "activate") {
    const me = need(req, ["partner", "admin"]);
    const customerId = str(req.data?.customerId, 128);
    const method = METHODS.includes(str(req.data?.method, 20)) ? str(req.data?.method, 20) : "cash";
    const ref = db().doc(`memberships/${customerId}`);
    const m = await ref.get();
    if (m.get("status") !== "requested") throw new HttpsError("failed-precondition", "No membership request");
    const plan = await db().doc(`membershipPlans/${m.get("planId")}`).get();
    const now = Date.now();
    const batch = db().batch();
    batch.update(ref, {
      status: "active",
      cutsLeft: plan.get("cutsPerMonth") ?? 0,
      validUntil: Timestamp.fromMillis(addMonth(now)),
      activatedBy: me.uid,
      activatedAt: Timestamp.now(),
    });
    // The payment is money in at the counter (a bill with no barber).
    batch.create(db().collection("bills").doc(), {
      bookingId: null,
      customerId,
      customerName: m.get("customerName") ?? "",
      barberId: "",
      branchId: me.branchId,
      lines: [{ serviceId: "membership", name: plan.get("name"), price: plan.get("price") }],
      subtotal: plan.get("price"),
      discount: 0,
      total: plan.get("price"),
      tip: 0,
      method,
      createdAt: Timestamp.now(),
      createdBy: me.uid,
      voided: false,
    });
    await batch.commit();
    return {};
  }
  throw new HttpsError("invalid-argument", "Unknown action");
});

// ---------------------------------------------------------------------------
// Deposits from repeat no-shows

export const markDepositPaid = onCall(async (req) => {
  const me = need(req, ["partner", "admin"]);
  const ref = db().doc(`bookings/${str(req.data?.bookingId, 128)}`);
  const method = METHODS.includes(str(req.data?.method, 20)) ? str(req.data?.method, 20) : "jazzCash";
  await db().runTransaction(async (t) => {
    const b = await t.get(ref);
    if (!b.exists) throw new HttpsError("not-found", "Booking not found");
    const deposit = b.get("deposit") ?? 0;
    if (deposit <= 0 || b.get("depositPaid")) return;
    t.update(ref, { depositPaid: true });
    t.create(db().collection("bills").doc(), {
      bookingId: null,
      depositFor: ref.id,
      customerId: b.get("customerId"),
      customerName: b.get("customerName"),
      barberId: "",
      branchId: b.get("branchId") ?? me.branchId,
      lines: [{ serviceId: "deposit", name: "Booking deposit", price: deposit }],
      subtotal: deposit,
      discount: 0,
      total: deposit,
      tip: 0,
      method,
      createdAt: Timestamp.now(),
      createdBy: me.uid,
      voided: false,
    });
  });
  return {};
});

// ---------------------------------------------------------------------------
// Ask the shop: the AI sees only aggregated numbers, never names or phones
// of customers.

export const askShop = onCall({ secrets: [GEMINI_API_KEY, GROQ_API_KEY], timeoutSeconds: 60 }, async (req) => {
  need(req, ["admin"]);
  const question = str(req.data?.question, 300);
  if (!question) throw new HttpsError("invalid-argument", "Ask a question");
  const now = Date.now();
  const from = now - 30 * 86_400_000;
  const [recent, earlier, barbers] = await Promise.all([
    db().collection("bills").where("createdAt", ">=", Timestamp.fromMillis(from)).get(),
    db().collection("bills").where("createdAt", "<", Timestamp.fromMillis(from)).where("createdAt", ">=", Timestamp.fromMillis(from - 180 * 86_400_000)).select("customerId").get(),
    db().collection("barbers").get(),
  ]);
  const names = new Map(barbers.docs.map((d) => [d.id, d.get("name") as string]));
  const stats = shopStats(
    recent.docs.map((d) => ({
      barberName: names.get(d.get("barberId")) ?? "?",
      customerId: d.get("customerId"),
      total: d.get("total") ?? 0,
      createdAt: (d.get("createdAt") as Timestamp).toMillis(),
      voided: !!d.get("voided"),
      isService: !!d.get("barberId"),
    })),
    new Set(earlier.docs.map((d) => d.get("customerId") as string)),
  );
  const lang = str(req.data?.language, 5) === "ur" ? "Urdu" : "English";
  const answer = await generateText(
    `You answer the owner of USTARA barber shop in ${lang}, in 1 to 3 short sentences, using ONLY the JSON numbers given (last 30 days, Pakistan time, amounts in rupees).
If the numbers cannot answer the question, say what you can tell instead. Never invent numbers.`,
    `Numbers: ${JSON.stringify(stats)}\n\nQuestion: ${question}`,
  );
  return { answer: answer ?? `Last 30 days: ${formatRs(stats.sales)} from ${stats.cuts} cuts, ${stats.newCustomers} new customers.` };
});

// ---------------------------------------------------------------------------
// Groom and event packages

export const packageRequest = onCall({ secrets: [defineSecret("WHATSAPP_TOKEN")] }, async (req) => {
  const action = str(req.data?.action, 20);
  if (action === "request") {
    const me = need(req, ["customer"]);
    const pkg = await db().doc(`packages/${str(req.data?.packageId, 60)}`).get();
    if (!pkg.exists) throw new HttpsError("not-found", "Package not found");
    const date = Date.parse(str(req.data?.date, 40));
    const people = int(req.data?.people);
    if (!Number.isFinite(date) || date < Date.now() - 86_400_000) throw new HttpsError("invalid-argument", "Pick a future date");
    if (people < 1 || people > 20) throw new HttpsError("invalid-argument", "1 to 20 people");
    const user = await db().doc(`users/${me.uid}`).get();
    await db().collection("packageRequests").add({
      customerId: me.uid,
      customerName: user.get("name") ?? "",
      packageId: pkg.id,
      date: Timestamp.fromMillis(date),
      people,
      notes: str(req.data?.notes, 300),
      status: "requested",
      suggestedQuote: suggestedQuote(pkg.get("pricePerPerson") ?? 0, people),
      createdAt: Timestamp.now(),
    });
    return {};
  }
  const ref = db().doc(`packageRequests/${str(req.data?.id, 128)}`);
  const r = await ref.get();
  if (!r.exists) throw new HttpsError("not-found", "Request not found");
  if (action === "quote") {
    need(req, ["partner", "admin"]);
    const quote = Math.max(0, int(req.data?.quote));
    await ref.update({ status: "quoted", quote, quotedAt: Timestamp.now() });
    await messageCustomer(r.get("customerId"), {
      kind: "bookingConfirmed",
      title: "Your USTARA package quote",
      body: `Quote: ${formatRs(quote)} for ${r.get("people")} people. Open the app to accept.`,
    });
    return {};
  }
  if (action === "accept" || action === "decline") {
    const me = need(req, ["customer"]);
    if (r.get("customerId") !== me.uid || r.get("status") !== "quoted") throw new HttpsError("permission-denied", "Not your quote");
    await ref.update({ status: action === "accept" ? "confirmed" : "declined", answeredAt: Timestamp.now() });
    return {};
  }
  throw new HttpsError("invalid-argument", "Unknown action");
});

// ---------------------------------------------------------------------------
// Door camera people counter. Point the camera's HTTP push (or a small
// relay) at this URL with ?key=<PEOPLE_COUNTER_KEY>&in=<people> each time it
// counts; optional &branch=<id>.

export const peopleCount = onRequest({ secrets: [COUNTER_KEY], region: "asia-south1" }, async (req, res) => {
  if (!process.env.PEOPLE_COUNTER_KEY || req.query.key !== process.env.PEOPLE_COUNTER_KEY) {
    res.status(403).send("forbidden");
    return;
  }
  const people = Math.max(0, Math.min(50, parseInt(String(req.query.in ?? req.body?.in ?? "1"), 10) || 0));
  const branch = String(req.query.branch ?? "main").replace(/[^a-zA-Z0-9_-]/g, "").slice(0, 40) || "main";
  const { key } = pkDayRange(Date.now());
  const docId = branch === "main" ? key : `${branch}_${key}`;
  await db().doc(`footfall/${docId}`).set({ count: FieldValue.increment(people), branchId: branch, updatedAt: Timestamp.now() }, { merge: true });
  res.status(200).send("ok");
});
