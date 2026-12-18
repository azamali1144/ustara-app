/** Stage 2 pure rules, mirrored from lib/domain/growth.dart. */

export function referralCode(name: string, id: string): string {
  const letters = name.toUpperCase().replace(/[^A-Z]/g, "");
  const prefix = (letters || "USTARA").padEnd(4, "X").slice(0, 4);
  let h = 7;
  for (let i = 0; i < id.length; i++) h = (h * 31 + id.charCodeAt(i)) % 9000;
  return `${prefix}${h + 1000}`;
}

/** Median gap between visits in days, or null with fewer than 2 visits. */
export function usualGapDays(visits: number[]): number | null {
  if (visits.length < 2) return null;
  const s = [...visits].sort((a, b) => a - b);
  const gaps: number[] = [];
  for (let i = 1; i < s.length; i++) gaps.push(Math.floor((s[i] - s[i - 1]) / 86_400_000));
  gaps.sort((a, b) => a - b);
  const mid = Math.floor(gaps.length / 2);
  return gaps.length % 2 ? gaps[mid] : Math.round((gaps[mid - 1] + gaps[mid]) / 2);
}

export type Nudge = "none" | "reminder" | "missYou";

export function rebookNudge(visits: number[], now: number, hasUpcoming = false): Nudge {
  const gap = usualGapDays(visits);
  if (gap === null || hasUpcoming) return "none";
  const since = Math.floor((now - Math.max(...visits)) / 86_400_000);
  if (since >= gap + 14) return "missYou";
  if (since >= gap) return "reminder";
  return "none";
}

/** Credit used on a bill: never more than what is left to pay. */
export function creditToUse(credit: number, subtotal: number, otherDiscounts: number): number {
  return Math.max(0, Math.min(credit, subtotal - otherDiscounts));
}
