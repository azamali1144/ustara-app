// End-of-day report for the owner: today, the last 7 days and this month,
// each compared with the period before. Pure functions, so they are tested
// without Firebase; reportEmail.ts loads the data and sends the email.

import { formatRs } from "./rules";

const DAY = 24 * 3600_000;
const PK = 5 * 3600_000;

export interface ReportBill {
  createdAt: number;
  total: number;
  discount: number;
  tip: number;
  method: string;
  barberId: string;
  customerId: string;
  customerName: string;
  lines: { serviceId: string; name: string; price: number }[];
  voided: boolean;
  freeCutRedeemed?: boolean;
}

export interface ReportBooking {
  start: number;
  status: string;
  source: string;
}

export interface ReportUser {
  name: string;
  phone: string;
  registeredAt: number;
  source?: string;
}

export interface ReportData {
  bills: ReportBill[];
  bookings: ReportBooking[];
  newUsers: ReportUser[];
  expenses: { amount: number; note: string; createdAt: number }[];
  ratings: { stars: number; comment: string; barberId: string; customerName: string; createdAt: number }[];
  barbers: Map<string, string>;
}

export interface Period {
  key: "today" | "week" | "month";
  label: string;
  start: number;
  end: number;
  prevStart: number;
  prevEnd: number;
}

/** Today, the last 7 days and this month to date, in Pakistan time. */
export function reportPeriods(now: number): Period[] {
  const local = new Date(now + PK);
  const dayStart = Date.UTC(local.getUTCFullYear(), local.getUTCMonth(), local.getUTCDate()) - PK;
  const end = dayStart + DAY;
  const monthStart = Date.UTC(local.getUTCFullYear(), local.getUTCMonth(), 1) - PK;
  const prevMonthStart = Date.UTC(local.getUTCFullYear(), local.getUTCMonth() - 1, 1) - PK;
  // Same number of days last month, so a part month compares fairly.
  const prevMonthEnd = Math.min(prevMonthStart + (end - monthStart), monthStart);
  const fmt = (t: number) =>
    new Date(t + PK).toLocaleDateString("en-GB", { day: "numeric", month: "short", timeZone: "UTC" });
  return [
    { key: "today", label: `Today, ${fmt(dayStart)}`, start: dayStart, end, prevStart: dayStart - DAY, prevEnd: dayStart },
    { key: "week", label: `Last 7 days, ${fmt(end - 7 * DAY)} to ${fmt(dayStart)}`, start: end - 7 * DAY, end, prevStart: end - 14 * DAY, prevEnd: end - 7 * DAY },
    {
      key: "month",
      label: `This month, ${new Date(dayStart + PK).toLocaleDateString("en-GB", { month: "long", year: "numeric", timeZone: "UTC" })}`,
      start: monthStart,
      end,
      prevStart: prevMonthStart,
      prevEnd: prevMonthEnd,
    },
  ];
}

export interface PeriodStats {
  sales: number;
  clients: number;
  averageBill: number;
  tips: number;
  discounts: number;
  freeCuts: number;
  expenses: number;
  profit: number;
  byMethod: Record<string, number>;
  services: { name: string; count: number; money: number }[];
  barbers: { name: string; clients: number; sales: number; rating: number | null }[];
  newCustomers: number;
  returningClients: number;
  bookings: { app: number; web: number; walkIn: number; noShows: number; cancelled: number };
  ratings: { count: number; average: number | null; low: number };
  busiestHour: number | null;
  voidedBills: number;
}

function inRange(t: number, a: number, b: number) {
  return t >= a && t < b;
}

