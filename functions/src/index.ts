/**
 * USTARA server. Anything that moves money, stamps, limits or roles happens
 * here, after checking the caller's role from their token. Runs free on
 * Netlify Functions (see netlify/ and docs/SETUP.md); the database and
 * sign-in stay on Firebase's free Spark plan.
 */
import { getAuth } from "firebase-admin/auth";
import { FieldValue, getFirestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { CallableRequest, HttpsError, onCall } from "./platform/https";
import { onSchedule } from "./platform/scheduler";
import { defineSecret, defineString } from "./platform/params";
import { initAdmin } from "./platform/admin";
import { saveImage } from "./images";
import { seedIfEmpty } from "./seed";
import { ensureDatabaseSetup } from "./setup";
import { refreshPublicSite } from "./web";
import { loadOffer } from "./owner";
import { isHoliday, offerDiscount, offerUsable } from "./ownerRules";

import { logActivity } from "./activity";
import { INTENT_ROLES, interpret } from "./ai";
import { creditToUse, referralCode } from "./growth";
import { depositRequired, membershipCover } from "./scale";
import { alertOwner, messageCustomer, messageOwner } from "./notify";
import { recordVisit, emptyState, CustomerMessageState } from "./messagePolicy";
import {
  addVisit,
  barberFreeAt,
  checkDiscount,
  DEFAULT_SETTINGS,
  expectedCash,
  fastestBarber,
  formatRs,
  freeCutValue,
  Interval,
  pkDayRange,
  Role,
  Settings,
  withinOpeningHours,
  dailySummaryText,
} from "./rules";

initAdmin();

const db = getFirestore();
const OWNER_PHONE = defineString("OWNER_PHONE", { description: "Owner's phone in +92 format; signs in as admin" });
const GEMINI_API_KEY = defineSecret("GEMINI_API_KEY");
const GROQ_API_KEY = defineSecret("GROQ_API_KEY");
const WHATSAPP_TOKEN = defineSecret("WHATSAPP_TOKEN");
const MSG_SECRETS = [WHATSAPP_TOKEN];

// ---------------------------------------------------------------------------
// Helpers

interface Caller {
  uid: string;
  role: Role;
  barberId: string | null;
  name: string;
  /** The owner's uid when the owner is acting for this person. */
  byOwner?: string;
}

async function caller(req: CallableRequest, allowed?: Role[]): Promise<Caller> {
  if (!req.auth) throw new HttpsError("unauthenticated", "Please sign in");
  const role = ((req.auth.token.role as Role | undefined) ?? "customer") as Role;
  // Backoffice "Act as": the owner may do anything a barber, partner or
  // customer can, saved for that person and marked as done by the owner.
  const onBehalfOf = str(req.data?.onBehalfOf, 128);
  if (onBehalfOf && role === "admin") {
    const target = await db.doc(`users/${onBehalfOf}`).get();
    if (!target.exists) throw new HttpsError("not-found", "No such person");
    const targetRole = (target.get("role") ?? "customer") as Role;
    if (targetRole === "admin") throw new HttpsError("invalid-argument", "Already the owner");
    if (allowed && !allowed.includes(targetRole)) throw new HttpsError("permission-denied", "Their role cannot do this");
    return { uid: onBehalfOf, role: targetRole, barberId: target.get("barberId") ?? null, name: target.get("name") ?? "", byOwner: req.auth.uid };
  }
  if (allowed && !allowed.includes(role)) throw new HttpsError("permission-denied", "Your role cannot do this");
  const user = await db.doc(`users/${req.auth.uid}`).get();
  return { uid: req.auth.uid, role, barberId: (req.auth.token.barberId as string | undefined) ?? null, name: user.get("name") ?? "" };
}

async function settings(): Promise<Settings> {
  const s = await db.doc("settings/shop").get();
  return { ...DEFAULT_SETTINGS, ...(s.data() as Partial<Settings> | undefined) };
}

function str(v: unknown, max = 200): string {
  return typeof v === "string" ? v.trim().slice(0, max) : "";
}
function int(v: unknown): number {
  return typeof v === "number" && Number.isFinite(v) ? Math.round(v) : 0;
}

async function servicesById(ids: unknown): Promise<{ id: string; nameEn: string; price: number; minutes: number }[]> {
  if (!Array.isArray(ids) || ids.length === 0 || ids.length > 8) throw new HttpsError("invalid-argument", "Choose services");
  const snaps = await db.getAll(...ids.map((id) => db.doc(`services/${str(id, 40)}`)));
  return snaps.map((s) => {
    if (!s.exists || s.get("active") === false) throw new HttpsError("invalid-argument", `Unknown service ${s.id}`);
    return { id: s.id, nameEn: s.get("nameEn"), price: s.get("price"), minutes: s.get("minutes") };
  });
}

async function dayBookings(t: Transaction | null, start: number): Promise<Interval[]> {
  const { start: from, end } = pkDayRange(start);
  const q = db
    .collection("bookings")
    .where("start", ">=", Timestamp.fromMillis(from))
    .where("start", "<", Timestamp.fromMillis(end));
  const snap = t ? await t.get(q) : await q.get();
  return snap.docs.map((d) => ({
    barberId: d.get("barberId") ?? null,
    start: (d.get("start") as Timestamp).toMillis(),
    minutes: d.get("minutes"),
    status: d.get("status"),
  }));
}

async function activeBarbers() {
  const snap = await db.collection("barbers").where("active", "==", true).get();
  return snap.docs.map((d) => ({
    id: d.id,
    name: d.get("name") as string,
    active: true,
    onBreak: !!d.get("onBreak"),
    branchId: (d.get("branchId") as string | undefined) ?? "main",
  }));
}

async function addApproval(type: string, summary: string, by: Caller, extra: Record<string, unknown> = {}) {
  await db.collection("approvals").add({
    type,
    summary,
    requestedBy: by.name,
    requestedByUid: by.uid,
    status: "pending",
    createdAt: Timestamp.now(),
    ...extra,
  });
}

// ---------------------------------------------------------------------------
// Accounts and roles

/** Called after phone sign-in. Creates the profile, applies a staff invite or the owner phone. */
export const onboard = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Please sign in");
  const uid = req.auth.uid;
  const phone = (req.auth.token.phone_number as string | undefined) ?? "";
  const ref = db.doc(`users/${uid}`);
  const existing = await ref.get();
  let role: Role = existing.get("role") ?? "customer";
  let barberId: string | null = existing.get("barberId") ?? null;
  let name = str(req.data?.name, 60) || existing.get("name") || "";

  const invite = phone ? await db.doc(`staffInvites/${phone}`).get() : null;
  if (phone && phone === OWNER_PHONE.value()) {
    role = "admin";
  } else if (invite?.exists) {
    role = invite.get("role");
    barberId = invite.get("barberId") ?? null;
    name = name || invite.get("name") || "";
    await invite.ref.delete();
  }
  await ref.set(
    {
      phone,
      name,
      role,
      barberId,
      language: existing.get("language") ?? "en",
      promotionsOptIn: existing.get("promotionsOptIn") ?? true,
      referralCode: existing.get("referralCode") ?? referralCode(name, uid),
      // First sign-in: when and how they joined, for the owner's Insights.
      ...(existing.get("registeredAt") ? {} : { registeredAt: Timestamp.now(), registeredBy: req.data?.channel === "web" ? "web" : "app" }),
    },
    { merge: true },
  );
  await getAuth().setCustomUserClaims(uid, { role, barberId });
  // First owner sign-in sets up the shop (prices, hours, plans) and the website.
  if (role === "admin") {
    await ensureDatabaseSetup().catch((e) => console.error("Database rules not published", e));
    if (await seedIfEmpty()) await refreshPublicSite().catch(() => undefined);
  }
  return { role };
});

