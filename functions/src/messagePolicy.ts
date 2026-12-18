/**
 * The no-spam rules from the plan. Every customer message goes through
 * decide() before it is sent. Pure function, unit tested.
 *
 * - Booking and payment messages are always allowed (but still respect
 *   quiet hours unless they are time-critical, like a login code).
 * - Promotions: at most 2 a month, none in the 7 days after a visit,
 *   paused after 3 ignored in a row until the customer visits again,
 *   and only for customers who kept promotions on.
 * - No messages between 10 pm and 10 am, and none during Friday prayer.
 */

export type MessageKind =
  | "loginCode"
  | "bookingConfirmed"
  | "reminder"
  | "queueAlert"
  | "receipt"
  | "ratingRequest"
  | "rebookingNudge"
  | "loyaltyMilestone"
  | "birthday"
  | "promotion";

export interface CustomerMessageState {
  promotionsOptIn: boolean;
  /** Times (ms) of promotions sent, any age. */
  promotionsSent: number[];
  /** Promotions sent since the customer last opened one or visited. */
  promotionsIgnoredInRow: number;
  lastVisitAt?: number;
  /** When each kind was last sent, for once-only kinds. */
  lastSent: Partial<Record<MessageKind, number>>;
}

export type Decision =
  | { send: true }
  | { send: false; reason: string; retryAt?: number };

const HOUR = 3600_000;
const DAY = 24 * HOUR;
/** Pakistan Standard Time, UTC+5, no daylight saving. */
const PK_OFFSET = 5 * HOUR;

export const RULES = {
  promotionsPerMonth: 2,
  noPromoDaysAfterVisit: 7,
  ignoredPromotionsToPause: 3,
  quietStartHour: 22,
  quietEndHour: 10,
  // Friday prayer window, local time.
  jummaStart: { h: 12, m: 30 },
  jummaEnd: { h: 14, m: 30 },
};

/** Messages the customer is waiting for right now skip quiet hours. */
const URGENT: ReadonlySet<MessageKind> = new Set(["loginCode", "queueAlert", "bookingConfirmed", "receipt"]);

/** Kinds sent at most once in the given window. */
const ONCE_PER: Partial<Record<MessageKind, number>> = {
  birthday: 300 * DAY,
  rebookingNudge: 14 * DAY,
  ratingRequest: 12 * HOUR,
};

function pkParts(t: number) {
  const d = new Date(t + PK_OFFSET);
  return { h: d.getUTCHours(), m: d.getUTCMinutes(), dow: d.getUTCDay(), y: d.getUTCFullYear(), mo: d.getUTCMonth() };
}

/** Next allowed send time after quiet hours or Friday prayer, or null if now is fine. */
export function quietUntil(now: number): number | null {
  const p = pkParts(now);
  const minutes = p.h * 60 + p.m;
  const startOfPkDay = Math.floor((now + PK_OFFSET) / DAY) * DAY - PK_OFFSET;
  if (p.h >= RULES.quietStartHour) return startOfPkDay + DAY + RULES.quietEndHour * HOUR;
  if (p.h < RULES.quietEndHour) return startOfPkDay + RULES.quietEndHour * HOUR;
  const js = RULES.jummaStart.h * 60 + RULES.jummaStart.m;
  const je = RULES.jummaEnd.h * 60 + RULES.jummaEnd.m;
  if (p.dow === 5 && minutes >= js && minutes < je) return startOfPkDay + je * 60_000;
  return null;
}

export function decide(kind: MessageKind, s: CustomerMessageState, now: number): Decision {
  if (!URGENT.has(kind)) {
    const until = quietUntil(now);
    if (until !== null) return { send: false, reason: "quiet hours", retryAt: until };
  }

  const window = ONCE_PER[kind];
  const last = s.lastSent[kind];
  if (window !== undefined && last !== undefined && now - last < window) {
    return { send: false, reason: `${kind} already sent` };
  }

  if (kind === "promotion") {
    if (!s.promotionsOptIn) return { send: false, reason: "promotions turned off" };
    if (s.promotionsIgnoredInRow >= RULES.ignoredPromotionsToPause) {
      return { send: false, reason: "paused after ignored promotions" };
    }
    if (s.lastVisitAt !== undefined && now - s.lastVisitAt < RULES.noPromoDaysAfterVisit * DAY) {
      return { send: false, reason: "visited in the last 7 days" };
    }
    const p = pkParts(now);
    const thisMonth = s.promotionsSent.filter((t) => {
      const q = pkParts(t);
      return q.y === p.y && q.mo === p.mo;
    });
    if (thisMonth.length >= RULES.promotionsPerMonth) return { send: false, reason: "monthly promotion cap reached" };
  }
  return { send: true };
}

/** Records a send so the next decision sees it. */
export function recordSent(kind: MessageKind, s: CustomerMessageState, now: number): CustomerMessageState {
  return {
    ...s,
    lastSent: { ...s.lastSent, [kind]: now },
    promotionsSent: kind === "promotion" ? [...s.promotionsSent, now] : s.promotionsSent,
    promotionsIgnoredInRow: kind === "promotion" ? s.promotionsIgnoredInRow + 1 : s.promotionsIgnoredInRow,
  };
}

/** A visit resets the ignored-promotions pause. */
export function recordVisit(s: CustomerMessageState, now: number): CustomerMessageState {
  return { ...s, lastVisitAt: now, promotionsIgnoredInRow: 0 };
}

export function emptyState(): CustomerMessageState {
  return { promotionsOptIn: true, promotionsSent: [], promotionsIgnoredInRow: 0, lastSent: {} };
}
