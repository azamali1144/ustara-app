// Not needed any more: the shop's starting services, prices and settings are
// written automatically the first time the owner signs in (src/seed.ts).
// To seed by hand anyway (for example a test project), from this folder:
//   npm run build && FIREBASE_SERVICE_ACCOUNT="$(cat key.json)" node scripts/seed.js
const { initAdmin } = require("../lib/platform/admin");
const { seedIfEmpty } = require("../lib/seed");

initAdmin();
seedIfEmpty().then((wrote) => console.log(wrote ? "Seeded the shop." : "Already set up; nothing changed."));
