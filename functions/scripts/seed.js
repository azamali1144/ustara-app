// One-time setup: services, prices, the 3 chairs and shop settings.
// Run from the functions folder after `firebase login`:
//   GOOGLE_CLOUD_PROJECT=<project-id> node scripts/seed.js
// Edit the prices here or later in the Firebase console.
const { initializeApp, applicationDefault } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");

initializeApp({ credential: applicationDefault(), projectId: process.env.GOOGLE_CLOUD_PROJECT });
const db = getFirestore();

const services = {
  haircut: { nameEn: "Haircut", nameUr: "ہیئر کٹ", price: 800, minutes: 30 },
  fade: { nameEn: "Fade", nameUr: "فیڈ", price: 1000, minutes: 40 },
  beard: { nameEn: "Beard trim", nameUr: "داڑھی", price: 400, minutes: 15 },
  shave: { nameEn: "Straight-razor shave", nameUr: "شیو", price: 500, minutes: 20 },
  kids: { nameEn: "Kids cut", nameUr: "بچوں کا کٹ", price: 600, minutes: 25 },
  hot_towel: { nameEn: "Hot towel", nameUr: "گرم تولیہ", price: 200, minutes: 10 },
};

(async () => {
  const batch = db.batch();
  for (const [id, s] of Object.entries(services)) batch.set(db.doc(`services/${id}`), { ...s, active: true }, { merge: true });
  batch.set(db.doc("settings/shop"), {
    openHour: 10, closeHour: 22, slotMinutes: 15, chairs: 3,
    partnerDiscountLimit: 300, partnerAdvanceLimit: 5000, partnerPurchaseLimit: 3000,
    cashDifferenceAlert: 500, stampsForFreeCut: 10, cancelCutoffHours: 2, barberEditWindowMinutes: 10,
  }, { merge: true });
  await batch.commit();
  console.log("Seeded services and settings. Add barbers from the app (Owner > invite staff) or the console.");
})();
