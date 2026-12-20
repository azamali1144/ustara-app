/**
 * Turns the server's functions into plain web handlers (Request -> Response)
 * so any free host can run them. Netlify entry points are in
 * ../netlify/functions; they only call these.
 *
 *   POST /api/<name>   callable functions (Firebase callable protocol, so the
 *                      app uses httpsCallableFromUrl with the user's token)
 *   GET  /img/<id>     public pictures
 *   ANY  /hook/<name>  webhooks: whatsappWebhook, peopleCount
 *   cron               runSchedule("<name>")
 */
import { getAuth } from "firebase-admin/auth";
import * as all from "./index";
import { initAdmin } from "./platform/admin";
import { AuthData, CallableFunction, HttpRequest, HttpResponse, HttpsError, RequestFunction } from "./platform/https";
import { ScheduledFunction } from "./platform/scheduler";

initAdmin();

type Fn = CallableFunction | RequestFunction | ScheduledFunction;
const exported = all as unknown as Record<string, Fn | undefined>;

function pick<K extends Fn["__kind"]>(kind: K): Map<string, Extract<Fn, { __kind: K }>> {
  const m = new Map<string, Extract<Fn, { __kind: K }>>();
  for (const [name, fn] of Object.entries(exported)) {
    if (fn && typeof fn === "object" && fn.__kind === kind) m.set(name, fn as Extract<Fn, { __kind: K }>);
  }
  return m;
}

export const callables = pick("call");
export const webhooks = pick("request");
export const schedules = pick("schedule");

function cors(req: Request): Record<string, string> {
  const allowed = (process.env.ALLOWED_ORIGINS ?? "*").split(",").map((x) => x.trim()).filter(Boolean);
  const origin = req.headers.get("origin") ?? "";
  const allow = allowed.includes("*") ? "*" : allowed.includes(origin) ? origin : allowed[0] ?? "";
  return {
    "Access-Control-Allow-Origin": allow,
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers": req.headers.get("access-control-request-headers") ?? "Authorization, Content-Type",
    "Access-Control-Max-Age": "86400",
    Vary: "Origin",
  };
}

function json(status: number, body: unknown, headers: Record<string, string>): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...headers, "Content-Type": "application/json; charset=utf-8" } });
}

/** Firestore Timestamps and Dates become ISO strings, like before. */
function plain(v: unknown): unknown {
  if (v === undefined) return null;
  if (v === null || typeof v !== "object") return v;
  if (v instanceof Date) return v.toISOString();
  if (typeof (v as { toDate?: unknown }).toDate === "function") return (v as { toDate(): Date }).toDate().toISOString();
  if (Array.isArray(v)) return v.map(plain);
  return Object.fromEntries(Object.entries(v as Record<string, unknown>).filter(([, x]) => x !== undefined).map(([k, x]) => [k, plain(x)]));
}

export async function handleCall(name: string, req: Request, ip = ""): Promise<Response> {
  const headers = cors(req);
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers });
  const fn = callables.get(name);
  if (!fn) return json(404, { error: { status: "NOT_FOUND", message: `No function ${name}` } }, headers);
  if (req.method !== "POST") return json(405, { error: { status: "INVALID_ARGUMENT", message: "POST only" } }, headers);
  try {
    let body: { data?: unknown };
    try {
      body = (await req.json()) as { data?: unknown };
    } catch {
      throw new HttpsError("invalid-argument", "Bad request");
    }
    let auth: AuthData | undefined;
    const bearer = /^Bearer\s+(.+)$/i.exec(req.headers.get("authorization") ?? "")?.[1];
    if (bearer) {
      try {
        const token = await getAuth().verifyIdToken(bearer);
        auth = { uid: token.uid, token };
      } catch {
        throw new HttpsError("unauthenticated", "Please sign in again");
      }
    }
    const result = await fn.run({ data: body?.data ?? null, auth, ip });
    return json(200, { result: plain(result) }, headers);
  } catch (e) {
    if (e instanceof HttpsError) return json(e.httpStatus, { error: e.toJSON() }, headers);
    console.error(`${name} failed`, e);
    return json(500, { error: { status: "INTERNAL", message: "Something went wrong. Please try again." } }, headers);
  }
}

async function runRequest(fn: RequestFunction, req: Request, query: Record<string, string | undefined>): Promise<Response> {
  const text = req.method === "GET" || req.method === "HEAD" ? "" : await req.text();
  let body: unknown = text;
  if ((req.headers.get("content-type") ?? "").includes("json")) {
    try {
      body = JSON.parse(text || "null");
    } catch {
      body = null;
    }
  } else if ((req.headers.get("content-type") ?? "").includes("x-www-form-urlencoded")) {
    body = Object.fromEntries(new URLSearchParams(text));
  }
  const url = new URL(req.url);
  const res = new HttpResponse();
  const httpReq: HttpRequest = {
    method: req.method,
    query: { ...Object.fromEntries(url.searchParams), ...query },
    body,
    headers: Object.fromEntries(req.headers),
  };
  try {
    await fn.run(httpReq, res);
  } catch (e) {
    console.error("webhook failed", e);
    if (!res.sent) res.status(500).send("error");
  }
  return new Response(res.body as string | Uint8Array<ArrayBuffer>, { status: res.statusCode, headers: res.headers });
}

export async function handleHook(name: string, req: Request): Promise<Response> {
  const fn = webhooks.get(name);
  if (!fn || name === "image") return new Response("not found", { status: 404 });
  return runRequest(fn, req, {});
}

export async function handleImage(id: string, req: Request): Promise<Response> {
  return runRequest(webhooks.get("image")!, req, { id });
}

export async function runSchedule(name: string): Promise<void> {
  const fn = schedules.get(name);
  if (!fn) throw new Error(`No scheduled job ${name}`);
  const started = Date.now();
  await fn.run();
  console.log(`${name} done in ${Date.now() - started} ms`);
}
