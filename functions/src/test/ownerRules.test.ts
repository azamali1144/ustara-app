import assert from "node:assert/strict";
import { test } from "node:test";
import { changedKeys, cleanCode, inAudience, isHoliday, Offer, offerDiscount, offerUsable, toCsv } from "../ownerRules";

const base: Offer = { code: "EID20", title: "Eid", kind: "percent", value: 20, startsAt: 0, endsAt: 0, maxUses: 0, uses: 0, active: true };

test("offer codes", () => {
  assert.equal(cleanCode(" eid-20 "), "EID20");
  assert.deepEqual(offerUsable(base, 1), { ok: true });
  assert.deepEqual(offerUsable({ ...base, active: false }, 1), { ok: false, reason: "inactive" });
  assert.deepEqual(offerUsable({ ...base, startsAt: 10 }, 5), { ok: false, reason: "notStarted" });
  assert.deepEqual(offerUsable({ ...base, endsAt: 10 }, 11), { ok: false, reason: "ended" });
  assert.deepEqual(offerUsable({ ...base, maxUses: 2, uses: 2 }, 1), { ok: false, reason: "usedUp" });
  assert.equal(offerDiscount(base, 1000), 200);
  assert.equal(offerDiscount({ kind: "amount", value: 300 }, 200), 200);
  assert.equal(offerDiscount({ kind: "percent", value: 150 }, 800), 800);
});

test("holidays use the Pakistan date", () => {
  // 20:00 UTC on 9 Apr is 01:00 on 10 Apr in Pakistan.
  assert.equal(isHoliday(Date.UTC(2027, 3, 9, 20), ["2027-04-10"]), true);
  assert.equal(isHoliday(Date.UTC(2027, 3, 9, 18), ["2027-04-10"]), false);
  assert.equal(isHoliday(Date.UTC(2027, 3, 9, 18), undefined), false);
});

test("csv is Excel friendly and safe", () => {
  const csv = toCsv(["a", "b"], [["x,y", '=SUM(A1)'], ["علی", -5]]);
  assert.ok(csv.startsWith("\ufeffa,b\r\n"));
  assert.ok(csv.includes('"x,y",\'=SUM(A1)'));
  assert.ok(csv.includes("علی,-5"));
});

test("audit sees changed fields only", () => {
  assert.deepEqual(changedKeys({ a: 1, b: { c: 2 } }, { a: 1, b: { c: 3 }, d: 4 }), ["b", "d"]);
});

test("campaign audiences", () => {
  const now = 100 * 86_400_000;
  assert.equal(inAudience("lapsed", { lastVisit: now - 50 * 86_400_000, joined: 1, member: false }, now, 45), true);
  assert.equal(inAudience("lapsed", { lastVisit: 0, joined: 1, member: false }, now, 45), false);
  assert.equal(inAudience("new", { lastVisit: 0, joined: now - 3 * 86_400_000, member: false }, now, 7), true);
  assert.equal(inAudience("members", { lastVisit: 0, joined: 0, member: true }, now, 0), true);
});
