import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
import { test } from "node:test";
import { codeHash, maskEmail, testPhones } from "../auth";
import { smsKinds } from "../notify";
import { normalizePkPhone } from "../sms";

test("Pakistani numbers in any common form become +92", () => {
  assert.equal(normalizePkPhone("0300 1234567"), "+923001234567");
  assert.equal(normalizePkPhone("+92 300 1234567"), "+923001234567");
  assert.equal(normalizePkPhone("3001234567"), "+923001234567");
  assert.equal(normalizePkPhone("923001234567"), "+923001234567");
  assert.equal(normalizePkPhone("042 1234567"), "");
  assert.equal(normalizePkPhone(""), "");
});

test("test numbers are read from TEST_PHONES", () => {
  const m = testPhones("03001110000:111111, +923002220000:222222,bad:1");
  assert.equal(m.get("+923001110000"), "111111");
  assert.equal(m.get("+923002220000"), "222222");
  assert.equal(m.size, 2);
});

test("codes are stored as a keyed hash, tied to the phone", () => {
  assert.notEqual(codeHash("+923001110000", "123456"), codeHash("+923002220000", "123456"));
  assert.match(codeHash("+923001110000", "123456"), /^[0-9a-f]{64}$/);
  assert.equal(maskEmail("azam@gmail.com"), "a***@gmail.com");
});

test("SMS goes only to the kinds a customer is waiting for", () => {
  assert.deepEqual([...smsKinds(undefined)].sort(), ["bookingConfirmed", "queueAlert", "reminder"]);
  assert.equal(smsKinds("none").size, 0);
  assert.deepEqual([...smsKinds("queueAlert")], ["queueAlert"]);
});

test("every timed job has a Netlify schedule", () => {
  const root = join(__dirname, "..", "..");
  const toml = readFileSync(join(root, "netlify.toml"), "utf8");
  const crons = readdirSync(join(root, "netlify", "src")).filter((f) => f.startsWith("cron-"));
  const used = crons.map((f) => readFileSync(join(root, "netlify", "src", f), "utf8")).join("\n");
  for (const f of crons) assert.match(toml, new RegExp(`\\[functions\\."${f.replace(".ts", "")}"\\]\\s*\\n\\s*schedule = "`), f);
  for (const job of ["messageJobs", "publicSiteTick", "dailySummary", "dailyReportEmail", "rebookingNudges"]) {
    assert.ok(used.includes(`runSchedule("${job}")`), job);
  }
});
