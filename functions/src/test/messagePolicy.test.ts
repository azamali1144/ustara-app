import { strict as assert } from "node:assert";
import { test } from "node:test";
import { decide, emptyState, quietUntil, recordSent, recordVisit } from "../messagePolicy";

/** Builds a UTC ms time from a Pakistan local time (UTC+5). */
const pk = (y: number, mo: number, d: number, h: number, m = 0) => Date.UTC(y, mo - 1, d, h - 5, m);

test("quiet hours: nothing between 10 pm and 10 am", () => {
  assert.equal(quietUntil(pk(2027, 1, 12, 15)), null);
  assert.equal(quietUntil(pk(2027, 1, 12, 23)), pk(2027, 1, 13, 10));
  assert.equal(quietUntil(pk(2027, 1, 12, 8, 30)), pk(2027, 1, 12, 10));
});

test("no messages during Friday prayer", () => {
  // 15 Jan 2027 is a Friday.
  assert.equal(quietUntil(pk(2027, 1, 15, 13)), pk(2027, 1, 15, 14, 30));
  assert.equal(quietUntil(pk(2027, 1, 14, 13)), null);
});

test("urgent messages skip quiet hours, reminders wait", () => {
  const late = pk(2027, 1, 12, 23);
  assert.deepEqual(decide("receipt", emptyState(), late), { send: true });
  const r = decide("reminder", emptyState(), late);
  assert.equal(r.send, false);
});

test("at most 2 promotions a month", () => {
  let s = emptyState();
  const t1 = pk(2027, 2, 3, 12);
  s = recordSent("promotion", s, t1);
  s = { ...s, promotionsIgnoredInRow: 0 };
  s = recordSent("promotion", s, pk(2027, 2, 10, 12));
  s = { ...s, promotionsIgnoredInRow: 0 };
  assert.equal(decide("promotion", s, pk(2027, 2, 20, 12)).send, false);
  assert.equal(decide("promotion", s, pk(2027, 3, 2, 12)).send, true);
});

test("no promotion in the 7 days after a visit", () => {
  const s = recordVisit(emptyState(), pk(2027, 2, 1, 12));
  assert.equal(decide("promotion", s, pk(2027, 2, 5, 12)).send, false);
  assert.equal(decide("promotion", s, pk(2027, 2, 9, 12)).send, true);
});

test("3 ignored promotions pause them until the next visit", () => {
  let s = emptyState();
  for (const d of [1, 2]) s = recordSent("promotion", s, pk(2027, d, 1, 12));
  s = recordSent("promotion", s, pk(2027, 3, 1, 12));
  assert.equal(decide("promotion", s, pk(2027, 4, 15, 12)).send, false);
  s = recordVisit(s, pk(2027, 4, 1, 12));
  assert.equal(decide("promotion", s, pk(2027, 4, 15, 12)).send, true);
});

test("opted-out customers get no promotions but still get receipts", () => {
  const s = { ...emptyState(), promotionsOptIn: false };
  assert.equal(decide("promotion", s, pk(2027, 2, 3, 12)).send, false);
  assert.equal(decide("receipt", s, pk(2027, 2, 3, 12)).send, true);
});

test("once-only kinds are not repeated", () => {
  const s = recordSent("birthday", emptyState(), pk(2027, 2, 3, 12));
  assert.equal(decide("birthday", s, pk(2027, 2, 10, 12)).send, false);
});
