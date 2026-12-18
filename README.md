# USTARA Barber Co. app

One Flutter app for Android and iPhone with four modes: **Customer**, **Barber**, **Partner** (manager) and **Owner** (admin). English and Urdu (right-to-left). Firebase backend.

This is **Stage 1 (core app)** of the feature plan:

| Role | What works |
| --- | --- |
| Customer | Phone sign-in, "Book again" in one tap, booking (service, barber or "any barber, fastest", live slots, family member), cancel up to 2 hours before, live wait time, join the queue from home, stamp card (10th cut free), visit history, rate the visit (1 to 2 stars alert the owner), promotions on/off |
| Barber | Today screen with next client, big "In chair" and "Done" buttons, voice entry with confirm card, earnings for today, week and month, break toggle |
| Partner | Floor board (3 chairs, queue, bookings, move barber, no-show), walk-in registration, counter billing (discount up to limit, free cut, cash/JazzCash/Easypaisa/Raast/card), bill delete requests, cash drawer open and close with expected amount |
| Owner | Today's dashboard, approvals inbox, alerts feed, floor view, add staff by phone |
| Server | Role checks on every money action, no-spam message rules, receipts, booking reminders, rating requests, 10:30 pm daily summary, Gemini/Groq voice AI |

## Try it now (demo mode)

Every push builds an Android APK in GitHub Actions. Open the repository's **Actions** tab, pick the latest **Build** run, and download **ustara-android-apk** under *Artifacts*. Install it on an Android phone (allow "install unknown apps").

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