export function periodStats(d: ReportData, start: number, end: number): PeriodStats {
  const all = d.bills.filter((b) => inRange(b.createdAt, start, end));
  const bills = all.filter((b) => !b.voided);
  const service = bills.filter((b) => b.barberId);
  const sales = bills.reduce((s, b) => s + b.total, 0);
  const byMethod: Record<string, number> = {};
  for (const b of bills) byMethod[b.method] = (byMethod[b.method] ?? 0) + b.total;

  const svc = new Map<string, { name: string; count: number; money: number }>();
  for (const b of service) {
    for (const l of b.lines) {
      const s = svc.get(l.serviceId) ?? { name: l.name, count: 0, money: 0 };
      s.count++;
      s.money += l.price;
      svc.set(l.serviceId, s);
    }
  }

  const ratings = d.ratings.filter((r) => inRange(r.createdAt, start, end));
  const per = new Map<string, { clients: number; sales: number; stars: number[] }>();
  for (const b of service) {
    const p = per.get(b.barberId) ?? { clients: 0, sales: 0, stars: [] };
    p.clients++;
    p.sales += b.total;
    per.set(b.barberId, p);
  }
  for (const r of ratings) {
    if (!r.barberId) continue;
    const p = per.get(r.barberId) ?? { clients: 0, sales: 0, stars: [] };
    p.stars.push(r.stars);
    per.set(r.barberId, p);
  }

  const hours = new Map<number, number>();
  for (const b of service) {
    const h = new Date(b.createdAt + PK).getUTCHours();
    hours.set(h, (hours.get(h) ?? 0) + 1);
  }

  // A returning client had a bill before this period started.
  const firstSeen = new Map<string, number>();
  for (const b of d.bills) {
    if (b.voided || !b.customerId) continue;
    firstSeen.set(b.customerId, Math.min(firstSeen.get(b.customerId) ?? Infinity, b.createdAt));
  }
  const clientsHere = new Set(service.map((b) => b.customerId).filter((c) => c && !c.startsWith("walkin-")));
  const returning = [...clientsHere].filter((c) => (firstSeen.get(c) ?? Infinity) < start).length;

  const bookings = d.bookings.filter((b) => inRange(b.start, start, end));
  const expenses = d.expenses.filter((e) => inRange(e.createdAt, start, end)).reduce((s, e) => s + e.amount, 0);
  const avg = (xs: number[]) => (xs.length ? xs.reduce((s, x) => s + x, 0) / xs.length : null);

  return {
    sales,
    clients: service.length,
    averageBill: service.length ? Math.round(service.reduce((s, b) => s + b.total, 0) / service.length) : 0,
    tips: bills.reduce((s, b) => s + (b.tip ?? 0), 0),
    discounts: bills.reduce((s, b) => s + (b.discount ?? 0), 0),
    freeCuts: bills.filter((b) => b.freeCutRedeemed).length,
    expenses,
    profit: sales - expenses,
    byMethod,
    services: [...svc.values()].sort((a, b) => b.count - a.count || b.money - a.money),
    barbers: [...per.entries()]
      .map(([id, p]) => ({ name: d.barbers.get(id) ?? id, clients: p.clients, sales: p.sales, rating: avg(p.stars) }))
      .sort((a, b) => b.clients - a.clients),
    newCustomers: d.newUsers.filter((u) => inRange(u.registeredAt, start, end)).length,
    returningClients: returning,
    bookings: {
      app: bookings.filter((b) => b.source === "app").length,
      web: bookings.filter((b) => b.source === "web").length,
      walkIn: bookings.filter((b) => b.source === "walkIn" || b.source === "counter").length,
      noShows: bookings.filter((b) => b.status === "noShow").length,
      cancelled: bookings.filter((b) => b.status === "cancelled").length,
    },
    ratings: { count: ratings.length, average: avg(ratings.map((r) => r.stars)), low: ratings.filter((r) => r.stars <= 2).length },
    busiestHour: [...hours.entries()].sort((a, b) => b[1] - a[1])[0]?.[0] ?? null,
    voidedBills: all.length - bills.length,
  };
}

export interface ReportSection {
  period: Period;
  now: PeriodStats;
  before: PeriodStats;
}

export interface OwnerReport {
  shopName: string;
  sections: ReportSection[];
  newCustomersToday: ReportUser[];
  lowRatingsToday: { stars: number; comment: string; customerName: string; barber: string }[];
  cash: { expected: number; counted: number } | null;
}

export function buildReport(
  d: ReportData,
  now: number,
  shopName = "USTARA Barber Co.",
  cash: { expected: number; counted: number } | null = null,
): OwnerReport {
  const periods = reportPeriods(now);
  const today = periods[0];
  return {
    shopName,
    sections: periods.map((p) => ({ period: p, now: periodStats(d, p.start, p.end), before: periodStats(d, p.prevStart, p.prevEnd) })),
    newCustomersToday: d.newUsers.filter((u) => inRange(u.registeredAt, today.start, today.end)).sort((a, b) => a.registeredAt - b.registeredAt),
    lowRatingsToday: d.ratings
      .filter((r) => inRange(r.createdAt, today.start, today.end) && r.stars <= 2)
      .map((r) => ({ stars: r.stars, comment: r.comment, customerName: r.customerName, barber: d.barbers.get(r.barberId) ?? "" })),
    cash,
  };
}

// ---------------------------------------------------------------------------
// Formatting

const METHODS: Record<string, string> = { cash: "Cash", jazzCash: "JazzCash", easypaisa: "Easypaisa", raast: "Raast", card: "Card" };

export function change(now: number, before: number): string {
  if (before === 0) return now === 0 ? "same" : "new";
  const pct = Math.round(((now - before) / before) * 100);
  return pct === 0 ? "same" : pct > 0 ? `up ${pct}%` : `down ${-pct}%`;
}