/** Owner adds any staff; partner may add barbers. The person signs in with that phone. */
export const inviteStaff = onCall(async (req) => {
  const me = await caller(req, ["admin", "partner"]);
  const phone = str(req.data?.phone, 20);
  const role = str(req.data?.role, 20) as Role;
  const name = str(req.data?.name, 60);
  if (!/^\+92\d{10}$/.test(phone)) throw new HttpsError("invalid-argument", "Phone must look like 0300 1234567");
  if (!["barber", "partner", "admin"].includes(role)) throw new HttpsError("invalid-argument", "Unknown role");
  if (me.role === "partner" && role !== "barber") throw new HttpsError("permission-denied", "Partner can add barbers only");
  if (!name) throw new HttpsError("invalid-argument", "Name is required");
  let barberId: string | null = null;
  if (role === "barber" || role === "partner") {
    // The partner also cuts hair, so both get a chair: the next free number.
    const all = await db.collection("barbers").where("active", "==", true).get();
    const next = all.docs.reduce((m, d) => Math.max(m, (d.get("chair") as number) ?? 0), 0) + 1;
    const chair = int(req.data?.chair) > 0 ? int(req.data?.chair) : next;
    const b = await db.collection("barbers").add({ name, chair, active: true, onBreak: false, rating: 0, branchId: "main" });
    barberId = b.id;
  }
  await db.doc(`staffInvites/${phone}`).set({ role, name, barberId, invitedBy: me.uid, createdAt: Timestamp.now() });
  return { barberId };
});

/** Removing someone cuts their access immediately. */
export const removeStaff = onCall(async (req) => {
  await caller(req, ["admin"]);
  const uid = str(req.data?.uid, 128);
  const user = await db.doc(`users/${uid}`).get();
  if (user.get("barberId")) await db.doc(`barbers/${user.get("barberId")}`).update({ active: false });
  await user.ref.update({ role: "customer", barberId: null });
  await getAuth().setCustomUserClaims(uid, { role: "customer" });
  await getAuth().revokeRefreshTokens(uid);
  return {};
});

// ---------------------------------------------------------------------------
// Attendance: "I'm in", "I'm leaving", breaks, and a quiet "seen" when the
// app opens at the shop. The first and last of these each day are the
// arrival and leaving times, so attendance works without taps too.

export const presence = onCall(async (req) => {
  const me = await caller(req, ["barber", "partner"]);
  const kind = str(req.data?.kind, 20);
  if (!["checkIn", "checkOut", "breakStart", "breakEnd", "seen"].includes(kind)) throw new HttpsError("invalid-argument", "Unknown");
  if (kind === "breakStart" || kind === "breakEnd") {
    if (me.barberId) await db.doc(`barbers/${me.barberId}`).update({ onBreak: kind === "breakStart" });
  }
  await logActivity(me, kind, { note: str(req.data?.note, 120) });
  return {};
});

