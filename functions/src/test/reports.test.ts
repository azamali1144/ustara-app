import { strict as assert } from "node:assert";
import { test } from "node:test";
import { buildReport, change, periodStats, ReportData, reportHtml, reportPeriods, reportSubject, reportText } from "../reports";

// 19 Dec 2026, 11 pm in Pakistan.
const NOW = Date.UTC(2026, 11, 19, 18, 0);
const pk = (day: number, h: number) => Date.UTC(2026, 11, day, h - 5, 0);

const bill = (day: number, h: number, total: number, barberId = "ali", customerId = "c1", extra = {}) => ({
  createdAt: pk(day, h),
  total,
  discount: 0,
  tip: 0,
  method: "cash",
  barberId,
  customerId,
  customerName: customerId,
  lines: [{ serviceId: "cut", name: "Haircut", price: total }],
  voided: false,
  ...extra,
});

const data: ReportData = {
  bills: [
    bill(2, 12, 800, "ali", "c1"),
    bill(19, 12, 800, "ali", "c1"),
    bill(19, 13, 1200, "bilal", "c2", { method: "jazzCash", tip: 100 }),
    bill(19, 14, 500, "ali", "c3", { voided: true }),
    bill(18, 15, 600, "ali", "c4"),
    bill(15, 11, 700, "bilal", "c5"),
    bill(25 - 30, 12, 999), // last month (6 Nov is not real; Date.UTC rolls back)
  ],
  bookings: [
    { start: pk(19, 12), status: "done", source: "app" },
    { start: pk(19, 16), status: "noShow", source: "web" },
    { start: pk(19, 13), status: "done", source: "walkIn" },
  ],
  newUsers: [{ name: "Hamza", phone: "+923001112222", registeredAt: pk(19, 11), source: "Website" }],
  expenses: [{ amount: 300, note: "tea", createdAt: pk(19, 10) }],
  ratings: [{ stars: 2, comment: "late", barberId: "ali", customerName: "c1", createdAt: pk(19, 13) }],
  barbers: new Map([["ali", "Ali"], ["bilal", "Bilal"]]),
};

test("report periods in Pakistan time", () => {
  const [today, week, month] = reportPeriods(NOW);
  assert.equal(today.start, pk(19, 0));
  assert.equal(today.end, pk(20, 0));
  assert.equal(week.start, pk(13, 0));
  assert.equal(month.start, pk(1, 0));
  assert.equal(month.prevStart, Date.UTC(2026, 10, 1) - 5 * 3600_000);
  assert.equal(month.prevEnd - month.prevStart, month.end - month.start);
});

test("period stats", () => {
  const [today] = reportPeriods(NOW);
  const s = periodStats(data, today.start, today.end);
  assert.equal(s.sales, 2000);
  assert.equal(s.clients, 2);
  assert.equal(s.averageBill, 1000);
  assert.equal(s.voidedBills, 1);
  assert.equal(s.tips, 100);
  assert.equal(s.expenses, 300);
  assert.equal(s.profit, 1700);
  assert.deepEqual(s.byMethod, { cash: 800, jazzCash: 1200 });
  assert.equal(s.returningClients, 1);
  assert.equal(s.newCustomers, 1);
  assert.deepEqual(s.bookings, { app: 1, web: 1, walkIn: 1, noShows: 1, cancelled: 0 });
  assert.equal(s.ratings.low, 1);
  assert.equal(s.barbers[0].name, "Ali");
  assert.equal(s.services[0].count, 2);
});

test("report text and html", () => {
  const r = buildReport(data, NOW, "USTARA Barber Co.", { expected: 1500, counted: 1400 });
  assert.equal(r.sections.length, 3);
  assert.equal(r.sections[1].now.clients, 4);
  assert.match(reportSubject(r), /Rs 2,000 today, 2 clients/);
  const html = reportHtml(r, "https://ustara.web.app/app/");
  assert.match(html, /short by Rs 100/);
  assert.match(html, /Hamza/);
  assert.match(html, /Last 7 days/);
  assert.match(html, /This month, December 2026/);
  assert.match(reportText(r), /New customers today/);
  assert.ok(!html.includes("<script"));
});

test("change text", () => {
  assert.equal(change(150, 100), "up 50%");
  assert.equal(change(50, 100), "down 50%");
  assert.equal(change(0, 0), "same");
  assert.equal(change(5, 0), "new");
});
