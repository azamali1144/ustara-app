/**
 * Starting data: services and prices, shop settings, membership plans,
 * wedding packages and the main branch. Written automatically the first
 * time the owner signs in (nothing to run by hand), and never overwrites
 * anything the owner already changed.
 */
import { getFirestore } from "firebase-admin/firestore";

export const SEED_SERVICES = {
  haircut: { nameEn: "Haircut", nameUr: "ہیئر کٹ", price: 800, minutes: 30 },
  fade: { nameEn: "Fade", nameUr: "فیڈ", price: 1000, minutes: 40 },
  beard: { nameEn: "Beard trim", nameUr: "داڑھی", price: 400, minutes: 15 },
  shave: { nameEn: "Straight-razor shave", nameUr: "شیو", price: 500, minutes: 20 },
  kids: { nameEn: "Kids cut", nameUr: "بچوں کا کٹ", price: 600, minutes: 25 },
  hot_towel: { nameEn: "Hot towel", nameUr: "گرم تولیہ", price: 200, minutes: 10 },
};

export const SEED_SETTINGS = {
  openHour: 10,
  closeHour: 22,
  slotMinutes: 15,
  chairs: 3,
  partnerDiscountLimit: 300,
  partnerAdvanceLimit: 5000,
  partnerPurchaseLimit: 3000,
  cashDifferenceAlert: 500,
  stampsForFreeCut: 10,
  cancelCutoffHours: 2,
  barberEditWindowMinutes: 10,
  referralReward: 200,
  depositAmount: 300,
  noShowsForDeposit: 2,
};

const PLANS = {
  monthly: { name: "USTARA Monthly", price: 2500, cutsPerMonth: 2, unlimitedBeard: true },
  monthly_plus: { name: "USTARA Monthly Plus", price: 4500, cutsPerMonth: 4, unlimitedBeard: true },
};

const PACKAGES = {
  groom: { name: "Groom package", description: "Haircut, straight-razor shave, facial, hot towel, styling", pricePerPerson: 6000, minutesPerPerson: 90 },
  groom_squad: { name: "Groom squad", description: "Haircut and beard styling for the groom's brothers and friends", pricePerPerson: 2000, minutesPerPerson: 45 },
};

/** Seeds an empty shop. Returns true if it wrote anything. */
export async function seedIfEmpty(): Promise<boolean> {
  const db = getFirestore();
  const [services, shop] = await Promise.all([db.collection("services").limit(1).get(), db.doc("settings/shop").get()]);
  if (!services.empty && shop.exists) return false;
  const batch = db.batch();
  if (services.empty) {
    for (const [id, s] of Object.entries(SEED_SERVICES)) batch.set(db.doc(`services/${id}`), { ...s, active: true });
    for (const [id, p] of Object.entries(PLANS)) batch.set(db.doc(`membershipPlans/${id}`), { ...p, active: true }, { merge: true });
    for (const [id, p] of Object.entries(PACKAGES)) batch.set(db.doc(`packages/${id}`), { ...p, active: true }, { merge: true });
    batch.set(db.doc("branches/main"), { name: "USTARA", address: "" }, { merge: true });
  }
  if (!shop.exists) batch.set(db.doc("settings/shop"), SEED_SETTINGS);
  await batch.commit();
  return true;
}
