// Website and owner email: the public site data document and the nightly
// report email (today, last 7 days, this month).

import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { defineSecret, defineString } from "./platform/params";
import { HttpsError, onCall } from "./platform/https";
import { onSchedule } from "./platform/scheduler";
import nodemailer from "nodemailer";
import { buildReport, OwnerReport, ReportData, reportHtml, reportPeriods, reportSubject, reportText } from "./reports";
import { pkDayRange } from "./rules";

const SMTP_PASS = defineSecret("SMTP_PASS");
const SMTP_USER = defineString("SMTP_USER", { default: "", description: "Email account that sends the nightly report, e.g. a Gmail address" });
const SMTP_HOST = defineString("SMTP_HOST", { default: "smtp.gmail.com" });
const SMTP_PORT = defineString("SMTP_PORT", { default: "465" });
const REPORT_EMAIL = defineString("REPORT_EMAIL", { default: "", description: "Fallback address for the nightly report" });
const WEB_PORTAL_URL = defineString("WEB_PORTAL_URL", { default: "", description: "e.g. https://ustara.web.app/app/" });

const db = () => getFirestore();
const ms = (v: unknown) => (v instanceof Timestamp ? v.toMillis() : 0);

// ---------------------------------------------------------------------------
// Public site data: the website is open to everyone, but services, barbers and
// ratings are for signed-in users only. The server copies the safe parts here.

