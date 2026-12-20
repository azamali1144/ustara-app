/**
 * Photos (logo, gallery, profile pictures, cash count) without Firebase
 * Storage, which needs the paid plan. Each picture is one document in
 * "images" (the free database holds 1 GB) and the server hands it out at
 * <server>/img/<id> with a long cache, so the CDN serves repeat views.
 */
import { createHash } from "node:crypto";
import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall, onRequest } from "./platform/https";

/** Firestore documents stop at 1 MiB; leave room for the other fields. */
export const MAX_IMAGE_BYTES = 900 * 1024;
const KINDS = ["avatar", "logo", "gallery", "cash"] as const;
type Kind = (typeof KINDS)[number];
const TYPES = new Set(["image/jpeg", "image/png", "image/webp"]);

/** Public address of this server, e.g. https://ustara-api.netlify.app */
export function serverUrl(): string {
  return (process.env.API_URL || process.env.URL || "").replace(/\/+$/, "");
}

export function imageUrl(id: string): string {
  return `${serverUrl()}/img/${id}`;
}

function sniff(bytes: Buffer): string | null {
  if (bytes[0] === 0xff && bytes[1] === 0xd8) return "image/jpeg";
  if (bytes.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))) return "image/png";
  if (bytes.subarray(0, 4).toString("ascii") === "RIFF" && bytes.subarray(8, 12).toString("ascii") === "WEBP") return "image/webp";
  return null;
}

/** Saves a picture and returns its id. */
export async function saveImage(
  bytes: Buffer,
  opts: { kind: Kind; contentType?: string; isPublic: boolean; by: string },
): Promise<string> {
  if (bytes.length === 0) throw new HttpsError("invalid-argument", "Empty picture");
  if (bytes.length > MAX_IMAGE_BYTES) throw new HttpsError("invalid-argument", "Picture is too big. Please pick a smaller one.");
  const type = sniff(bytes);
  if (!type || !TYPES.has(type)) throw new HttpsError("invalid-argument", "Only JPEG, PNG or WebP pictures");
  // Content-addressed: the same picture uploaded twice is stored once.
  const id = `${opts.kind}_${createHash("sha256").update(bytes).digest("hex").slice(0, 24)}`;
  await getFirestore()
    .doc(`images/${id}`)
    .set({ data: bytes, contentType: type, kind: opts.kind, public: opts.isPublic, size: bytes.length, by: opts.by, createdAt: Timestamp.now() });
  return id;
}

/**
 * Upload from the app: { kind, base64, replaces? }. Returns { id, url }.
 * Profile pictures are anyone's own; logo and gallery are owner only.
 */
export const uploadImage = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Please sign in");
  const kind = String(req.data?.kind ?? "") as Kind;
  if (!KINDS.includes(kind) || kind === "cash") throw new HttpsError("invalid-argument", "Unknown picture kind");
  const role = req.auth.token.role;
  if ((kind === "logo" || kind === "gallery") && role !== "admin") throw new HttpsError("permission-denied", "Owner only");
  const b64 = String(req.data?.base64 ?? "");
  if (b64.length > Math.ceil((MAX_IMAGE_BYTES * 4) / 3) + 8) throw new HttpsError("invalid-argument", "Picture is too big. Please pick a smaller one.");
  const id = await saveImage(Buffer.from(b64, "base64"), { kind, isPublic: true, by: req.auth.uid });
  return { id, url: imageUrl(id) };
});

/** GET /img/<id>: public pictures only; cash photos stay private. */
export const image = onRequest(async (req, res) => {
  const id = String(req.query.id ?? "").replace(/[^a-zA-Z0-9_-]/g, "");
  const doc = id ? await getFirestore().doc(`images/${id}`).get() : null;
  if (!doc?.exists || doc.get("public") !== true) {
    res.status(404).set("Cache-Control", "no-store").send("not found");
    return;
  }
  const data = doc.get("data") as Buffer | Uint8Array;
  res
    .status(200)
    .set("Content-Type", doc.get("contentType") ?? "image/jpeg")
    // Ids change whenever the picture changes, so it can be cached for good.
    .set("Cache-Control", "public, max-age=31536000, immutable")
    .send(new Uint8Array(data));
});

