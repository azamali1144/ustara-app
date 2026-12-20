/** Pure rules for the owner's control room (unit tested). */

export interface Offer {
  code: string;
  title: string;
  kind: "percent" | "amount";
  value: number;
  /** ms; 0 = no limit */
  startsAt: number;
  endsAt: number;
  /** 0 = unlimited */
  maxUses: number;
  uses: number;
  active: boolean;
}

/** Codes are 3 to 20 letters or digits, stored upper case. */
export function cleanCode(v: unknown): string {
  return String(v ?? "")
    .toUpperCase()
    .replace(/[^A-Z0-9]/g, "")
    .slice(0, 20);
}

export type OfferCheck = { ok: true } | { ok: false; reason: "inactive" | "notStarted" | "ended" | "usedUp" };

export function offerUsable(o: Offer, now: number): OfferCheck {
  if (!o.active) return { ok: false, reason: "inactive" };
  if (o.startsAt && now < o.startsAt) return { ok: false, reason: "notStarted" };
  if (o.endsAt && now > o.endsAt) return { ok: false, reason: "ended" };
  if (o.maxUses && o.uses >= o.maxUses) return { ok: false, reason: "usedUp" };
  return { ok: true };
}

/** Rupees off a bill of [subtotal]; never more than the bill. */
export function offerDiscount(o: Pick<Offer, "kind" | "value">, subtotal: number): number {
  const off = o.kind === "percent" ? Math.round((subtotal * Math.min(100, Math.max(0, o.value))) / 100) : Math.max(0, Math.round(o.value));
  return Math.min(subtotal, off);
}

export function offerText(o: Pick<Offer, "kind" | "value">): string {
  return o.kind === "percent" ? `${o.value}% off` : `Rs ${o.value.toLocaleString("en-PK")} off`;
}

/** Pakistan date (YYYY-MM-DD) of a moment. */
export function pkDateKey(t: number): string {
  return new Date(t + 5 * 3600_000).toISOString().slice(0, 10);
}

export function isHoliday(t: number, holidays: readonly string[] | undefined): boolean {
  return !!holidays?.includes(pkDateKey(t));
}

/** One CSV cell; Excel opens these files directly. */
export function csvCell(v: unknown): string {
  const s = v === null || v === undefined ? "" : String(v);
  // Stop spreadsheet formulas from user text.
  const safe = /^[=+\-@]/.test(s) && !/^-?\d+(\.\d+)?$/.test(s) ? `'${s}` : s;
  return /[",\n\r]/.test(safe) ? `"${safe.replace(/"/g, '""')}"` : safe;
}

export function toCsv(header: string[], rows: unknown[][]): string {
  // BOM so Excel reads Urdu names correctly.
  return "\ufeff" + [header, ...rows].map((r) => r.map(csvCell).join(",")).join("\r\n") + "\r\n";
}

/** Which top-level fields changed, for the audit trail. */
export function changedKeys(before: Record<string, unknown> | undefined, after: Record<string, unknown>): string[] {
  const keys = new Set([...Object.keys(before ?? {}), ...Object.keys(after)]);
  return [...keys].filter((k) => JSON.stringify(before?.[k] ?? null) !== JSON.stringify(after[k] ?? null)).sort();
}

export type Audience = "all" | "lapsed" | "members" | "new";

/** Customers who match a campaign audience. lastVisit/joined in ms (0 = never). */
export function inAudience(a: Audience, c: { lastVisit: number; joined: number; member: boolean }, now: number, days: number): boolean {
  const day = 86_400_000;
  switch (a) {
    case "all":
      return true;
    case "lapsed":
      return c.lastVisit > 0 && now - c.lastVisit >= days * day;
    case "members":
      return c.member;
    case "new":
      return c.joined > 0 && now - c.joined <= days * day;
  }
}
