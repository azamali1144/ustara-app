import { strict as assert } from "node:assert";
import { test } from "node:test";
import { addMonth, depositRequired, membershipCover, shopStats, suggestedQuote } from "../scale";
import { dailySummaryText } from "../rules";

const now = Date.UTC(2027, 0, 12, 10);
const active = { status: "active", cutsLeft: 2, validUntil: now + 86_400_000, unlimitedBeard: true };

test("membership covers the dearest cuts and the beard", () => {
  const lines = [
    { serviceId: "haircut", price: 800 },
    { serviceId: "fade", price: 1000 },
    { serviceId: "beard", price: 400 },
    { serviceId: "shave", price: 500 },
  ];
  assert.deepEqual(membershipCover(lines, { ...active, cutsLeft: 1 }, now), { covered: 1400, cutsUsed: 1 });
  assert.deepEqual(membershipCover(lines, active, now), { covered: 2200, cutsUsed: 2 });
  assert.deepEqual(membershipCover(lines, { ...active, validUntil: now - 1 }, now), { covered: 0, cutsUsed: 0 });
  assert.deepEqual(membershipCover(lines, { ...active, status: "requested" }, now), { covered: 0, cutsUsed: 0 });
  assert.deepEqual(membershipCover(lines, null, now), { covered: 0, cutsUsed: 0 });
});

test("deposit after 2 no-shows, group discount at 4 people", () => {
  assert.equal(depositRequired(1), false);
  assert.equal(depositRequired(2), true);
  assert.equal(suggestedQuote(2000, 3), 6000);
  assert.equal(suggestedQuote(2000, 5), 9000);
});

test("addMonth keeps the day of month", () => {
  assert.equal(new Date(addMonth(Date.UTC(2027, 0, 12))).getUTCMonth(), 1);
  assert.equal(new Date(addMonth(Date.UTC(2027, 11, 5))).getUTCFullYear(), 2028);
});

test("shop stats ignore deposits and voided bills", () => {
  const t = Date.UTC(2027, 0, 15, 12); // Friday 5 pm in Pakistan
  const stats = shopStats(
    [
      { barberName: "Ali", customerId: "c1", total: 800, createdAt: t, voided: false, isService: true },
      { barberName: "Ali", customerId: "c1", total: 800, createdAt: t, voided: false, isService: true },
      { barberName: "Bilal", customerId: "c2", total: 1000, createdAt: t, voided: false, isService: true },
      { barberName: "?", customerId: "c3", total: 300, createdAt: t, voided: false, isService: false },
      { barberName: "Bilal", customerId: "c4", total: 999, createdAt: t, voided: true, isService: true },
    ],
    new Set(["c2"]),
  );
  assert.equal(stats.sales, 2600);
  assert.equal(stats.cuts, 3);
  assert.deepEqual(stats.repeatCustomersByBarber, { Ali: 1, Bilal: 1 });
  assert.equal(stats.salesByWeekday.Friday, 2600);
  assert.equal(stats.salesByHour["17:00"], 2600);
  assert.equal(stats.newCustomers, 1);
  assert.equal(stats.returningCustomers, 1);
});

test("daily summary does not count a deposit as a cut", () => {
  const text = dailySummaryText({
    bills: [
      { method: "cash", total: 800, barberName: "Ali", voided: false },
      { method: "cash", total: 300, barberName: "?", voided: false, isService: false },
    ],
    newCustomers: 0,
    cashMatched: null,
    lowRatings: 0,
  });
  assert.match(text, /Today: 1 cuts, Rs 1,100/);
});
