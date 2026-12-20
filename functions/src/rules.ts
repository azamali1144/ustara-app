/**
 * Pure shop rules shared by the callable functions. They mirror
 * lib/domain in the Flutter app; the server copy is the one that counts.
 */

export type Role = "customer" | "barber" | "partner" | "admin";

export interface Settings {
  openHour: number;
  closeHour: number;
  chairs: number;
  partnerDiscountLimit: number;
  partnerAdvanceLimit: number;
  partnerPurchaseLimit: number;
  cashDifferenceAlert: number;
  stampsForFreeCut: number;
  cancelCutoffHours: number;
  barberEditWindowMinutes: number;
  depositAmount?: number;
  noShowsForDeposit?: number;
  /** Closed days, Pakistan dates "YYYY-MM-DD" (Eid, holidays). */
  holidays?: string[];
}

export const DEFAULT_SETTINGS: Settings = {
  openHour: 10,
  closeHour: 22,
  chairs: 3,
  partnerDiscountLimit: 300,
  partnerAdvanceLimit: 5000,
  partnerPurchaseLimit: 3000,
  cashDifferenceAlert: 500,
  stampsForFreeCut: 10,
  cancelCutoffHours: 2,
  barberEditWindowMinutes: 10,
  depositAmount: 300,
  noShowsForDeposit: 2,
};

export type DiscountDecision = "allowed" | "needsApproval" | "notAllowed";

export function checkDiscount(role: Role, discount: number, s: Settings): DiscountDecision {
  if (discount <= 0) return "allowed";
  if (role === "admin") return "allowed";
  if (role === "partner") return discount <= s.partnerDiscountLimit ? "allowed" : "needsApproval";
  return "notAllowed";
}

export interface Interval {
  barberId: string | null;
  start: number;
  minutes: number;
  status: string;
}

const BLOCKING = new Set(["booked", "inChair"]);

export function barberFreeAt(barberId: string, start: number, minutes: number, bookings: Interval[]): boolean {
  const end = start + minutes * 60_000;
  return !bookings.some(
    (b) => BLOCKING.has(b.status) && b.barberId === barberId && start < b.start + b.minutes * 60_000 && b.start < end,
  );
}

export function fastestBarber(
  start: number,
  minutes: number,
  barbers: { id: string; active: boolean; onBreak: boolean }[],
  bookings: Interval[],
): string | null {
  const free = barbers.filter((b) => b.active && !b.onBreak && barberFreeAt(b.id, start, minutes, bookings));
  if (free.length === 0) return null;
  const load = (id: string) =>
    bookings.filter((b) => BLOCKING.has(b.status) && b.barberId === id).reduce((s, b) => s + b.minutes, 0);
  free.sort((a, b) => load(a.id) - load(b.id));
  return free[0].id;
}

/** Inside opening hours, Pakistan time. */
export function withinOpeningHours(start: number, minutes: number, s: Settings): boolean {
  const pk = (t: number) => {
    const d = new Date(t + 5 * 3600_000);
    return d.getUTCHours() * 60 + d.getUTCMinutes();
  };
  const a = pk(start);
  const b = a + minutes;
  return a >= s.openHour * 60 && b <= s.closeHour * 60;
}

export interface Card {
  stamps: number;
  freeCuts: number;
  visits: number;
}

export function addVisit(card: Card, stampsForFreeCut: number, usedFreeCut: boolean): Card {
  let { stamps, freeCuts } = card;
  if (usedFreeCut) {
    freeCuts = Math.max(0, freeCuts - 1);
  } else {
    stamps += 1;
    if (stamps >= stampsForFreeCut) {
      stamps -= stampsForFreeCut;
      freeCuts += 1;
    }
  }
  return { stamps, freeCuts, visits: card.visits + 1 };
}

export const HAIRCUT_SERVICES = new Set(["haircut", "fade", "kids"]);

export function freeCutValue(lines: { serviceId: string; price: number }[]): number {
  return lines.filter((l) => HAIRCUT_SERVICES.has(l.serviceId)).reduce((m, l) => Math.max(m, l.price), 0);
}

