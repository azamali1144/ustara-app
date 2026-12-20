/**
 * The owner's control room (web portal and app): shop setup, offer codes,
 * campaigns, exports and the audit trail of every setting change.
 */
import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { messageCustomer } from "./notify";
import { Audience, changedKeys, cleanCode, inAudience, Offer, offerDiscount, offerText, offerUsable, toCsv } from "./ownerRules";
import { CallableRequest, HttpsError, onCall } from "./platform/https";
import { refreshPublicSite } from "./web";

const db = () => getFirestore();
const ms = (v: unknown) => (v instanceof Timestamp ? v.toMillis() : 0);

function ownerOnly(req: CallableRequest): { uid: string } {
  if (!req.auth) throw new HttpsError("unauthenticated", "Please sign in");
  if (req.auth.token.role !== "admin") throw new HttpsError("permission-denied", "Owner only");
  return { uid: req.auth.uid };
}

async function ownerName(uid: string): Promise<string> {
  return String((await db().doc(`users/${uid}`).get()).get("name") ?? "Owner");
}

/** Every setting change: who, what, which fields, before and after. */
export async function audit(uid: string, what: string, before: Record<string, unknown> | undefined, after: Record<string, unknown>): Promise<void> {
  const fields = changedKeys(before, after);
  if (!fields.length) return;
  const pick = (o: Record<string, unknown> | undefined) => Object.fromEntries(fields.map((f) => [f, o?.[f] ?? null]));
  await db()
    .collection("audit")
    .add({ what, fields, before: JSON.stringify(pick(before)).slice(0, 4000), after: JSON.stringify(pick(after)).slice(0, 4000), by: uid, byName: await ownerName(uid), at: Timestamp.now() });
}

const int = (v: unknown, min: number, max: number) => {
  const n = Math.round(Number(v));
  if (!Number.isFinite(n) || n < min || n > max) throw new HttpsError("invalid-argument", `Number must be ${min} to ${max}`);
  return n;
};
const text = (v: unknown, max: number) => (typeof v === "string" ? v.trim().slice(0, max) : "");

/** Settings the owner may change here, with their allowed ranges. */
const SETTING_RANGES: Record<string, [number, number]> = {
  openHour: [0, 23],
  closeHour: [1, 24],
  slotMinutes: [5, 60],
  chairs: [1, 20],
  partnerDiscountLimit: [0, 100_000],
  partnerAdvanceLimit: [0, 1_000_000],
  partnerPurchaseLimit: [0, 1_000_000],
  cashDifferenceAlert: [0, 100_000],
  stampsForFreeCut: [1, 50],
  cancelCutoffHours: [0, 72],
  barberEditWindowMinutes: [0, 240],
  referralReward: [0, 10_000],
  depositAmount: [0, 50_000],
  noShowsForDeposit: [0, 20],
};

/**
 * { action: "service", id?, nameEn, nameUr, price, minutes, active }
 * { action: "settings", changes: { openHour: 10, ... } }
 * { action: "holidays", dates: ["2027-04-10", ...] }
 */
