# Setting up the live app

Everything below is done in a web browser, except two short commands that can be run from GitHub Codespaces or any computer with Node.js. Nothing needs Android Studio or a Mac.

## 1. Firebase project

1. Go to <https://console.firebase.google.com>, **Add project**, name it `ustara`. Google Analytics is optional.
2. **Upgrade to the Blaze (pay as you go) plan.** Cloud Functions need it. At one shop's size the usage should stay inside the free quotas; set a budget alert (for example USD 5) under *Usage and billing*.
3. **Build > Authentication > Get started > Phone**: enable it. Sign-in codes by SMS are billed per message by Google; add your own number under *Phone numbers for testing* while testing.
4. **Build > Firestore Database > Create database**, location `asia-south1 (Mumbai)`, production mode.
5. **Build > Storage > Get started**, same location.
6. **Project settings > General > Your apps**:
   - Add an **Android** app with package name `pk.ustara.ustara`.
   - Add an **iOS** app with bundle ID `pk.ustara.ustara`.
   - You don't need to download the config files. Copy these values instead: *Web API key*, *Project ID*, *Project number* (sender ID), *Storage bucket*, the Android *App ID* and the iOS *App ID*.

## 2. Repository secrets (so the cloud build makes the live app)

GitHub repository > **Settings > Secrets and variables > Actions > New repository secret**:

| Secret | Value |
| --- | --- |
| `FIREBASE_API_KEY` | Web API key |
| `FIREBASE_PROJECT_ID` | Project ID |
| `FIREBASE_SENDER_ID` | Project number |
| `FIREBASE_STORAGE_BUCKET` | e.g. `ustara-xxxx.firebasestorage.app` |
| `FIREBASE_ANDROID_APP_ID` | `1:...:android:...` |
| `FIREBASE_IOS_APP_ID` | `1:...:ios:...` |

The next build's APK then signs in with real phone numbers. Leave the secrets out to keep building the demo.

## 3. AI keys (free tiers)

- **Gemini**: <https://aistudio.google.com/apikey> > *Create API key*.
- **Groq** (backup, and Whisper speech-to-text): <https://console.groq.com/keys>.

The model names are settings, because free-tier models change often. Defaults: `gemini-flash-latest`, `whisper-large-v3`, `llama-3.3-70b-versatile`. To change them, set `GEMINI_MODEL`, `GROQ_STT_MODEL` or `GROQ_LLM_MODEL` in `functions/.env`. `AI_PROVIDERS=gemini,groq` sets the order to try.

Only the voice note and service and barber names are sent to the AI, never customer phone numbers.

## 4. Deploy the server (one time, then after changes)

From the repository folder, in a terminal with Node.js 22 (GitHub Codespaces works):

```
npm install -g firebase-tools
firebase login --no-localhost
firebase use --add            # pick the ustara project
firebase functions:secrets:set GEMINI_API_KEY
firebase functions:secrets:set GROQ_API_KEY
firebase functions:secrets:set WHATSAPP_TOKEN   # enter "none" until WhatsApp is set up
firebase functions:secrets:set SMTP_PASS        # nightly report email, see section 13 ("none" for now is fine)
firebase deploy               # asks for OWNER_PHONE: your number, e.g. +923001234567
cd functions && GOOGLE_CLOUD_PROJECT=<project-id> node scripts/seed.js
```

`seed.js` loads the services, prices, limits, membership plans and groom packages from the plan. Change prices later in Firestore (`services` collection) or ask for a Settings screen.

## 5. First sign-in

1. Install the live APK and sign in with the number you gave as `OWNER_PHONE`; you land in Owner mode.
2. **Me > Add staff member**: add each barber (name, phone, role Barber) and your partner (role Partner).
3. They install the app and sign in with that phone number; they land in their own mode.

## 6. WhatsApp messages (optional, later)

Automatic WhatsApp needs the WhatsApp Business **Cloud API** (Meta Business account, a phone number not used in the WhatsApp app, approved message templates). Until then the app uses free push notifications.

