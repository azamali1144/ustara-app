/**
 * The small part of the firebase-functions API the server uses, so the same
 * code runs on any free Node host (Netlify Functions today). A callable keeps
 * the Firebase callable protocol, so the app calls it with
 * httpsCallableFromUrl and the user's ID token travels as before.
 */
import type { DecodedIdToken } from "firebase-admin/auth";

export type FunctionsErrorCode =
  | "ok"
  | "cancelled"
  | "unknown"
  | "invalid-argument"
  | "deadline-exceeded"
  | "not-found"
  | "already-exists"
  | "permission-denied"
  | "resource-exhausted"
  | "failed-precondition"
  | "aborted"
  | "out-of-range"
  | "unimplemented"
  | "internal"
  | "unavailable"
  | "data-loss"
  | "unauthenticated";

const HTTP_STATUS: Record<FunctionsErrorCode, number> = {
  ok: 200,
  cancelled: 499,
  unknown: 500,
  "invalid-argument": 400,
  "deadline-exceeded": 504,
  "not-found": 404,
  "already-exists": 409,
  "permission-denied": 403,
  "resource-exhausted": 429,
  "failed-precondition": 400,
  aborted: 409,
  "out-of-range": 400,
  unimplemented: 501,
  internal: 500,
  unavailable: 503,
  "data-loss": 500,
  unauthenticated: 401,
};

export class HttpsError extends Error {
  readonly httpStatus: number;
  constructor(
    readonly code: FunctionsErrorCode,
    message: string,
    readonly details?: unknown,
  ) {
    super(message);
    this.httpStatus = HTTP_STATUS[code] ?? 500;
  }
  /** The callable protocol's error body. */
  toJSON() {
    return { status: this.code.toUpperCase().replace(/-/g, "_"), message: this.message, ...(this.details === undefined ? {} : { details: this.details }) };
  }
}

export interface AuthData {
  uid: string;
  token: DecodedIdToken;
}

export interface CallableRequest<T = any> {
  data: T;
  auth?: AuthData;
  /** Caller's IP address, for rate limits on sign-in codes. */
  ip: string;
}

export interface CallOptions {
  secrets?: unknown[];
  timeoutSeconds?: number;
  region?: string;
}

export interface CallableFunction {
  readonly __kind: "call";
  run(req: CallableRequest): Promise<unknown>;
}

export function onCall(handler: (req: CallableRequest) => unknown): CallableFunction;
export function onCall(opts: CallOptions, handler: (req: CallableRequest) => unknown): CallableFunction;
export function onCall(a: CallOptions | ((req: CallableRequest) => unknown), b?: (req: CallableRequest) => unknown): CallableFunction {
  const handler = typeof a === "function" ? a : b!;
  return { __kind: "call", run: async (req) => handler(req) };
}

// ---------------------------------------------------------------------------
// Plain HTTP endpoints (webhooks), with an Express-like req/res.

export interface HttpRequest {
  method: string;
  query: Record<string, string | undefined>;
  body: any;
  headers: Record<string, string>;
}

export class HttpResponse {
  statusCode = 200;
  body: string | Uint8Array = "";
  headers: Record<string, string> = {};
  sent = false;
  status(code: number): this {
    this.statusCode = code;
    return this;
  }
  set(name: string, value: string): this {
    this.headers[name] = value;
    return this;
  }
  send(body: string | Uint8Array | object): this {
    // On a serverless host the reply goes out when the handler finishes, so
    // a handler that "acknowledges early" still runs to the end first.
    if (this.sent) return this;
    this.sent = true;
    if (typeof body === "string" || body instanceof Uint8Array) this.body = body;
    else {
      this.body = JSON.stringify(body);
      this.headers["Content-Type"] ??= "application/json";
    }
    return this;
  }
  json(body: object): this {
    return this.send(body);
  }
}

export interface RequestFunction {
  readonly __kind: "request";
  run(req: HttpRequest, res: HttpResponse): Promise<void>;
}

export function onRequest(handler: (req: HttpRequest, res: HttpResponse) => unknown): RequestFunction;
export function onRequest(opts: CallOptions, handler: (req: HttpRequest, res: HttpResponse) => unknown): RequestFunction;
export function onRequest(
  a: CallOptions | ((req: HttpRequest, res: HttpResponse) => unknown),
  b?: (req: HttpRequest, res: HttpResponse) => unknown,
): RequestFunction {
  const handler = typeof a === "function" ? a : b!;
  return {
    __kind: "request",
    run: async (req, res) => {
      await handler(req, res);
    },
  };
}