export const shopSetup = onCall(async (req) => {
  const { uid } = ownerOnly(req);
  const action = String(req.data?.action ?? "");
  if (action === "service") {
    const nameEn = text(req.data?.nameEn, 60);
    if (!nameEn) throw new HttpsError("invalid-argument", "Service name is required");
    const id =
      text(req.data?.id, 60).replace(/[^a-zA-Z0-9_-]/g, "") ||
      nameEn.toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "").slice(0, 40) ||
      `svc_${Date.now()}`;
    const ref = db().doc(`services/${id}`);
    const before = (await ref.get()).data();
    const after = {
      nameEn,
      nameUr: text(req.data?.nameUr, 60) || nameEn,
      price: int(req.data?.price, 0, 1_000_000),
      minutes: int(req.data?.minutes, 5, 600),
      active: req.data?.active !== false,
    };
    await ref.set(after, { merge: true });
    await audit(uid, `service ${id}`, before, after);
    await refreshPublicSite();
    return { id };
  }
  const ref = db().doc("settings/shop");
  const before = (await ref.get()).data() ?? {};
  if (action === "settings") {
    const changes = (req.data?.changes ?? {}) as Record<string, unknown>;
    const clean: Record<string, number> = {};
    for (const [k, v] of Object.entries(changes)) {
      const range = SETTING_RANGES[k];
      if (!range) throw new HttpsError("invalid-argument", `Unknown setting ${k}`);
      clean[k] = int(v, range[0], range[1]);
    }
    const open = clean.openHour ?? before.openHour ?? 10;
    const close = clean.closeHour ?? before.closeHour ?? 22;
    if (close <= open) throw new HttpsError("invalid-argument", "Closing time must be after opening time");
    await ref.set(clean, { merge: true });
    await audit(uid, "shop settings", before, { ...before, ...clean });
    await refreshPublicSite();
    return { ok: true };
  }
  if (action === "holidays") {
    const dates = Array.isArray(req.data?.dates) ? (req.data.dates as unknown[]) : [];
    const clean = [...new Set(dates.map((d) => String(d)).filter((d) => /^\d{4}-\d{2}-\d{2}$/.test(d)))].sort().slice(-200);
    await ref.set({ holidays: clean }, { merge: true });
    await audit(uid, "holidays", before, { ...before, holidays: clean });
    await refreshPublicSite();
    return { ok: true };
  }
  throw new HttpsError("invalid-argument", "Unknown action");
});

/** Backoffice saves (brand, theme, texts, switches, website profile) with an audit entry. */
export const saveConfig = onCall(async (req) => {
  const { uid } = ownerOnly(req);
  const config = req.data?.config;
  if (!config || typeof config !== "object" || Array.isArray(config)) throw new HttpsError("invalid-argument", "Bad settings");
  if (JSON.stringify(config).length > 700_000) throw new HttpsError("invalid-argument", "Settings are too large");
  const ref = db().doc("config/app");
  const before = (await ref.get()).data();
  await ref.set(config as Record<string, unknown>);
  await audit(uid, "backoffice", before, config as Record<string, unknown>);
  return { ok: true };
});

// ---------------------------------------------------------------------------
// Offer codes

function offerFrom(id: string, d: FirebaseFirestore.DocumentData | undefined): Offer | null {
  if (!d) return null;
  return {
    code: id,
    title: String(d.title ?? ""),
    kind: d.kind === "amount" ? "amount" : "percent",
    value: Number(d.value ?? 0),
    startsAt: ms(d.startsAt),
    endsAt: ms(d.endsAt),
    maxUses: Number(d.maxUses ?? 0),
    uses: Number(d.uses ?? 0),
    active: d.active !== false,
  };
}

export async function loadOffer(code: string, t?: FirebaseFirestore.Transaction): Promise<Offer | null> {
  const c = cleanCode(code);
  if (!c) return null;
  const ref = db().doc(`offers/${c}`);
  const s = t ? await t.get(ref) : await ref.get();
  return offerFrom(c, s.data());
}

export { offerDiscount };

/** { code, title, kind: "percent"|"amount", value, startsAt?, endsAt?, maxUses?, active } */
export const saveOffer = onCall(async (req) => {
  const { uid } = ownerOnly(req);
  const code = cleanCode(req.data?.code);
  if (code.length < 3) throw new HttpsError("invalid-argument", "Code needs 3 to 20 letters or numbers");
  const kind = req.data?.kind === "amount" ? "amount" : "percent";
  const value = int(req.data?.value, 1, kind === "percent" ? 100 : 100_000);
  const when = (v: unknown) => {
    const t = Date.parse(String(v ?? ""));
    return Number.isFinite(t) ? Timestamp.fromMillis(t) : null;
  };
  const ref = db().doc(`offers/${code}`);
  const before = (await ref.get()).data();
  const after = {
    title: text(req.data?.title, 80) || code,
    kind,
    value,
    startsAt: when(req.data?.startsAt),
    endsAt: when(req.data?.endsAt),
    maxUses: int(req.data?.maxUses ?? 0, 0, 100_000),
    active: req.data?.active !== false,
    uses: before?.uses ?? 0,
    createdAt: before?.createdAt ?? Timestamp.now(),
  };
  await ref.set(after);
  await audit(uid, `offer ${code}`, before, after);
  return { code };
});