export async function refreshPublicSite(): Promise<void> {
  const { start, end } = pkDayRange(Date.now());
  const [services, barbers, settings, ratings, queue] = await Promise.all([
    db().collection("services").get(),
    db().collection("barbers").get(),
    db().doc("settings/shop").get(),
    db().collection("ratings").orderBy("createdAt", "desc").limit(60).get(),
    db()
      .collection("bookings")
      .where("start", ">=", Timestamp.fromMillis(start))
      .where("start", "<", Timestamp.fromMillis(end))
      .get(),
  ]);
  const names = new Map(barbers.docs.map((d) => [d.id, String(d.get("name") ?? "")]));
  const firstName = (n: string) => n.split(/[\s(]/)[0] ?? "";
  await db()
    .doc("public/site")
    .set({
      services: services.docs
        .filter((d) => d.get("active") !== false)
        .map((d) => ({ id: d.id, nameEn: d.get("nameEn") ?? "", nameUr: d.get("nameUr") ?? "", price: d.get("price") ?? 0, minutes: d.get("minutes") ?? 30 }))
        .sort((a, b) => a.price - b.price),
      barbers: barbers.docs
        .filter((d) => d.get("active") !== false)
        .map((d) => ({ id: d.id, name: d.get("name") ?? "", photoUrl: d.get("photoUrl") ?? null, rating: d.get("rating") ?? null, chair: d.get("chair") ?? 0 }))
        .sort((a, b) => a.chair - b.chair),
      openHour: settings.get("openHour") ?? 10,
      closeHour: settings.get("closeHour") ?? 22,
      reviews: ratings.docs
        .filter((d) => (d.get("stars") ?? 0) >= 4 && String(d.get("comment") ?? "").trim().length >= 8)
        .slice(0, 8)
        .map((d) => ({ stars: d.get("stars"), comment: String(d.get("comment")).slice(0, 240), name: firstName(String(d.get("customerName") ?? "")), barber: names.get(d.get("barberId")) ?? "" })),
      waiting: queue.docs.filter((d) => d.get("status") === "queued").length,
      updatedAt: Timestamp.now(),
    });
}

const refresh = async () => {
  await refreshPublicSite();
};
/**
 * "Publish to website now": the app calls this after the owner or partner
 * changes prices, barbers, settings or the website profile. (Firebase
 * database triggers need the paid plan, so the app asks instead.)
 */
export const refreshSite = onCall(async (req) => {
  const role = req.auth?.token.role;
  if (role !== "admin" && role !== "partner") throw new HttpsError("permission-denied", "Owner or partner only");
  await refreshPublicSite();
  return { ok: true };
});
/** Queue count, new reviews and any missed change, every 15 minutes while open. */
export const publicSiteTick = onSchedule({ schedule: "*/15 9-23 * * *", timeZone: "Asia/Karachi" }, refresh);

// ---------------------------------------------------------------------------
// Nightly owner report email

export async function loadReport(now: number): Promise<OwnerReport> {
  const periods = reportPeriods(now);
  const from = Math.min(...periods.map((p) => p.prevStart));
  // Four months back so "returning client" can see earlier visits.
  const history = Timestamp.fromMillis(Math.min(from, now - 120 * 24 * 3600_000));
  const since = Timestamp.fromMillis(from);
  const [bills, bookings, users, expenses, ratings, barbers, config] = await Promise.all([
    db().collection("bills").where("createdAt", ">=", history).get(),
    db().collection("bookings").where("start", ">=", since).get(),
    db().collection("users").where("registeredAt", ">=", since).get(),
    db().collection("expenses").where("createdAt", ">=", since).get(),
    db().collection("ratings").where("createdAt", ">=", since).get(),
    db().collection("barbers").get(),
    db().doc("config/app").get(),
  ]);
  const data: ReportData = {
    bills: bills.docs.map((d) => ({
      createdAt: ms(d.get("createdAt")),
      total: d.get("total") ?? 0,
      discount: d.get("discount") ?? 0,
      tip: d.get("tip") ?? 0,
      method: d.get("method") ?? "cash",
      barberId: d.get("barberId") ?? "",
      customerId: d.get("customerId") ?? "",
      customerName: d.get("customerName") ?? "",
      lines: d.get("lines") ?? [],
      voided: !!d.get("voided"),
      freeCutRedeemed: !!d.get("freeCutRedeemed"),
    })),
    bookings: bookings.docs.map((d) => ({ start: ms(d.get("start")), status: d.get("status") ?? "", source: d.get("source") ?? "app" })),
    newUsers: users.docs
      .filter((d) => (d.get("role") ?? "customer") === "customer")
      .map((d) => ({ name: d.get("name") ?? "", phone: d.get("phone") ?? "", registeredAt: ms(d.get("registeredAt")), source: sourceName(d.get("registeredBy")) })),
    expenses: expenses.docs.filter((d) => d.get("status") !== "rejected").map((d) => ({ amount: d.get("amount") ?? 0, note: d.get("note") ?? "", createdAt: ms(d.get("createdAt")) })),
    ratings: ratings.docs.map((d) => ({
      stars: d.get("stars") ?? 0,
      comment: d.get("comment") ?? "",
      barberId: d.get("barberId") ?? "",
      customerName: d.get("customerName") ?? "",
      createdAt: ms(d.get("createdAt")),
    })),
    barbers: new Map(barbers.docs.map((d) => [d.id, String(d.get("name") ?? d.id)])),
  };
  const cash = await db().doc(`cash/${pkDayRange(now).key}`).get();
  const texts = (config.get("texts") ?? {}) as Record<string, Record<string, string>>;
  const shopName = texts.en?.appName || "USTARA Barber Co.";
  return buildReport(
    data,
    now,
    shopName,
    cash.exists && cash.get("closedAt") ? { expected: cash.get("expectedCash") ?? 0, counted: cash.get("countedCash") ?? 0 } : null,
  );
}

function sourceName(by: unknown): string {
  return by === "app" ? "App" : by === "web" ? "Website" : by === "whatsapp" ? "WhatsApp" : by ? "At the shop" : "";
}

async function recipients(only?: string): Promise<string[]> {
  const admins = await db().collection("users").where("role", "==", "admin").get();
  const list = admins.docs
    .filter((d) => (only ? d.id === only : d.get("dailyReport") !== false))
    .map((d) => String(d.get("email") ?? "").trim())
    .filter((e) => /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(e));
  if (!list.length && REPORT_EMAIL.value() && !only) list.push(REPORT_EMAIL.value());
  return [...new Set(list)];
}

async function sendReport(to: string[], now = Date.now()): Promise<boolean> {
  if (!to.length) return false;
  if (!SMTP_USER.value() || !SMTP_PASS.value()) {
    console.warn("Report email not sent: set SMTP_USER and the SMTP_PASS secret (docs/SETUP.md)");
    return false;
  }
  const report = await loadReport(now);
  const port = Number(SMTP_PORT.value()) || 465;
  const mail = nodemailer.createTransport({
    host: SMTP_HOST.value(),
    port,
    secure: port === 465,
    auth: { user: SMTP_USER.value(), pass: SMTP_PASS.value() },
  });
  await mail.sendMail({
    from: `"${report.shopName}" <${SMTP_USER.value()}>`,
    to,
    subject: reportSubject(report),
    text: reportText(report),
    html: reportHtml(report, WEB_PORTAL_URL.value()),
  });
  await db().collection("reportEmails").add({ to: to.length, subject: reportSubject(report), createdAt: Timestamp.now() });
  return true;
}

/** Day end, 11 pm Pakistan time, after the 10 pm close and the cash count. */
export const dailyReportEmail = onSchedule({ schedule: "0 23 * * *", timeZone: "Asia/Karachi", secrets: [SMTP_PASS] }, async () => {
  await sendReport(await recipients());
});

/** "Send me today's report now" from the owner's profile. */
export const sendReportNow = onCall({ secrets: [SMTP_PASS] }, async (req) => {
  if (!req.auth || req.auth.token.role !== "admin") throw new HttpsError("permission-denied", "Owner only");
  const to = await recipients(req.auth.uid);
  if (!to.length) throw new HttpsError("failed-precondition", "Add your email in My profile first");
  const sent = await sendReport(to);
  if (!sent) throw new HttpsError("failed-precondition", "Email sending is not set up yet (SMTP_USER and SMTP_PASS)");
  return { sent: to.length };
});