// ---------------------------------------------------------------------------
// Bookings and queue

export const createBooking = onCall({ secrets: MSG_SECRETS }, async (req) => {
  const me = await caller(req);
  const start = Date.parse(str(req.data?.start, 40));
  if (!Number.isFinite(start) || start < Date.now() - 5 * 60_000) throw new HttpsError("invalid-argument", "Pick a future time");
  const services = await servicesById(req.data?.serviceIds);
  const minutes = services.reduce((s, x) => s + x.minutes, 0) || 30;
  const s = await settings();
  if (!withinOpeningHours(start, minutes, s)) throw new HttpsError("invalid-argument", "Outside opening hours");
  if (isHoliday(start, s.holidays)) throw new HttpsError("invalid-argument", "The shop is closed that day");
  const barbers = await activeBarbers();
  // Offer code typed by the customer; checked again when the bill is made.
  const offerCode = str(req.data?.offerCode, 20) ? (await loadOffer(str(req.data?.offerCode, 20))) : null;
  if (str(req.data?.offerCode, 20) && (!offerCode || !offerUsable(offerCode, Date.now()).ok)) throw new HttpsError("failed-precondition", "That offer code can't be used");
  const wanted = str(req.data?.barberId, 60) || null;
  const family = str(req.data?.forFamilyMember, 60) || null;
  // Customers who missed 2 bookings pay a small advance to hold the next one.
  const noShows: number = (await db.doc(`users/${me.uid}`).get()).get("noShows") ?? 0;
  const deposit = depositRequired(noShows, s.noShowsForDeposit ?? 2) ? (s.depositAmount ?? 300) : 0;

  const ref = db.collection("bookings").doc();
  await db.runTransaction(async (t) => {
    const existing = await dayBookings(t, start);
    const barberId = wanted ?? fastestBarber(start, minutes, barbers, existing);
    if (!barberId || !barbers.some((b) => b.id === barberId) || !barberFreeAt(barberId, start, minutes, existing)) {
      throw new HttpsError("already-exists", "That time was just taken. Please pick another slot.");
    }
    t.create(ref, {
      customerId: me.uid,
      customerName: family ? `${family} (${me.name})` : me.name,
      serviceIds: services.map((x) => x.id),
      start: Timestamp.fromMillis(start),
      minutes,
      barberId,
      branchId: barbers.find((b) => b.id === barberId)?.branchId ?? "main",
      deposit,
      depositPaid: false,
      status: "booked",
      source: req.data?.channel === "web" ? "web" : "app",
      notes: str(req.data?.notes, 300),
      forFamilyMember: family,
      offerCode: offerCode?.code ?? null,
      createdAt: Timestamp.now(),
    });
  });
  const when = new Date(start).toLocaleString("en-PK", { timeZone: "Asia/Karachi", weekday: "short", hour: "numeric", minute: "2-digit" });
  await messageCustomer(me.uid, {
    kind: "bookingConfirmed",
    title: "Booking confirmed",
    body: deposit > 0 ? `See you ${when} at USTARA. Please pay the ${formatRs(deposit)} advance at the counter or by JazzCash to hold it.` : `See you ${when} at USTARA.`,
    whatsapp: { template: "booking_confirmed", params: [me.name, when] },
    data: { bookingId: ref.id },
  });
  return { id: ref.id, deposit };
});

export const joinQueue = onCall(async (req) => {
  const me = await caller(req);
  const services = await servicesById(req.data?.serviceIds);
  const atCounter = !!req.data?.customerName;
  let customerId = me.uid;
  let customerName = me.name;
  if (atCounter) {
    if (!["partner", "admin", "barber"].includes(me.role)) throw new HttpsError("permission-denied", "Counter only");
    customerName = str(req.data.customerName, 60);
    const phone = str(req.data.customerPhone, 20);
    if (/^\+92\d{10}$/.test(phone)) {
      // Register the walk-in so they can be brought back; the app links on first sign-in.
      const found = await db.collection("users").where("phone", "==", phone).limit(1).get();
      if (!found.empty) {
        customerId = found.docs[0].id;
      } else {
        const u = await getAuth()
          .createUser({ phoneNumber: phone, displayName: customerName })
          .catch(async () => getAuth().getUserByPhoneNumber(phone));
        customerId = u.uid;
        await db.doc(`users/${u.uid}`).set({ phone, name: customerName, role: "customer", language: "ur", promotionsOptIn: true, registeredAt: Timestamp.now(), registeredBy: me.uid }, { merge: true });
      }
    } else {
      customerId = `walkin-${Date.now()}`;
    }
  }
  const ref = await db.collection("bookings").add({
    customerId,
    customerName,
    serviceIds: services.map((x) => x.id),
    start: Timestamp.now(),
    minutes: services.reduce((s, x) => s + x.minutes, 0) || 30,
    barberId: str(req.data?.barberId, 60) || null,
    status: "queued",
    source: atCounter ? "counter" : "walkIn",
    queuedAt: Timestamp.now(),
    notes: "",
  });
  if (atCounter) await logActivity(me, "walkIn", { bookingId: ref.id, customerName, serviceIds: services.map((x) => x.id) });
  return { id: ref.id };
});