When ready: create templates `booking_confirmed` (name, time), `receipt_thanks` (name, amount, stamps left) and `daily_summary` (text), then set the `WHATSAPP_TOKEN` secret and `WHATSAPP_PHONE_ID` in `functions/.env`, and deploy again.

## 7. WhatsApp booking assistant (Stage 2)

Needs the Cloud API from step 6.

1. `firebase functions:secrets:set WHATSAPP_VERIFY_TOKEN` (any long random text) and deploy.
2. In the Meta app, **WhatsApp > Configuration > Webhook**: callback URL `https://asia-south1-<project-id>.cloudfunctions.net/whatsappWebhook`, verify token as above, subscribe to **messages**.
3. Add `address` and `mapsLink` to the `settings/shop` document so the assistant can share them.
4. Create the template `rebooking_nudge` (name) for the smart rebooking reminder.

Chats the assistant hands over (complaints, groom packages, anything unsure) appear in **Partner > Stock > WhatsApp chats for you**. Tap *Handled* to give the chat back to the assistant.

## 8. Shop TV

Install the APK on an Android TV box, sign in as the partner, then **Me > Open shop TV screen**. A long press closes it.

## 9. Door camera people counter (Stage 3, optional)

1. `firebase functions:secrets:set PEOPLE_COUNTER_KEY` and enter a long random word.
2. In the camera's (or NVR's) people-counting settings, set the HTTP notification to
   `https://asia-south1-<project-id>.cloudfunctions.net/peopleCount?key=<that word>&in=1`
   (add `&branch=<id>` for a second branch). Cameras that can't call a URL need a small relay; ask for one.
3. Owner > Home then shows "Came in (door camera)" next to the number of cuts and flags a gap of 5 or more.

## 10. iPhone

The cloud build compiles the iPhone app without signing. To install it on iPhones (TestFlight or the App Store) you need an Apple Developer account (about USD 99 a year). Decide if iPhone goes live at launch; see DECISIONS.md.

## 11. Voice on the phones
Voice uses the phone's own Google speech service. On each shop phone: open Google app settings > Voice > Languages and add **Urdu (Pakistan)**, and turn on offline speech if offered. For spoken answers, add Urdu under Settings > Text-to-speech (Google). Without these the mic still works through the AI (needs the AI keys in step 3), and typing always works.

## 12. Payment accounts
Owner > Me > Payment accounts: account title, JazzCash, Easypaisa, Raast ID, bank and IBAN, card machine. These show on Take Payment so the partner can tell customers where to send money.

## 13. Nightly report email (daily, weekly and monthly)

Every night at 11 pm Pakistan time the server emails the owner one report with three parts: today, the last 7 days and this month, each compared with the period before (sales, clients, average bill, services, barbers, new customers with names and phones, payments, expenses, no-shows, ratings, cash drawer).

1. In the app: Owner > Me > My profile. Type your email, tap Save. The "Nightly report email" switch turns it on or off.
2. Make a sending account. Free and simple: a Gmail address for the shop (for example ustara.reports@gmail.com). Turn on 2-step verification, then create an **App password** at https://myaccount.google.com/apppasswords.
3. In `functions/.env` add `SMTP_USER=ustara.reports@gmail.com` and, once the website is live, `WEB_PORTAL_URL=https://<project-id>.web.app/app/`. (Other providers: also set `SMTP_HOST` and `SMTP_PORT`.)
4. `firebase functions:secrets:set SMTP_PASS` and paste the app password, then `firebase deploy --only functions`.
5. Test: My profile > "Send today's report now".

The password stays in Google Secret Manager; it is never in the code or the repository.

## 14. Website and web portal

The website, the customer portal and the owner portal live in the second repository, https://github.com/azamali1144/ustara-web. Its README has the steps. In short: add a Web app in Firebase (Project settings > Your apps > Web), turn on Hosting, and add the repository secrets listed there. Every push to its main branch then builds this app for the web and puts everything on `https://<project-id>.web.app`.

Barbers and the partner cannot use the web portal (owner's decision); they see a "please use the phone app" page. The owner acting for them from Backoffice still works on the web.
