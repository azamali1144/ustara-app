/**
 * Free SMS: the shop's own Android phone sends the texts with the open-source
 * "SMS Gateway for Android" app (https://sms-gate.app). The only cost is the
 * SIM's normal SMS bundle. No SMS company, no per-message fee.
 *
 * Netlify environment variables (from the app's Home screen, Cloud server):
 *   SMS_GATEWAY_USER, SMS_GATEWAY_PASS
 *   SMS_GATEWAY_URL   optional, default the free public cloud server
 */

const DEFAULT_URL = "https://api.sms-gate.app/3rdparty/v1/messages";

export function smsReady(): boolean {
  return !!(process.env.SMS_GATEWAY_USER && process.env.SMS_GATEWAY_PASS);
}

/** Pakistani mobile in +92 form, or "" if it does not look like one. */
export function normalizePkPhone(input: unknown): string {
  const digits = String(input ?? "").replace(/\D/g, "");
  if (/^923\d{9}$/.test(digits)) return `+${digits}`;
  if (/^03\d{9}$/.test(digits)) return `+92${digits.slice(1)}`;
  if (/^3\d{9}$/.test(digits)) return `+92${digits}`;
  return "";
}

export async function sendSms(phone: string, text: string): Promise<boolean> {
  if (!smsReady() || !phone) return false;
  const url = process.env.SMS_GATEWAY_URL || DEFAULT_URL;
  const auth = Buffer.from(`${process.env.SMS_GATEWAY_USER}:${process.env.SMS_GATEWAY_PASS}`).toString("base64");
  try {
    const r = await fetch(url, {
      method: "POST",
      headers: { Authorization: `Basic ${auth}`, "Content-Type": "application/json" },
      body: JSON.stringify({ textMessage: { text }, phoneNumbers: [phone], ttl: 600 }),
      signal: AbortSignal.timeout(10_000),
    });
    if (!r.ok) console.warn("SMS gateway refused", r.status, await r.text());
    return r.ok;
  } catch (e) {
    console.warn("SMS gateway unreachable", e);
    return false;
  }
}