function hourText(h: number | null): string {
  if (h === null) return "-";
  const am = h < 12 ? "am" : "pm";
  const n = h % 12 === 0 ? 12 : h % 12;
  return `${n} ${am}`;
}

function esc(s: string): string {
  return s.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!);
}

function timeText(t: number): string {
  return new Date(t).toLocaleTimeString("en-PK", { timeZone: "Asia/Karachi", hour: "numeric", minute: "2-digit" });
}

export function reportSubject(r: OwnerReport): string {
  const t = r.sections[0];
  return `${r.shopName}: ${formatRs(t.now.sales)} today, ${t.now.clients} clients (${t.period.label.replace("Today, ", "")})`;
}

/** Plain text version, for mail apps that don't show HTML. */
export function reportText(r: OwnerReport): string {
  const out: string[] = [`${r.shopName} end-of-day report`, ""];
  for (const s of r.sections) {
    const n = s.now;
    out.push(`== ${s.period.label} ==`);
    out.push(`Sales ${formatRs(n.sales)} (${change(n.sales, s.before.sales)}), clients ${n.clients} (${change(n.clients, s.before.clients)}), average bill ${formatRs(n.averageBill)}`);
    out.push(`Expenses ${formatRs(n.expenses)}, after expenses ${formatRs(n.profit)}, discounts ${formatRs(n.discounts)}, tips ${formatRs(n.tips)}`);
    out.push(`New customers ${n.newCustomers}, returning clients ${n.returningClients}, no-shows ${n.bookings.noShows}`);
    if (n.services.length) out.push(`Services: ${n.services.map((x) => `${x.name} ${x.count}`).join(", ")}`);
    if (n.barbers.length) out.push(`Barbers: ${n.barbers.map((b) => `${b.name} ${b.clients} clients ${formatRs(b.sales)}`).join("; ")}`);
    out.push("");
  }
  if (r.newCustomersToday.length) {
    out.push("New customers today:");
    for (const u of r.newCustomersToday) out.push(`- ${u.name || "No name"} ${u.phone} at ${timeText(u.registeredAt)}`);
  }
  return out.join("\n");
}

const BRASS = "#C9A45C";
const CHARCOAL = "#17191E";
const DARK_BRASS = "#8A6A2B";

function kpi(label: string, value: string, delta: string): string {
  const color = delta.startsWith("up") || delta === "new" ? "#1E7B45" : delta.startsWith("down") ? "#B3261E" : "#666";
  return `<td style="padding:10px;border:1px solid #e7dfcf;background:#fff;width:25%;vertical-align:top">
<div style="font-size:12px;color:#666">${esc(label)}</div>
<div style="font-size:20px;font-weight:700;color:${CHARCOAL}">${esc(value)}</div>
<div style="font-size:12px;color:${color}">${esc(delta)}</div></td>`;
}

function table(head: string[], rows: string[][]): string {
  if (!rows.length) return `<p style="color:#666;font-size:13px">Nothing yet.</p>`;
  const th = head.map((h, i) => `<th style="text-align:${i ? "right" : "left"};padding:6px 8px;border-bottom:2px solid ${BRASS};font-size:12px">${esc(h)}</th>`).join("");
  const body = rows
    .map((r) => `<tr>${r.map((c, i) => `<td style="text-align:${i ? "right" : "left"};padding:6px 8px;border-bottom:1px solid #eee;font-size:13px">${esc(c)}</td>`).join("")}</tr>`)
    .join("");
  return `<table cellpadding="0" cellspacing="0" style="width:100%;border-collapse:collapse;margin:6px 0 14px">${`<tr>${th}</tr>`}${body}</table>`;
}

