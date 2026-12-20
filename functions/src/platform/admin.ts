/**
 * Connects the Admin SDK to the free Firebase project from any host.
 * FIREBASE_SERVICE_ACCOUNT holds the key file from Firebase console >
 * Project settings > Service accounts > Generate new private key (the whole
 * JSON, or the same JSON in base64).
 */
import { cert, getApps, initializeApp } from "firebase-admin/app";

export function initAdmin(): void {
  if (getApps().length) return;
  const raw = (process.env.FIREBASE_SERVICE_ACCOUNT ?? "").trim();
  if (!raw) {
    // Local emulators (FIRESTORE_EMULATOR_HOST) need only a project id.
    initializeApp({ projectId: process.env.FIREBASE_PROJECT_ID || process.env.GCLOUD_PROJECT || "demo-ustara" });
    return;
  }
  const json = JSON.parse(raw.startsWith("{") ? raw : Buffer.from(raw, "base64").toString("utf8"));
  initializeApp({ credential: cert(json), projectId: json.project_id });
}