const TRANSITIONS: Record<string, string[]> = {
  booked: ["inChair", "cancelled", "noShow", "done"],
  queued: ["inChair", "cancelled", "noShow", "done"],
  inChair: ["done", "cancelled"],
};

export const setBookingStatus = onCall(async (req) => {
  const me = await caller(req);
  const status = str(req.data?.status, 20);
  const ref = db.doc(`bookings/${str(req.data?.bookingId, 128)}`);
  const s = await settings();
  let info: Record<string, unknown> = {};
  await db.runTransaction(async (t) => {
    const b = await t.get(ref);
    if (!b.exists) throw new HttpsError("not-found", "Booking not found");
    if (!(TRANSITIONS[b.get("status")] ?? []).includes(status)) throw new HttpsError("failed-precondition", "Not allowed now");
    info = {
      bookingId: ref.id,
      customerName: b.get("customerName"),
      serviceIds: b.get("serviceIds"),
      forBarberId: b.get("barberId") ?? me.barberId ?? null,
      waitedMinutes: status === "inChair" ? Math.round((Date.now() - ((b.get("queuedAt") ?? b.get("start")) as Timestamp).toMillis()) / 60_000) : undefined,
      minutes: status === "done" && b.get("startedAt") ? Math.round((Date.now() - (b.get("startedAt") as Timestamp).toMillis()) / 60_000) : undefined,
    };
    if (me.role === "customer") {
      if (b.get("customerId") !== me.uid || status !== "cancelled") throw new HttpsError("permission-denied", "Not your booking");
      const start = (b.get("start") as Timestamp).toMillis();
      if (b.get("status") === "booked" && start - Date.now() < s.cancelCutoffHours * 3600_000) {
        throw new HttpsError("failed-precondition", `Bookings can be cancelled up to ${s.cancelCutoffHours} hours before.`);
      }
    }
    if (me.role === "barber" && b.get("barberId") && b.get("barberId") !== me.barberId) {
      throw new HttpsError("permission-denied", "Not your client");
    }
    const update: Record<string, unknown> = { status, updatedAt: Timestamp.now(), updatedBy: me.uid };
    if (status === "inChair") {
      update.startedAt = Timestamp.now();
      if (!b.get("barberId")) update.barberId = me.barberId;
    }
    if (status === "done") update.finishedAt = Timestamp.now();
    t.update(ref, update);
  });
  if (status === "noShow") {
    const b = await ref.get();
    await db.doc(`users/${b.get("customerId")}`).set({ noShows: FieldValue.increment(1) }, { merge: true }).catch(() => undefined);
  }
  const kind = { inChair: "clientStart", done: "clientDone", noShow: "noShow", cancelled: "cancel" }[status];
  if (kind && me.role !== "customer") await logActivity(me, kind, info);
  if (status !== "done") await alertNextInLine().catch((e) => console.warn("queue alert failed", e));
  return {};
});

/**
 * "Nearly your turn": once someone takes a chair or leaves the line, the next
 * two people waiting get one message each (push, or a free SMS from the shop
 * phone when they have no app).
 */
async function alertNextInLine(): Promise<void> {
  const { start } = pkDayRange(Date.now());
  const line = await db.collection("bookings").where("status", "==", "queued").where("start", ">=", Timestamp.fromMillis(start)).get();
  const next = line.docs
    .sort((a, b) => ((a.get("queuedAt") ?? a.get("start")) as Timestamp).toMillis() - ((b.get("queuedAt") ?? b.get("start")) as Timestamp).toMillis())
    .slice(0, 2);
  for (const b of next) {
    const uid = String(b.get("customerId") ?? "");
    if (b.get("queueAlerted") || !uid || uid.startsWith("walkin-")) continue;
    await b.ref.update({ queueAlerted: true });
    await messageCustomer(uid, { kind: "queueAlert", title: "Nearly your turn", body: "You're next in line at USTARA. Please come to the shop now." });
  }
}

export const moveBooking = onCall(async (req) => {
  const me = await caller(req, ["partner", "admin"]);
  const ref = db.doc(`bookings/${str(req.data?.bookingId, 128)}`);
  const barberId = str(req.data?.barberId, 60);
  await db.runTransaction(async (t) => {
    const b = await t.get(ref);
    if (!b.exists) throw new HttpsError("not-found", "Booking not found");
    if (b.get("status") === "booked") {
      const start = (b.get("start") as Timestamp).toMillis();
      const others = (await dayBookings(t, start)).filter((x) => !(x.start === start && x.barberId === b.get("barberId")));
      if (!barberFreeAt(barberId, start, b.get("minutes"), others)) throw new HttpsError("already-exists", "That barber is busy then");
    }
    t.update(ref, { barberId });
  });
  const moved = await ref.get();
  await logActivity(me, "move", { bookingId: ref.id, customerName: moved.get("customerName"), forBarberId: barberId });
  return {};
});

// ---------------------------------------------------------------------------
// Billing, stamps and receipts

