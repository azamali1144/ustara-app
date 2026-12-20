/**
 * Free email through the owner's Gmail (about 500 a day). Uses a Gmail app
 * password: Google Account > Security > 2-Step Verification > App passwords.
 *   SMTP_USER  the Gmail address
 *   SMTP_PASS  the 16-letter app password
 *   SMTP_HOST, SMTP_PORT  optional, default Gmail
 */
import nodemailer from "nodemailer";

export function mailReady(): boolean {
  return !!(process.env.SMTP_USER && process.env.SMTP_PASS);
}

export async function sendMail(to: string | string[], subject: string, text: string, html?: string): Promise<boolean> {
  if (!mailReady()) return false;
  const port = Number(process.env.SMTP_PORT || 465);
  const transport = nodemailer.createTransport({
    host: process.env.SMTP_HOST || "smtp.gmail.com",
    port,
    secure: port === 465,
    auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASS },
  });
  await transport.sendMail({ from: `USTARA <${process.env.SMTP_USER}>`, to, subject, text, html });
  return true;
}