export function expectedCash(
  openingCash: number,
  bills: { method: string; total: number; tip: number; voided: boolean }[],
): number {
  return openingCash + bills.filter((b) => !b.voided && b.method === "cash").reduce((s, b) => s + b.total + b.tip, 0);
}

/** Start and end (ms) of the Pakistan-time day containing t. */
export function pkDayRange(t: number): { start: number; end: number; key: string } {
  const offset = 5 * 3600_000;
  const local = new Date(t + offset);
  const startLocal = Date.UTC(local.getUTCFullYear(), local.getUTCMonth(), local.getUTCDate());
  const start = startLocal - offset;
  const key = new Date(startLocal).toISOString().slice(0, 10);
  return { start, end: start + 24 * 3600_000, key };
}

export function formatRs(n: number): string {
  const neg = n < 0;
  let s = Math.abs(Math.round(n)).toString();
  if (s.length > 3) {
    const last3 = s.slice(-3);
    let rest = s.slice(0, -3);
    const parts: string[] = [];
    while (rest.length > 2) {
      parts.unshift(rest.slice(-2));
      rest = rest.slice(0, -2);
    }
    if (rest) parts.unshift(rest);
    s = `${parts.join(",")},${last3}`;
  }
  return `${neg ? "-" : ""}Rs ${s}`;
}

/** Plain-words daily summary for the owner (WhatsApp and app). */
export function dailySummaryText(input: {
  /** isService false marks deposits and memberships: money in, but not a cut. */
  bills: { method: string; total: number; barberName: string; voided: boolean; isService?: boolean }[];
  newCustomers: number;
  busiestHour?: number;
  cashMatched: boolean | null;
  lowRatings: number;
  topBarber?: { name: string; cuts: number; rating?: number };
}): string {
  const live = input.bills.filter((b) => !b.voided);
  const total = live.reduce((s, b) => s + b.total, 0);
  const byMethod = new Map<string, number>();
  for (const b of live) byMethod.set(b.method, (byMethod.get(b.method) ?? 0) + b.total);
  const methods = [...byMethod.entries()].map(([m, v]) => `${m} ${formatRs(v).replace("Rs ", "")}`).join(", ");
  const cuts = live.filter((b) => b.isService !== false).length;
  const parts = [`Today: ${cuts} cuts, ${formatRs(total)}${methods ? ` (${methods})` : ""}.`];
  if (input.busiestHour !== undefined) {
    const h = input.busiestHour;
    const fmt = (x: number) => `${((x + 11) % 12) + 1} ${x < 12 ? "am" : "pm"}`;
    parts.push(`Busiest ${fmt(h)} to ${fmt((h + 1) % 24)}.`);
  }
  if (input.topBarber) {
    parts.push(
      `${input.topBarber.name} ${input.topBarber.cuts} cuts${input.topBarber.rating ? `, rating ${input.topBarber.rating.toFixed(1)}` : ""}.`,
    );
  }
  if (input.cashMatched !== null) parts.push(input.cashMatched ? "Cash matched." : "Cash did NOT match, check alerts.");
  if (input.lowRatings > 0) parts.push(`${input.lowRatings} low rating${input.lowRatings > 1 ? "s" : ""}.`);
  parts.push(`${input.newCustomers} new customers.`);
  return parts.join(" ");
}

/** Free slot starts (ms) on the Pakistan day containing dayMs. */
export function freeSlots(
  dayMs: number,
  minutes: number,
  barbers: { id: string; active: boolean; onBreak: boolean }[],
  bookings: Interval[],
  s: Settings,
  now: number,
  stepMinutes = 15,
): number[] {
  const { start } = pkDayRange(dayMs);
  const out: number[] = [];
  for (let t = start + s.openHour * 3600_000; t + minutes * 60_000 <= start + s.closeHour * 3600_000; t += stepMinutes * 60_000) {
    if (t < now) continue;
    if (barbers.some((b) => b.active && barberFreeAt(b.id, t, minutes, bookings))) out.push(t);
  }
  return out;
}