/** Customer types a code while booking: is it good, and what does it give? */
export const checkOffer = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Please sign in");
  const offer = await loadOffer(String(req.data?.code ?? ""));
  if (!offer) throw new HttpsError("not-found", "That code was not found");
  const ok = offerUsable(offer, Date.now());
  if (!ok.ok) {
    const why = { inactive: "That code is switched off", notStarted: "That code has not started yet", ended: "That code has ended", usedUp: "That code has been used up" }[ok.reason];
    throw new HttpsError("failed-precondition", why);
  }
  return { code: offer.code, title: offer.title, text: offerText(offer) };
});

// ---------------------------------------------------------------------------
// Campaigns: one message to a chosen group, through the same no-spam rules
// as every promotion (at most 2 a month, none just after a visit, opt-outs).

export const sendCampaign = onCall(async (req) => {
  const { uid } = ownerOnly(req);
  const audience = (["all", "lapsed", "members", "new"].includes(req.data?.audience) ? req.data.audience : "lapsed") as Audience;
  const days = int(req.data?.days ?? 45, 0, 365);
  const title = text(req.data?.title, 60);
  const body = text(req.data?.body, 300);
  const sms = req.data?.sms === true;
  if (!title || !body) throw new HttpsError("invalid-argument", "Write a title and a message");
  const now = Date.now();
  const [users, loyalty, members] = await Promise.all([
    db().collection("users").where("role", "==", "customer").get(),
    db().collection("loyalty").get(),
    db().collection("memberships").where("status", "==", "active").get(),
  ]);
  const lastVisit = new Map(loyalty.docs.map((d) => [d.id, ms(d.get("lastVisitAt"))]));
  const memberIds = new Set(members.docs.map((d) => d.id));
  const targets = users.docs
    .filter((u) => inAudience(audience, { lastVisit: lastVisit.get(u.id) ?? 0, joined: ms(u.get("registeredAt")), member: memberIds.has(u.id) }, now, days))
    .slice(0, 500);
  const results: Record<string, number> = {};
  // A few at a time, so a big list still finishes within the server's minute.
  for (let i = 0; i < targets.length; i += 15) {
    const outcomes = await Promise.all(
      targets.slice(i, i + 15).map((u) =>
        messageCustomer(u.id, { kind: "promotion", title, body, allowSms: sms }, now).catch(() => "failed"),
      ),
    );
    for (const o of outcomes) {
      const key = o.startsWith("skipped") ? "skipped" : o;
      results[key] = (results[key] ?? 0) + 1;
    }
  }
  const doc = { audience, days, title, body, sms, matched: targets.length, sent: results.sent ?? 0, skipped: (results.skipped ?? 0) + (results.queued ?? 0), noChannel: results["no channel"] ?? 0, by: uid, at: Timestamp.now() };
  await db().collection("campaigns").add(doc);
  return doc;
});

// ---------------------------------------------------------------------------
// Excel / CSV export

function pkStamp(t: number): [string, string] {
  if (!t) return ["", ""];
  const d = new Date(t + 5 * 3600_000).toISOString();
  return [d.slice(0, 10), d.slice(11, 16)];
}