export const completeService = onCall({ secrets: MSG_SECRETS }, async (req) => {
  const me = await caller(req, ["barber", "partner", "admin"]);
  const s = await settings();
  const services = await servicesById(req.data?.serviceIds);
  const discount = Math.max(0, int(req.data?.discount));
  const tip = Math.max(0, int(req.data?.tip));
  const method = str(req.data?.method, 20) || "cash";
  if (!["cash", "jazzCash", "easypaisa", "raast", "card"].includes(method)) throw new HttpsError("invalid-argument", "Unknown payment");
  const decision = checkDiscount(me.role, discount, s);
  if (decision === "notAllowed") throw new HttpsError("permission-denied", "Only the partner or owner can give a discount");

  const bookingRef = db.doc(`bookings/${str(req.data?.bookingId, 128)}`);
  const billRef = db.collection("bills").doc();
  let customerId = "";
  let customerName = "";
  let servedBy: string | null = null;
  let total = 0;
  let card = { stamps: 0, freeCuts: 0, visits: 0 };
  let offerOff = 0;
  await db.runTransaction(async (t) => {
    const b = await t.get(bookingRef);
    if (!b.exists) throw new HttpsError("not-found", "Booking not found");
    if (b.get("billId")) throw new HttpsError("already-exists", "Already billed");
    if (me.role === "barber" && b.get("barberId") && b.get("barberId") !== me.barberId) {
      throw new HttpsError("permission-denied", "Not your client");
    }
    customerId = b.get("customerId");
    customerName = b.get("customerName");
    servedBy = b.get("barberId") ?? me.barberId ?? null;
    const loyaltyRef = db.doc(`loyalty/${customerId}`);
    const l = await t.get(loyaltyRef);
    card = { stamps: l.get("stamps") ?? 0, freeCuts: l.get("freeCuts") ?? 0, visits: l.get("visits") ?? 0 };
    const credit: number = l.get("credit") ?? 0;
    const memberRef = db.doc(`memberships/${customerId}`);
    const m = await t.get(memberRef);
    const lines = services.map((x) => ({ serviceId: x.id, name: x.nameEn, price: x.price }));
    const cover = membershipCover(
      lines,
      m.exists
        ? {
            status: m.get("status"),
            cutsLeft: m.get("cutsLeft") ?? 0,
            validUntil: (m.get("validUntil") as Timestamp | undefined)?.toMillis() ?? null,
            unlimitedBeard: !!m.get("unlimitedBeard"),
          }
        : null,
      Date.now(),
    );
    // A paid deposit was already counted as its own bill, so take it off here.
    const depositPaid: number = b.get("depositPaid") ? (b.get("deposit") ?? 0) : 0;
    // Offer code from the booking: applied automatically, inside the owner's rules.
    const offer = b.get("offerCode") ? await loadOffer(String(b.get("offerCode")), t) : null;
    const offerOk = !!offer && offerUsable(offer, Date.now()).ok;
    const redeem = req.data?.useFreeCut === true && card.freeCuts > 0 && cover.cutsUsed === 0;
    const freeValue = redeem ? freeCutValue(lines) : 0;
    const subtotal = lines.reduce((sum, x) => sum + x.price, 0);
    offerOff = offerOk ? offerDiscount(offer!, Math.max(0, subtotal - cover.covered - freeValue)) : 0;
    const before = discount + offerOff + freeValue + cover.covered + depositPaid;
    const creditUsed = req.data?.useCredit === false ? 0 : creditToUse(credit, subtotal, before);
    const totalDiscount = Math.min(subtotal, before + creditUsed);
    total = subtotal - totalDiscount;
    t.create(billRef, {
      bookingId: bookingRef.id,
      customerId,
      customerName,
      barberId: b.get("barberId") ?? me.barberId ?? "",
      branchId: b.get("branchId") ?? "main",
      lines,
      subtotal,
      discount: totalDiscount,
      total,
      tip,
      method,
      freeCutRedeemed: redeem,
      creditUsed,
      membershipCovered: cover.covered,
      depositApplied: depositPaid,
      offerCode: offerOk ? offer!.code : null,
      offerDiscount: offerOff,
      discountApproval: decision === "needsApproval" ? "pending" : null,
      discountReason: str(req.data?.discountReason, 200),
      paymentRef: str(req.data?.paymentRef, 60),
      createdAt: Timestamp.now(),
      createdBy: me.uid,
      voided: false,
    });
    t.update(bookingRef, { status: "done", billId: billRef.id, finishedAt: b.get("finishedAt") ?? Timestamp.now() });
    if (cover.cutsUsed > 0) t.update(memberRef, { cutsLeft: FieldValue.increment(-cover.cutsUsed) });
    if (offerOk && offerOff > 0) t.update(db.doc(`offers/${offer!.code}`), { uses: FieldValue.increment(1) });
    card = addVisit(card, s.stampsForFreeCut, redeem);
    t.set(loyaltyRef, { ...card, credit: credit - creditUsed, lastVisitAt: Timestamp.now() }, { merge: true });
  });

  await logActivity(me, "payment", {
    bookingId: bookingRef.id,
    billId: billRef.id,
    customerName,
    forBarberId: servedBy,
    serviceIds: services.map((x) => x.id),
    amount: total,
    method,
    discount,
  });
  if (decision === "needsApproval") {
    await addApproval("discount", `${me.name}: ${formatRs(discount)} discount for ${customerName}`, me, {
      amount: discount,
      reason: str(req.data?.discountReason, 200),
      refId: billRef.id,
    });
    await alertOwner("discountOverLimit", `${me.name} gave ${formatRs(discount)} off (limit ${formatRs(s.partnerDiscountLimit)})`);
  }

  // Receipt and thank-you in one message; the visit pauses promotions for 7 days.
  if (!customerId.startsWith("walkin-")) {
    const stateRef = db.doc(`messageState/${customerId}`);
    const st = { ...emptyState(), ...((await stateRef.get()).data() as Partial<CustomerMessageState> | undefined) };
    await stateRef.set(recordVisit(st, Date.now()), { merge: true });
    const stampsLeft = s.stampsForFreeCut - card.stamps;
    await messageCustomer(customerId, {
      kind: "receipt",
      title: "Thank you for visiting USTARA",
      body: `Paid ${formatRs(total)}. ${card.freeCuts > 0 ? "You have a free cut ready!" : `${stampsLeft} more visits to a free cut.`}`,
      whatsapp: { template: "receipt_thanks", params: [customerName, formatRs(total), String(stampsLeft)] },
      data: { billId: billRef.id },
    });
  }
  return { id: billRef.id };
});

