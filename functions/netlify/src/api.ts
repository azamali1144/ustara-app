// POST /api/<name>: the app's server calls (see src/server.ts).
import type { Context } from "@netlify/functions";
import { handleCall } from "../../src/server";

export default async (req: Request, context: Context) => handleCall(lastPart(req.url), req, context.ip);

export function lastPart(url: string): string {
  return decodeURIComponent(new URL(url).pathname.split("/").filter(Boolean).pop() ?? "");
}
