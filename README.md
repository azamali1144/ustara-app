# USTARA Barber Co. app

One Flutter app for Android and iPhone with four modes: **Customer**, **Barber**, **Partner** (manager) and **Owner** (admin). English and Urdu (right-to-left). Firebase backend.

This covers **Stage 1 (core app)**, **Stage 2 (growth)** and **Stage 3 (scale)** of the feature plan.

### Stage 1

| Role | What works |
| --- | --- |
| Customer | Phone sign-in, "Book again" in one tap, booking (service, barber or "any barber, fastest", live slots, family member), cancel up to 2 hours before, live wait time, join the queue from home, stamp card (10th cut free), visit history, rate the visit (1 to 2 stars alert the owner), promotions on/off |
| Barber | Today screen with next client, big "In chair" and "Done" buttons, voice entry with confirm card, earnings for today, week and month, break toggle |
| Partner | Floor board (3 chairs, queue, bookings, move barber, no-show), walk-in registration, counter billing (discount up to limit, free cut, cash/JazzCash/Easypaisa/Raast/card), bill delete requests, cash drawer open and close with expected amount |
| Owner | Today's dashboard, approvals inbox, alerts feed, floor view, add staff by phone |
| Server | Role checks on every money action, no-spam message rules, receipts, booking reminders, rating requests, 10:30 pm daily summary, Gemini/Groq voice AI |

### Stage 2

| Feature | Where |
| --- | --- |
| Referrals: Rs 200 credit for both people, used automatically on the next bill | Customer > Rewards; server `applyReferral` |
| Levels: Regular (3 visits), Gold (10), Brass (25) with perks | Customer > Rewards |
| Smart rebooking: one nudge when the customer's usual gap has passed, "we miss you" 2 weeks later, inside the no-spam rules | Server job, 11 am daily |
| WhatsApp booking assistant: prices, timings, location, books slots, hands over to the partner when unsure | Server `whatsappWebhook`; handovers in Partner > Stock |
| Payroll: salary + commission % on own bills + tips - approved advances; mark paid | Owner > Me; barbers request advances from Me |
| Stock and expenses: stock with reorder alerts, expenses by voice or form, purchases above Rs 3,000 need approval | Partner > Stock |
| Review helper: paste a review, AI drafts a polite reply | Owner > Me |
| Shop TV screen: chairs, queue, wait time and rotating offers (first names only) | Partner or Owner > Me > Open shop TV screen |

### Stage 3

| Feature | Where |
| --- | --- |
| Memberships: Rs 2,500 a month for 2 cuts or Rs 4,500 for 4, unlimited beard trims; covered automatically on the bill | Customer > Rewards (join); Partner > Stock > Shop requests (activate after payment) |
| No-show deposits: after 2 missed bookings the next booking needs a Rs 300 advance, taken off the bill | Customer > Home; Partner marks it paid in Shop requests |
| Ask the shop: plain questions about sales, barbers and busy times, answered from the shop's own numbers | Owner > Home |
| Groom and event packages: request a quote, partner sends a price (10% off for 4 or more people), customer accepts | Customer > Home; Partner > Stock > Shop requests |
| Footfall check: door camera count vs bills, flags a gap of 5 or more | Owner > Home; server `peopleCount` |
| Branches: add a branch, switch the dashboard between branches | Owner > Home and Me |

Every screen of every mode is also checked automatically in English and Urdu on a small phone (`test/tour_test.dart`); run it with `SHOTS=1` to save screenshots to `build/tour/`.

## Try it now (demo mode)

Open this link on an Android phone and install the file (allow "install unknown apps" when asked):

**https://github.com/azamali1144/ustara-app/releases/latest/download/ustara.apk**

Every push to `main` rebuilds it, and a newer build installs as an update over the old one. Builds from other branches are under the **Actions** tab, artifact **ustara-android-apk**.

Without Firebase settings the app runs in **demo mode**: sample barbers, bookings and bills, and you pick which role to try on the first screen. Nothing is sent anywhere.

## Going live

See [docs/SETUP.md](docs/SETUP.md) for the Firebase, AI and WhatsApp setup, and [docs/DECISIONS.md](docs/DECISIONS.md) for the defaults used where the plan left a choice open.

## Code map

- `lib/domain/` – pure shop rules (slots, queue, stamps, cash, permissions, voice parsing), unit tested
- `lib/data/` – `DemoBackend` (in memory) and `FirebaseBackend`
- `lib/features/` – screens per role
- `lib/l10n/` – English and Urdu text
- `functions/` – Cloud Functions (TypeScript): role-checked actions, message policy, AI, scheduled jobs
- `firestore.rules`, `storage.rules` – read access per role; clients cannot write money or roles

## Developing

```
flutter pub get
flutter test
cd functions && npm ci && npm test
```