export const voidBill = onCall(async (req) => {
  const me = await caller(req, ["barber", "partner", "admin"]);
  const s = await settings();
  const ref = db.doc(`bills/${str(req.data?.billId, 128)}`);
  const reason = str(req.data?.reason, 200);
  const bill = await ref.get();
  if (!bill.exists || bill.get("voided")) throw new HttpsError("not-found", "Bill not found");
  const ageMin = (Date.now() - (bill.get("createdAt") as Timestamp).toMillis()) / 60_000;
  const ownRecent = me.role === "barber" && bill.get("barberId") === me.barberId && ageMin < s.barberEditWindowMinutes;
  const label = `${bill.get("customerName")} (${formatRs(bill.get("total"))})`;
  await logActivity(me, "voidBill", { billId: ref.id, customerName: bill.get("customerName"), amount: bill.get("total"), note: reason });
  if (me.role === "admin" || ownRecent) {
    await ref.update({ voided: true, voidedBy: me.uid, voidReason: reason, voidedAt: Timestamp.now() });
    await alertOwner("billDeleted", `Bill for ${label} deleted by ${me.name}: ${reason}`);
    return { status: "voided" };
  }
  await addApproval("deleteBill", `${me.name} asks to delete bill for ${label}`, me, { amount: bill.get("total"), reason, refId: ref.id });
  return { status: "requested" };
});

export const rateVisit = onCall(async (req) => {
  const me = await caller(req);
  const stars = Math.min(5, Math.max(1, int(req.data?.stars)));
  const booking = await db.doc(`bookings/${str(req.data?.bookingId, 128)}`).get();
  if (!booking.exists || booking.get("customerId") !== me.uid) throw new HttpsError("permission-denied", "Not your visit");
  const comment = str(req.data?.comment, 500);
  await db.doc(`ratings/${booking.id}`).set({
    customerId: me.uid,
    customerName: me.name,
    barberId: booking.get("barberId"),
    stars,
    comment,
    createdAt: Timestamp.now(),
  });
  if (booking.get("barberId")) {
    const barber = db.doc(`barbers/${booking.get("barberId")}`);
    await db.runTransaction(async (t) => {
      const b = await t.get(barber);
      const n = (b.get("ratingCount") ?? 0) + 1;
      const avg = ((b.get("rating") ?? 0) * (n - 1) + stars) / n;
      t.update(barber, { rating: Math.round(avg * 10) / 10, ratingCount: n });
    });
  }
  // 1 or 2 stars reach the owner before the partner.
  if (stars <= 2) await alertOwner("lowRating", `${stars} stars from ${me.name}${comment ? `: "${comment}"` : ""}`);
  return { review: stars >= 4 };
});

// ---------------------------------------------------------------------------
// Cash drawer

export const openDrawer = onCall(async (req) => {
  const me = await caller(req, ["partner", "admin"]);
  const { key } = pkDayRange(Date.now());
  const ref = db.doc(`cash/${key}`);
  await db.runTransaction(async (t) => {
    if ((await t.get(ref)).exists) throw new HttpsError("already-exists", "Drawer already opened today");
    t.create(ref, { openingCash: Math.max(0, int(req.data?.openingCash)), openedBy: me.name, openedAt: Timestamp.now() });
  });
  await logActivity(me, "cashOpen", { amount: Math.max(0, int(req.data?.openingCash)) });
  return {};
});

export const closeDrawer = onCall(async (req) => {
  const me = await caller(req, ["partner", "admin"]);
  const s = await settings();
  const { start, end, key } = pkDayRange(Date.now());
  const ref = db.doc(`cash/${key}`);
  const open = await ref.get();
  if (!open.exists) throw new HttpsError("failed-precondition", "Open the drawer first");
  if (open.get("closedAt")) throw new HttpsError("failed-precondition", "Already closed");
  const bills = await db
    .collection("bills")
    .where("createdAt", ">=", Timestamp.fromMillis(start))
    .where("createdAt", "<", Timestamp.fromMillis(end))
    .get();
  const expected = expectedCash(
    open.get("openingCash"),
    bills.docs.map((d) => ({ method: d.get("method"), total: d.get("total"), tip: d.get("tip") ?? 0, voided: !!d.get("voided") })),
  );
  const counted = Math.max(0, int(req.data?.countedCash));
  let photoPath: string | null = null;
  const photo = str(req.data?.photoBase64, 8_000_000);
  if (photo) {
    // Kept in the free database, visible to the owner only.
    photoPath = await saveImage(Buffer.from(photo, "base64"), { kind: "cash", contentType: "image/jpeg", isPublic: false, by: me.uid });
  }
  await ref.update({ countedCash: counted, expectedCash: expected, closedAt: Timestamp.now(), closedBy: me.name, photoPath });
  const diff = counted - expected;
  await logActivity(me, "cashClose", { amount: counted, note: `expected ${formatRs(expected)}` });
  if (Math.abs(diff) > s.cashDifferenceAlert) {
    await alertOwner("cashDifference", `Cash ${diff < 0 ? "short" : "over"} by ${formatRs(Math.abs(diff))} at closing (${me.name})`);
  }
  return { expected, difference: diff };
});