function sectionHtml(s: ReportSection): string {
  const n = s.now;
  const b = s.before;
  const vs = s.period.key === "today" ? "vs yesterday" : s.period.key === "week" ? "vs the 7 days before" : "vs same days last month";
  return `<h2 style="font-family:Georgia,serif;color:${DARK_BRASS};font-size:18px;margin:26px 0 4px">${esc(s.period.label)}</h2>
<div style="font-size:12px;color:#666;margin-bottom:8px">Changes are ${vs}</div>
<table cellpadding="0" cellspacing="0" style="width:100%;border-collapse:collapse"><tr>
${kpi("Sales", formatRs(n.sales), change(n.sales, b.sales))}
${kpi("Clients", String(n.clients), change(n.clients, b.clients))}
${kpi("Average bill", formatRs(n.averageBill), change(n.averageBill, b.averageBill))}
${kpi("After expenses", formatRs(n.profit), change(n.profit, b.profit))}
</tr><tr>
${kpi("New customers", String(n.newCustomers), change(n.newCustomers, b.newCustomers))}
${kpi("Returning clients", String(n.returningClients), change(n.returningClients, b.returningClients))}
${kpi("Rating", n.ratings.average === null ? "-" : `${n.ratings.average.toFixed(1)} / 5`, `${n.ratings.count} ratings, ${n.ratings.low} low`)}
${kpi("Busiest hour", hourText(n.busiestHour), `${n.bookings.noShows} no-shows`)}
</tr></table>
<h3 style="font-size:14px;margin:14px 0 0">Services</h3>
${table(["Service", "Count", "Money"], n.services.map((x) => [x.name, String(x.count), formatRs(x.money)]))}
<h3 style="font-size:14px;margin:4px 0 0">Barbers</h3>
${table(["Barber", "Clients", "Sales", "Rating"], n.barbers.map((x) => [x.name, String(x.clients), formatRs(x.sales), x.rating === null ? "-" : x.rating.toFixed(1)]))}
<h3 style="font-size:14px;margin:4px 0 0">Money</h3>
${table(
  ["Item", "Amount"],
  [
    ...Object.entries(n.byMethod).map(([m, v]) => [`Paid by ${METHODS[m] ?? m}`, formatRs(v)]),
    ["Discounts given", formatRs(n.discounts)],
    ["Free cuts", String(n.freeCuts)],
    ["Tips", formatRs(n.tips)],
    ["Expenses", formatRs(n.expenses)],
    ["Deleted bills", String(n.voidedBills)],
  ],
)}
<h3 style="font-size:14px;margin:4px 0 0">Bookings</h3>
${table(
  ["Where from", "Count"],
  [
    ["App", String(n.bookings.app)],
    ["Website", String(n.bookings.web)],
    ["Walk-in", String(n.bookings.walkIn)],
    ["No-shows", String(n.bookings.noShows)],
    ["Cancelled", String(n.bookings.cancelled)],
  ],
)}`;
}

export function reportHtml(r: OwnerReport, portalUrl = ""): string {
  const today = r.sections[0];
  const alerts: string[] = [];
  if (r.cash) {
    const diff = r.cash.counted - r.cash.expected;
    alerts.push(diff === 0 ? "Cash drawer matched." : `Cash drawer ${diff > 0 ? "over" : "short"} by ${formatRs(Math.abs(diff))}.`);
  } else {
    alerts.push("Cash drawer was not closed today.");
  }
  for (const x of r.lowRatingsToday) alerts.push(`${x.stars} star rating from ${x.customerName}${x.barber ? ` for ${x.barber}` : ""}${x.comment ? `: "${x.comment}"` : ""}`);
  if (today.now.voidedBills) alerts.push(`${today.now.voidedBills} bill(s) deleted today.`);

  const newRows = r.newCustomersToday.map((u) => [u.name || "No name", u.phone, timeText(u.registeredAt), u.source ?? ""]);
  return `<!DOCTYPE html><html><body style="margin:0;background:#F4EFE6;font-family:Arial,Helvetica,sans-serif;color:${CHARCOAL}">
<div style="max-width:680px;margin:0 auto;padding:16px">
<div style="background:${CHARCOAL};color:${BRASS};padding:18px 20px;border-radius:8px 8px 0 0">
<div style="font-family:Georgia,serif;font-size:22px;letter-spacing:2px">${esc(r.shopName.toUpperCase())}</div>
<div style="color:#F4EFE6;font-size:13px;margin-top:4px">End-of-day report: today, last 7 days and this month</div></div>
<div style="background:#FBF8F2;padding:4px 20px 20px;border-radius:0 0 8px 8px">
<h3 style="font-size:14px;margin:16px 0 4px">Needs your eye</h3>
<ul style="margin:0;padding-left:18px;font-size:13px">${alerts.map((a) => `<li>${esc(a)}</li>`).join("")}</ul>
<h3 style="font-size:14px;margin:16px 0 0">New customers today (${r.newCustomersToday.length})</h3>
${table(["Name", "Phone", "Joined", "From"], newRows)}
${r.sections.map(sectionHtml).join("\n")}
${portalUrl ? `<p style="margin-top:22px"><a href="${esc(portalUrl)}" style="background:${BRASS};color:${CHARCOAL};padding:10px 16px;border-radius:6px;text-decoration:none;font-weight:700">Open the owner portal</a></p>` : ""}
<p style="font-size:11px;color:#888;margin-top:18px">Sent every night by the USTARA app. Turn it off or change the email in Owner &gt; Me &gt; My profile.</p>
</div></div></body></html>`;
}
