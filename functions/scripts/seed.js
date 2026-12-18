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

const plans = {
  monthly: { name: "USTARA Monthly", price: 2500, cutsPerMonth: 2, unlimitedBeard: true },
  monthly_plus: { name: "USTARA Monthly Plus", price: 4500, cutsPerMonth: 4, unlimitedBeard: true },
};

const packages = {
  groom: { name: "Groom package", description: "Haircut, straight-razor shave, facial, hot towel, styling", pricePerPerson: 6000, minutesPerPerson: 90 },
  groom_squad: { name: "Groom squad", description: "Haircut and beard styling for the groom's brothers and friends", pricePerPerson: 2000, minutesPerPerson: 45 },
};

(async () => {
  const batch = db.batch();
  for (const [id, s] of Object.entries(services)) batch.set(db.doc(`services/${id}`), { ...s, active: true }, { merge: true });
  batch.set(db.doc("settings/shop"), {
    openHour: 10, closeHour: 22, slotMinutes: 15, chairs: 3,
    partnerDiscountLimit: 300, partnerAdvanceLimit: 5000, partnerPurchaseLimit: 3000,
    cashDifferenceAlert: 500, stampsForFreeCut: 10, cancelCutoffHours: 2, barberEditWindowMinutes: 10,
    referralReward: 200, depositAmount: 300, noShowsForDeposit: 2,
  }, { merge: true });
  // Stage 3: memberships and wedding packages (edit prices in the console any time).
  for (const [id, p] of Object.entries(plans)) batch.set(db.doc(`membershipPlans/${id}`), { ...p, active: true }, { merge: true });
  for (const [id, p] of Object.entries(packages)) batch.set(db.doc(`packages/${id}`), { ...p, active: true }, { merge: true });
  batch.set(db.doc("branches/main"), { name: "USTARA", address: "" }, { merge: true });
  await batch.commit();
  console.log("Seeded services, settings, membership plans and packages. Add barbers from the app (Owner > invite staff) or the console.");
})();