// ---------------------------------------------------------------------------
// Approvals and staff requests

export const decideApproval = onCall(async (req) => {
  const me = await caller(req, ["admin"]);
  const ref = db.doc(`approvals/${str(req.data?.id, 128)}`);
  const approve = req.data?.approve === true;
  const note = str(req.data?.note, 300);
  if (!approve && !note) throw new HttpsError("invalid-argument", "Please give a reason");
  const a = await ref.get();
  if (!a.exists || a.get("status") !== "pending") throw new HttpsError("failed-precondition", "Already decided");
  await ref.update({ status: approve ? "approved" : "rejected", decisionNote: note, decidedBy: me.uid, decidedAt: Timestamp.now() });
  await logActivity(me, "approval", { note: `${approve ? "Approved" : "Rejected"}: ${a.get("summary")}${note ? ` (${note})` : ""}` });
  const refId: string | undefined = a.get("refId");
  if (refId && a.get("type") === "deleteBill" && approve) {
    await db.doc(`bills/${refId}`).update({ voided: true, voidedBy: me.uid, voidReason: a.get("reason") ?? "", voidedAt: Timestamp.now() });
  }
  if (refId && a.get("type") === "discount") {
    await db.doc(`bills/${refId}`).update({ discountApproval: approve ? "approved" : "rejected" });
  }
  return {};
});

export const staffRequest = onCall(async (req) => {
  const me = await caller(req, ["barber", "partner", "admin"]);
  const s = await settings();
  const kind = str(req.data?.kind, 20);
  await logActivity(me, kind === "lowStock" ? "lowStock" : kind === "leave" ? "leaveRequest" : kind === "advance" ? "advanceRequest" : "expense", {
    note: str(req.data?.item ?? req.data?.when ?? req.data?.note, 200),
    amount: int(req.data?.amount),
  });
  if (kind === "lowStock") {
    const item = str(req.data?.item, 80);
    await db.collection("stockReports").add({ item, by: me.uid, createdAt: Timestamp.now() });
    await alertOwner("lowStock", `${me.name}: ${item} running low`);
  } else if (kind === "leave") {
    if (me.role !== "barber") throw new HttpsError("permission-denied", "Barbers request leave");
    await addApproval("leave", `${me.name}: leave ${str(req.data?.when, 80)}`, me);
  } else if (kind === "advance") {
    if (me.role !== "barber") throw new HttpsError("permission-denied", "Barbers request advances");
    const amount = Math.max(0, int(req.data?.amount));
    await addApproval("advance", `${me.name}: advance ${formatRs(amount)}`, me, { amount, reason: str(req.data?.note, 200), refId: me.barberId });
  } else if (kind === "expense") {
    if (me.role === "barber") throw new HttpsError("permission-denied", "Partner or owner records expenses");
    const amount = Math.max(0, int(req.data?.amount));
    const note = str(req.data?.note, 200);
    const needs = me.role === "partner" && amount > s.partnerPurchaseLimit;
    const exp = await db.collection("expenses").add({ amount, note, by: me.uid, createdAt: Timestamp.now(), status: needs ? "pending" : "ok" });
    if (needs) await addApproval("purchase", `${me.name}: expense ${formatRs(amount)}`, me, { amount, reason: note, refId: exp.id });
  } else {
    throw new HttpsError("invalid-argument", "Unknown request");
  }
  return {};
});

// ---------------------------------------------------------------------------
// Voice

export const interpretVoice = onCall({ secrets: [GEMINI_API_KEY, GROQ_API_KEY], timeoutSeconds: 60 }, async (req) => {
  const me = await caller(req, ["customer", "barber", "partner", "admin"]);
  const audio = str(req.data?.audioBase64, 12_000_000) || null;
  const text = str(req.data?.text, 500) || null;
  if (!audio && !text) throw new HttpsError("invalid-argument", "Say or type something");
  const [services, barbers] = await Promise.all([db.collection("services").where("active", "==", true).get(), activeBarbers()]);
  const action = await interpret(
    { audioBase64: audio, text, mimeType: str(req.data?.mimeType, 40) || "audio/mp4" },
    {
      services: services.docs.map((d) => ({ id: d.id, nameEn: d.get("nameEn") })),
      barbers: barbers.map((b) => b.name),
      language: str(req.data?.language, 5),
      role: me.role,
      screen: str(req.data?.screen, 20),
    },
  );
  // The AI only suggests; every save goes through its own role-checked call.
  if (!INTENT_ROLES[action.intent].includes(me.role)) return { intent: "unknown", transcript: action.transcript };
  await db.collection("voiceLog").add({ uid: me.uid, role: me.role, intent: action.intent, transcript: action.transcript, createdAt: Timestamp.now() });
  return action;
});

