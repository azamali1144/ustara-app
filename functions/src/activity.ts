/**
 * Activity log and automatic attendance. Every staff action is written to
 * `activity`, and the first and last action of the day become the person's
 * arrival and leaving time in `attendance/{day}_{uid}`, so attendance works
 * even when nobody taps "I'm in".
 */
import { FieldValue, getFirestore, Timestamp } from "firebase-admin/firestore";
import { pkDayRange } from "./rules";

export interface Actor {
  uid: string;
  role: string;
  name: string;
  barberId: string | null;
  /** Set when the owner did this for the actor (Backoffice > Act as). */
  byOwner?: string;
}

export const ACTIVITY_KINDS = [
  "checkIn", "checkOut", "breakStart", "breakEnd", "seen",
  "clientStart", "clientDone", "payment", "walkIn", "booking", "noShow", "cancel", "move",
  "voidBill", "lowStock", "leaveRequest", "advanceRequest", "expense", "approval",
  "cashOpen", "cashClose", "stock", "voice", "membership", "deposit", "package",
] as const;

export async function logActivity(actor: Actor, kind: string, extra: Record<string, unknown> = {}): Promise<void> {
  const db = getFirestore();
  const now = Timestamp.now();
  const clean = Object.fromEntries(Object.entries(extra).filter(([, v]) => v !== undefined && v !== "" && v !== 0));
  const writes: Promise<unknown>[] = [];
  if (kind !== "seen") {
    writes.push(
      db.collection("activity").add({
        at: now,
        kind,
        actorId: actor.uid,
        actorName: actor.name,
        actorRole: actor.role,
        barberId: actor.barberId ?? null,
        ...(actor.byOwner ? { byOwner: actor.byOwner } : {}),
        ...clean,
      }),
    );
  }
  // The owner acting for someone does not make them "seen at the shop",
  // unless the owner marks them in or out on purpose.
  const countsForAttendance = !actor.byOwner || kind === "checkIn" || kind === "checkOut";
  if ((actor.role === "barber" || actor.role === "partner") && countsForAttendance) {
    const { key } = pkDayRange(now.toMillis());
    const ref = db.doc(`attendance/${key}_${actor.uid}`);
    const base = { uid: actor.uid, name: actor.name, role: actor.role, barberId: actor.barberId ?? null, day: key };
    if (kind === "checkOut") {
      writes.push(ref.set({ ...base, lastSeen: now, checkedOut: now }, { merge: true }));
    } else {
      writes.push(
        db.runTransaction(async (t) => {
          const a = await t.get(ref);
          t.set(
            ref,
            {
              ...base,
              firstSeen: a.get("firstSeen") ?? now,
              lastSeen: now,
              checkedOut: FieldValue.delete(),
              ...(kind === "checkIn" && !a.get("checkedIn") ? { checkedIn: now } : {}),
            },
            { merge: true },
          );
        }),
      );
    }
  }
  await Promise.all(writes);
}