export const exportCsv = onCall(async (req) => {
  ownerOnly(req);
  const kind = String(req.data?.kind ?? "sales");
  const from = Date.parse(String(req.data?.from ?? ""));
  const to = Date.parse(String(req.data?.to ?? ""));
  if (!Number.isFinite(from) || !Number.isFinite(to) || to <= from) throw new HttpsError("invalid-argument", "Pick a date range");
  if (to - from > 400 * 86_400_000) throw new HttpsError("invalid-argument", "Pick at most 13 months");
  const range = (c: string, field: string) =>
    db().collection(c).where(field, ">=", Timestamp.fromMillis(from)).where(field, "<", Timestamp.fromMillis(to)).get();
  const barbers = new Map((await db().collection("barbers").get()).docs.map((d) => [d.id, String(d.get("name") ?? "")]));
  const name = `ustara-${kind}-${pkStamp(from)[0]}-to-${pkStamp(to - 1)[0]}.csv`;

  if (kind === "sales") {
    const bills = await range("bills", "createdAt");
    const rows = bills.docs
      .sort((a, b) => ms(a.get("createdAt")) - ms(b.get("createdAt")))
      .map((d) => {
        const lines = (d.get("lines") ?? []) as { name: string; price: number }[];
        return [
          ...pkStamp(ms(d.get("createdAt"))),
          d.get("customerName") ?? "",
          barbers.get(d.get("barberId")) ?? "",
          lines.map((x) => x.name).join(" + "),
          d.get("subtotal") ?? 0,
          d.get("discount") ?? 0,
          d.get("total") ?? 0,
          d.get("tip") ?? 0,
          d.get("method") ?? "",
          d.get("offerCode") ?? "",
          d.get("voided") ? "yes" : "",
        ];
      });
    return { name, csv: toCsv(["Date", "Time", "Customer", "Barber", "Services", "Price", "Discount", "Paid", "Tip", "Payment", "Offer code", "Deleted"], rows) };
  }
  if (kind === "bookings") {
    const bookings = await range("bookings", "start");
    const rows = bookings.docs
      .sort((a, b) => ms(a.get("start")) - ms(b.get("start")))
      .map((d) => [...pkStamp(ms(d.get("start"))), d.get("customerName") ?? "", barbers.get(d.get("barberId")) ?? "", d.get("status") ?? "", d.get("source") ?? "", d.get("minutes") ?? ""]);
    return { name, csv: toCsv(["Date", "Time", "Customer", "Barber", "Status", "Booked from", "Minutes"], rows) };
  }
  if (kind === "customers") {
    const [users, bills] = await Promise.all([db().collection("users").where("role", "==", "customer").get(), range("bills", "createdAt")]);
    const spend = new Map<string, { visits: number; total: number; last: number }>();
    for (const b of bills.docs) {
      if (b.get("voided")) continue;
      const id = String(b.get("customerId"));
      const s = spend.get(id) ?? { visits: 0, total: 0, last: 0 };
      spend.set(id, { visits: s.visits + 1, total: s.total + (b.get("total") ?? 0), last: Math.max(s.last, ms(b.get("createdAt"))) });
    }
    const rows = users.docs.map((u) => {
      const s = spend.get(u.id);
      const by = u.get("registeredBy");
      return [
        u.get("name") ?? "",
        u.get("phone") ?? "",
        pkStamp(ms(u.get("registeredAt")))[0],
        by === "web" ? "Website" : by === "app" ? "App" : by === "whatsapp" ? "WhatsApp" : by ? "At the shop" : "",
        s?.visits ?? 0,
        s?.total ?? 0,
        pkStamp(s?.last ?? 0)[0],
        u.get("promotionsOptIn") === false ? "no" : "yes",
      ];
    });
    return { name, csv: toCsv(["Name", "Phone", "Joined", "Joined from", "Visits in range", "Spent in range", "Last visit", "Promotions"], rows) };
  }
  if (kind === "expenses") {
    const ex = await range("expenses", "createdAt");
    const rows = ex.docs.map((d) => [...pkStamp(ms(d.get("createdAt"))), d.get("amount") ?? 0, d.get("note") ?? "", d.get("status") ?? "", d.get("requestedBy") ?? ""]);
    return { name, csv: toCsv(["Date", "Time", "Amount", "Note", "Status", "By"], rows) };
  }
  if (kind === "attendance") {
    const days = await db().collection("attendance").where("day", ">=", pkStamp(from)[0]).where("day", "<=", pkStamp(to - 1)[0]).get();
    const rows = days.docs.map((d) => [d.get("day") ?? "", d.get("name") ?? "", ...pkStamp(ms(d.get("firstSeen"))).slice(1), ...pkStamp(ms(d.get("checkedOut") ?? d.get("lastSeen"))).slice(1)]);
    return { name, csv: toCsv(["Day", "Name", "Arrived", "Last seen"], rows) };
  }
  throw new HttpsError("invalid-argument", "Unknown export");
});
