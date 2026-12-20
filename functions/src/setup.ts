/**
 * Keeps the database's security rules and indexes in step with the code,
 * without the Firebase command line: the server publishes them itself when
 * they change (checked on the owner's sign-in and every 15 minutes).
 */
import { getApp } from "firebase-admin/app";
import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { getSecurityRules } from "firebase-admin/security-rules";
import { DB_CONFIG_VERSION, INDEXES, RULES } from "./generated/dbconfig";

export async function ensureDatabaseSetup(): Promise<"current" | "published" | "skipped"> {
  // Local emulators load the rules file themselves.
  if (process.env.FIRESTORE_EMULATOR_HOST) return "skipped";
  const db = getFirestore();
  const ref = db.doc("meta/setup");
  if ((await ref.get()).get("version") === DB_CONFIG_VERSION) return "current";

  await getSecurityRules().releaseFirestoreRulesetFromSource(RULES);
  const failed = await createIndexes();
  await ref.set({ version: DB_CONFIG_VERSION, publishedAt: Timestamp.now(), indexErrors: failed });
  return "published";
}

/** Creates any missing composite index (an existing one answers 409, which is fine). */
async function createIndexes(): Promise<string[]> {
  const app = getApp();
  const projectId = app.options.projectId;
  const credential = app.options.credential;
  if (!projectId || !credential) return ["no credentials"];
  const { access_token } = await credential.getAccessToken();
  const failed: string[] = [];
  for (const ix of INDEXES) {
    const url = `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/collectionGroups/${ix.collectionGroup}/indexes`;
    const r = await fetch(url, {
      method: "POST",
      headers: { Authorization: `Bearer ${access_token}`, "Content-Type": "application/json" },
      body: JSON.stringify({ queryScope: ix.queryScope, fields: ix.fields }),
    });
    if (!r.ok && r.status !== 409) {
      const why = `${ix.collectionGroup}: ${r.status} ${(await r.text()).slice(0, 200)}`;
      console.warn("Index not created", why);
      failed.push(why);
    }
  }
  return failed;
}
