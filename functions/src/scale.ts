/** Stage 3 pure rules, mirrored from lib/domain/scale.dart. */

export const HAIRCUTS = new Set(["haircut", "fade", "kids"]);
export const BEARD = new Set(["beard"]);

export interface MembershipState {
  status: string;
  cutsLeft: number;
  validUntil: number | null;
  unlimitedBeard: boolean;
}

export function membershipCover(
  lines: { serviceId: string; price: number }[],
  m: MembershipState | null,
  now: number,
): { covered: number; cutsUsed: number } {
  if (!m || m.status !== "active" || !m.validUntil || now >= m.validUntil) return { covered: 0, cutsUsed: 0 };
  const cuts = lines.filter((l) => HAIRCUTS.has(l.serviceId)).map((l) => l.price).sort((a, b) => b - a);
  let covered = 0;
  let cutsUsed = 0;
  for (const p of cuts) {
    if (cutsUsed >= m.cutsLeft) break;
    covered += p;
    cutsUsed++;
  }
  if (m.unlimitedBeard) covered += lines.filter((l) => BEARD.has(l.serviceId)).reduce((s, l) => s + l.price, 0);
  return { covered, cutsUsed };
}

export function depositRequired(noShows: number, threshold = 2): boolean {
  return noShows >= threshold;
}

export function suggestedQuote(pricePerPerson: number, people: number): number {
  const base = pricePerPerson * people;
  return people >= 4 ? Math.round(base * 0.9) : base;
}

/** One month from a date, same day of month. */
export function addMonth(ms: number): number {
  const d = new Date(ms);
  return Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate(), d.getUTCHours(), d.getUTCMinutes());
}

/** Numbers for "Ask the shop"; the AI answers only from these. */
export function shopStats(
  bills: { barberName: string; customerId: string; total: number; createdAt: number; voided: boolean; isService: boolean }[],
  earlierCustomers: Set<string>,
) {
  const live = bills.filter((b) => !b.voided && b.isService);
  const pk = (t: number) => new Date(t + 5 * 3600_000);
  const days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
  const cutsByBarber: Record<string, number> = {};
  const perBarberCustomer: Record<string, Record<string, number>> = {};
  const salesByWeekday: Record<string, number> = {};
  const salesByHour: Record<string, number> = {};
  const seen = new Set<string>();
  for (const b of live) {
    cutsByBarber[b.barberName] = (cutsByBarber[b.barberName] ?? 0) + 1;
    const pc = (perBarberCustomer[b.barberName] ??= {});
    pc[b.customerId] = (pc[b.customerId] ?? 0) + 1;
    const d = days[pk(b.createdAt).getUTCDay()];
    salesByWeekday[d] = (salesByWeekday[d] ?? 0) + b.total;
    const h = `${pk(b.createdAt).getUTCHours()}:00`;
    salesByHour[h] = (salesByHour[h] ?? 0) + b.total;
    seen.add(b.customerId);
  }
  const repeatCustomersByBarber: Record<string, number> = {};
  for (const [barber, customers] of Object.entries(perBarberCustomer)) {
    repeatCustomersByBarber[barber] = Object.entries(customers).filter(([c, n]) => n > 1 || earlierCustomers.has(c)).length;
  }
  return {
    sales: live.reduce((s, b) => s + b.total, 0),
    cuts: live.length,
    cutsByBarber,
    repeatCustomersByBarber,
    salesByWeekday,
    salesByHour,
    newCustomers: [...seen].filter((c) => !earlierCustomers.has(c)).length,
    returningCustomers: [...seen].filter((c) => earlierCustomers.has(c)).length,
  };
}
