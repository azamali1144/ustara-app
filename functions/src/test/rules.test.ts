import { strict as assert } from "node:assert";
import { test } from "node:test";
import { INTENT_ROLES, INTENTS, sanitize } from "../ai";
import { creditToUse, rebookNudge, referralCode, usualGapDays } from "../growth";
import {
  addVisit, barberFreeAt, checkDiscount, dailySummaryText, DEFAULT_SETTINGS, expectedCash, fastestBarber,
  formatRs, freeCutValue, freeSlots, pkDayRange, withinOpeningHours,
} from "../rules";

const pk = (h: number, m = 0) => Date.UTC(2027, 0, 12, h - 5, m);

test("discount limits", () => {
  assert.equal(checkDiscount("partner", 300, DEFAULT_SETTINGS), "allowed");
  assert.equal(checkDiscount("partner", 301, DEFAULT_SETTINGS), "needsApproval");
  assert.equal(checkDiscount("barber", 10, DEFAULT_SETTINGS), "notAllowed");
  assert.equal(checkDiscount("admin", 9999, DEFAULT_SETTINGS), "allowed");
});

test("slot conflicts and fastest barber", () => {
  const bookings = [{ barberId: "ali", start: pk(12), minutes: 30, status: "booked" }];
  assert.equal(barberFreeAt("ali", pk(12, 15), 30, bookings), false);
  assert.equal(barberFreeAt("ali", pk(12, 30), 30, bookings), true);
  const barbers = [{ id: "ali", active: true, onBreak: false }, { id: "bilal", active: true, onBreak: false }];
  assert.equal(fastestBarber(pk(12), 30, barbers, bookings), "bilal");
  assert.equal(fastestBarber(pk(12), 30, [barbers[0]], bookings), null);
});

test("opening hours use Pakistan time", () => {
  assert.equal(withinOpeningHours(pk(10), 30, DEFAULT_SETTINGS), true);
  assert.equal(withinOpeningHours(pk(21, 45), 30, DEFAULT_SETTINGS), false);
  assert.equal(withinOpeningHours(pk(9, 45), 30, DEFAULT_SETTINGS), false);
});

test("stamps and free cuts", () => {
  assert.deepEqual(addVisit({ stamps: 9, freeCuts: 0, visits: 9 }, 10, false), { stamps: 0, freeCuts: 1, visits: 10 });
  assert.deepEqual(addVisit({ stamps: 0, freeCuts: 1, visits: 10 }, 10, true), { stamps: 0, freeCuts: 0, visits: 11 });
  assert.equal(freeCutValue([{ serviceId: "fade", price: 1000 }, { serviceId: "beard", price: 400 }]), 1000);
});

test("expected cash", () => {
  assert.equal(
    expectedCash(5000, [
      { method: "cash", total: 800, tip: 100, voided: false },
      { method: "jazzCash", total: 1000, tip: 0, voided: false },
      { method: "cash", total: 500, tip: 0, voided: true },
    ]),
    5900,
  );
});

test("Pakistan day boundaries", () => {
  const r = pkDayRange(Date.UTC(2027, 0, 12, 20)); // 1 am on 13 Jan in Pakistan
  assert.equal(r.key, "2027-01-13");
  assert.equal(r.start, Date.UTC(2027, 0, 12, 19));
});

test("summary reads like the plan's example", () => {
  const text = dailySummaryText({
    bills: [
      { method: "cash", total: 18200, barberName: "Ali", voided: false },
      { method: "jazzCash", total: 9200, barberName: "Ali", voided: false },
    ],
    newCustomers: 14,
    busiestHour: 18,
    cashMatched: true,
    lowRatings: 0,
    topBarber: { name: "Ali", cuts: 13, rating: 4.9 },
  });
  assert.equal(text, "Today: 2 cuts, Rs 27,400 (cash 18,200, jazzCash 9,200). Busiest 6 pm to 7 pm. Ali 13 cuts, rating 4.9. Cash matched. 14 new customers.");
  assert.equal(formatRs(120000), "Rs 1,20,000");
});

test("AI output is limited to known values", () => {
  const ctx = { services: [{ id: "fade", nameEn: "Fade" }], barbers: ["Ali"], language: "ur" };
  const a = sanitize({ intent: "deleteEverything", serviceIds: ["fade", "x"], amount: -5, method: "bitcoin", toBarberName: "Eve" }, ctx, "t");
  assert.equal(a.intent, "unknown");
  assert.deepEqual(a.serviceIds, ["fade"]);
  assert.equal(a.amount, null);
  assert.equal(a.method, null);
  assert.equal(a.toBarberName, null);
});

test("voice agent: screens and roles are checked", () => {
  const ctx = { services: [], barbers: [], language: "ur", role: "partner", screen: "counter" };
  assert.equal(sanitize({ intent: "navigate", target: "cash" }, ctx, "t").target, "cash");
  assert.equal(sanitize({ intent: "navigate", target: "inbox" }, ctx, "t").target, null);
  assert.equal(sanitize({ intent: "switchLanguage", language: "fr" }, ctx, "t").language, null);
  for (const i of INTENTS) assert.ok(INTENT_ROLES[i].length > 0, i);
  assert.ok(!INTENT_ROLES.pendingApprovals.includes("partner"));
  assert.ok(!INTENT_ROLES.completeService.includes("customer"));
});


test("growth rules match the app", () => {
  // Same code as lib/domain/growth.dart for the same name and id.
  assert.match(referralCode("Hamza", "c1"), /^HAMZ\d{4}$/);
  const d = (m: number, day: number) => Date.UTC(2027, m - 1, day);
  const visits = [d(1, 1), d(1, 25), d(2, 18), d(3, 30)];
  assert.equal(usualGapDays(visits), 24);
  assert.equal(rebookNudge(visits, d(4, 20)), "none");
  assert.equal(rebookNudge(visits, d(4, 24)), "reminder");
  assert.equal(rebookNudge(visits, d(5, 8)), "missYou");
  assert.equal(creditToUse(200, 1000, 900), 100);
  assert.equal(creditToUse(200, 1000, 0), 200);
});

test("free slots for the WhatsApp assistant", () => {
  const barbers = [{ id: "ali", active: true, onBreak: false }];
  const busy = [{ barberId: "ali", start: Date.UTC(2027, 0, 12, 5), minutes: 60, status: "booked" }]; // 10 to 11 am PKT
  const slots = freeSlots(Date.UTC(2027, 0, 12, 7), 30, barbers, busy, DEFAULT_SETTINGS, 0, 30);
  assert.equal(slots[0], Date.UTC(2027, 0, 12, 6)); // 11 am PKT
  assert.equal(slots.at(-1), Date.UTC(2027, 0, 12, 16, 30)); // 9:30 pm PKT
});