// ---------------------------------------------------------------------------
// Scheduled jobs (Pakistan time)

/** 10:30 pm: plain-words summary to the owner on WhatsApp and in the app. */
export const dailySummary = onSchedule({ schedule: "30 22 * * *", timeZone: "Asia/Karachi", secrets: MSG_SECRETS }, async () => {
  const { start, end, key } = pkDayRange(Date.now());
  const range = (c: string) => db.collection(c).where("createdAt", ">=", Timestamp.fromMillis(start)).where("createdAt", "<", Timestamp.fromMillis(end));
  const [bills, ratings, cash, barbers, newUsers] = await Promise.all([
    range("bills").get(),
    range("ratings").get(),
    db.doc(`cash/${key}`).get(),
    db.collection("barbers").get(),
    db.collection("users").where("registeredAt", ">=", Timestamp.fromMillis(start)).get(),
  ]);
  const names = new Map(barbers.docs.map((d) => [d.id, d.get("name") as string]));
  const rows = bills.docs.map((d) => ({
    method: d.get("method"),
    total: d.get("total"),
    barberName: names.get(d.get("barberId")) ?? "?",
    voided: !!d.get("voided"),
    hour: new Date((d.get("createdAt") as Timestamp).toMillis() + 5 * 3600_000).getUTCHours(),
    customerId: d.get("customerId"),
    isService: !!d.get("barberId"),
  }));
  const hours = new Map<number, number>();
  const per = new Map<string, number>();
  for (const r of rows.filter((x) => !x.voided && x.isService)) {
    hours.set(r.hour, (hours.get(r.hour) ?? 0) + 1);
    per.set(r.barberName, (per.get(r.barberName) ?? 0) + 1);
  }
  const busiest = [...hours.entries()].sort((a, b) => b[1] - a[1])[0]?.[0];
  const top = [...per.entries()].sort((a, b) => b[1] - a[1])[0];
  const topRating = top ? barbers.docs.find((d) => d.get("name") === top[0])?.get("rating") : undefined;
  const diff = cash.exists && cash.get("closedAt") ? cash.get("countedCash") - cash.get("expectedCash") : null;
  const text = dailySummaryText({
    bills: rows,
    newCustomers: newUsers.size,
    busiestHour: busiest,
    cashMatched: diff === null ? null : Math.abs(diff) <= DEFAULT_SETTINGS.cashDifferenceAlert,
    lowRatings: ratings.docs.filter((d) => d.get("stars") <= 2).length,
    topBarber: top ? { name: top[0], cuts: top[1], rating: topRating } : undefined,
  });
  await db.doc(`summaries/${key}`).set({ text, createdAt: Timestamp.now() });
  await messageOwner("USTARA today", text);
});

/** Every 15 minutes: booking reminders, rating requests, held messages. */
export const messageJobs = onSchedule({ schedule: "every 15 minutes", timeZone: "Asia/Karachi", secrets: MSG_SECRETS }, async () => {
  const now = Date.now();
  // New database rules or indexes from the latest update, if any.
  await ensureDatabaseSetup().catch((e) => console.error("Database rules not published", e));
  // Reminder 2 hours before.
  const soon = await db
    .collection("bookings")
    .where("status", "==", "booked")
    .where("start", ">=", Timestamp.fromMillis(now + 105 * 60_000))
    .where("start", "<", Timestamp.fromMillis(now + 120 * 60_000))
    .get();
  for (const b of soon.docs) {
    if (b.get("reminded")) continue;
    await messageCustomer(b.get("customerId"), { kind: "reminder", title: "See you soon", body: "Your USTARA booking is in 2 hours." });
    await b.ref.update({ reminded: true });
  }
  // Rating request 1 hour after the visit, once.
  const done = await db
    .collection("bookings")
    .where("status", "==", "done")
    .where("finishedAt", ">=", Timestamp.fromMillis(now - 75 * 60_000))
    .where("finishedAt", "<", Timestamp.fromMillis(now - 60 * 60_000))
    .get();
  for (const b of done.docs) {
    if (b.get("ratingAsked") || String(b.get("customerId")).startsWith("walkin-")) continue;
    await messageCustomer(b.get("customerId"), { kind: "ratingRequest", title: "How was your cut?", body: "Rate your visit in one tap.", data: { bookingId: b.id } });
    await b.ref.update({ ratingAsked: true });
  }
  // Messages held back by quiet hours.
  const due = await db.collection("outbox").where("sendAt", "<=", Timestamp.fromMillis(now)).limit(200).get();
  for (const m of due.docs) {
    await m.ref.delete();
    await messageCustomer(m.get("uid"), m.get("msg"), now);
  }
});


export { applyReferral, draftReviewReply, rebookingNudges, stockUpdate, whatsappWebhook } from "./stage2";
export { dailyReportEmail, publicSiteTick, refreshSite, sendReportNow } from "./web";
export { authStart, authVerify } from "./auth";
export { checkOffer, exportCsv, saveConfig, saveOffer, sendCampaign, shopSetup } from "./owner";
export { uploadImage, image } from "./images";
export { askShop, markDepositPaid, membership, packageRequest, peopleCount } from "./stage3";
