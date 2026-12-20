# Setting up the live app (free, no card)

Everything is done in a web browser. Nothing needs a credit card, the Firebase Blaze plan, Android Studio or a Mac.

| Part | Free service | Free limit (one shop uses a small part of it) |
| --- | --- | --- |
| Database, accounts, website hosting, push notifications | Firebase **Spark** plan | 50,000 reads and 20,000 writes a day, 1 GB data, 10 GB hosting |
| Server (bookings, bills, sign-in codes, photos, reports) | **Netlify** free plan | 300 credits a month. If they ever run out the server pauses until next month; Netlify never bills you |
| Sign-in codes and a few customer texts | **SMS Gateway for Android** on the shop's phone | Free app and free relay; uses the SIM's normal SMS bundle |
| Email (nightly report, codes by email) | The shop's **Gmail** | About 500 emails a day |
| AI (voice, Ask the shop, review replies) | Gemini and Groq free tiers | Plenty for one shop |

## 1. Firebase project (stay on Spark)

1. <https://console.firebase.google.com> > your project (or **Add project**). **Do not upgrade to Blaze.** Nothing here needs it.
2. **Build > Authentication > Get started.** You don't need to turn on any sign-in method: the USTARA server signs people in with its own SMS codes.
3. **Build > Firestore Database > Create database**, location `asia-south1 (Mumbai)`, production mode. (Skip Storage: photos are kept in the database.)
4. **Project settings > General > Your apps**: add an **Android** app (package `pk.ustara.ustara`), an **iOS** app (bundle `pk.ustara.ustara`) and a **Web** app. Copy the *Web API key*, *Project ID*, *Project number* (sender ID) and each app's *App ID*.
5. **Project settings > Service accounts > Generate new private key.** This downloads a small `.json` file. Keep it private; it is the server's key to your database. You paste it into Netlify in step 3.

## 2. GitHub repository secrets (so the cloud build makes the live app)

This repository > **Settings > Secrets and variables > Actions > New repository secret**:

| Secret | Value |
| --- | --- |
| `FIREBASE_API_KEY` | Web API key |
| `FIREBASE_PROJECT_ID` | Project ID |
| `FIREBASE_SENDER_ID` | Project number |
| `FIREBASE_ANDROID_APP_ID` | `1:...:android:...` |
| `FIREBASE_IOS_APP_ID` | `1:...:ios:...` |

If your Netlify address (step 3) is not `https://ustara-barber-api.netlify.app`, also add it under the **Variables** tab as `API_URL`, here and in the ustara-web repository.

## 3. The server on Netlify (free)

1. Sign up at <https://app.netlify.com/signup> with **GitHub** (free plan, no card).
2. **Add new project > Import an existing project > GitHub >** pick `ustara-app`.
3. Settings on that page: **Branch to deploy** `main`, **Base directory** `functions`. Leave the rest; `functions/netlify.toml` fills it in. Add the environment variables below with **Add environment variables** (or later under *Project configuration > Environment variables*).
4. **Deploy.** Then *Project configuration > Change project name* to `ustara-barber-api`, so the address is `https://ustara-barber-api.netlify.app`.
5. Open `https://ustara-barber-api.netlify.app` in a browser: it says "USTARA server is running".

Environment variables (Netlify > Project configuration > Environment variables):

| Variable | Value | Needed |
| --- | --- | --- |
| `FIREBASE_SERVICE_ACCOUNT` | the whole content of the `.json` key from step 1.5 | yes |
| `OWNER_PHONE` | your number, e.g. `+923001234567` (signs in as the owner) | yes |
| `SMS_GATEWAY_USER`, `SMS_GATEWAY_PASS` | from the SMS app, step 4 | for SMS codes |
| `GEMINI_API_KEY`, `GROQ_API_KEY` | step 5 | for voice and AI |
| `SMTP_USER`, `SMTP_PASS` | shop Gmail and its app password, section 13 | for email |
| `WEB_PORTAL_URL` | `https://<project-id>.web.app/app/` | for the report email button |
| `TEST_PHONES` | optional test logins with a fixed code, e.g. `+923001110000:111111` | optional |
| `SMS_KINDS` | which customer messages may go by SMS when push fails; default `queueAlert,bookingConfirmed,reminder`, or `none` | optional |

After changing variables: *Deploys > Trigger deploy > Deploy project*. Each deploy uses 15 of the 300 monthly credits, so the server only redeploys when files in `functions/` change.

On the owner's first sign-in the server sets everything up by itself: database security rules and indexes, services and prices, opening hours, limits, membership plans and groom packages. Change prices later in **Owner > Me > Services and prices**.

## 4. SMS codes from the shop's phone (free)

Sign-in codes are texted from an Android phone at the shop, not by an SMS company.

1. Use an Android phone that stays at the shop, charged and online (an old phone is fine). Put in a SIM with an SMS bundle (most Jazz, Zong, Telenor and Ufone packages include SMS).
2. Install **SMS Gateway for Android** from <https://github.com/capcom6/android-sms-gateway/releases/latest> (the `.apk` file). Allow it to send SMS.
3. In the app turn on **Cloud server** and tap **Online**. The Home screen shows a **Username** and **Password**.
4. Put them in Netlify as `SMS_GATEWAY_USER` and `SMS_GATEWAY_PASS`, then redeploy.
5. In the phone's battery settings, set the SMS Gateway app to **Unrestricted** so Android doesn't put it to sleep.

If the shop phone is off, anyone who saved an email in My profile (the owner) can tap **"No SMS? Send the code to my email"** on the sign-in screen.

## 5. AI keys (free tiers)

- **Gemini**: <https://aistudio.google.com/apikey> > *Create API key*.
- **Groq** (backup, and Whisper speech-to-text): <https://console.groq.com/keys>.

Put them in Netlify as `GEMINI_API_KEY` and `GROQ_API_KEY`. The model names are settings, because free-tier models change often. Defaults: `gemini-flash-latest`, `whisper-large-v3`, `llama-3.3-70b-versatile`. To change them, set `GEMINI_MODEL`, `GROQ_STT_MODEL` or `GROQ_LLM_MODEL` in Netlify. `AI_PROVIDERS=gemini,groq` sets the order to try.

Only the voice note and service and barber names are sent to the AI, never customer phone numbers.

## 6. First sign-in

1. Install the live APK and sign in with the number you gave as `OWNER_PHONE`; you land in Owner mode.
2. **Me > Add staff member**: add each barber (name, phone, role Barber) and your partner (role Partner).
3. They install the app and sign in with that phone number; they land in their own mode.

## 7. WhatsApp messages (optional, not free)

The app works without this: messages go by free push notification, and by free SMS from the shop phone when push can't reach someone. Meta charges for WhatsApp template messages, so automatic WhatsApp is off unless you set it up.

When ready: WhatsApp Business **Cloud API** (Meta Business account, a phone number not used in the WhatsApp app), templates `booking_confirmed` (name, time), `receipt_thanks` (name, amount, stamps left) and `daily_summary` (text), then set `WHATSAPP_TOKEN` and `WHATSAPP_PHONE_ID` in Netlify and redeploy.

## 8. WhatsApp booking assistant (Stage 2, optional)

Needs the Cloud API from step 7. Replies inside the customer's 24-hour window are free.

1. Set `WHATSAPP_VERIFY_TOKEN` in Netlify (any long random text) and redeploy.
2. In the Meta app, **WhatsApp > Configuration > Webhook**: callback URL `https://ustara-barber-api.netlify.app/hook/whatsappWebhook`, verify token as above, subscribe to **messages**.
3. Add `address` and `mapsLink` to the `settings/shop` document so the assistant can share them.
4. Create the template `rebooking_nudge` (name) for the smart rebooking reminder.

Chats the assistant hands over (complaints, groom packages, anything unsure) appear in **Partner > Stock > WhatsApp chats for you**. Tap *Handled* to give the chat back to the assistant.

## 9. Shop TV

Install the APK on an Android TV box, sign in as the partner, then **Me > Open shop TV screen**. A long press closes it.

## 10. Door camera people counter (Stage 3, optional)

1. Set `PEOPLE_COUNTER_KEY` in Netlify to a long random word and redeploy.
2. In the camera's (or NVR's) people-counting settings, set the HTTP notification to
   `https://ustara-barber-api.netlify.app/hook/peopleCount?key=<that word>&in=1`
   (add `&branch=<id>` for a second branch). Cameras that can't call a URL need a small relay; ask for one.
3. Owner > Home then shows "Came in (door camera)" next to the number of cuts and flags a gap of 5 or more.

## 11. iPhone

The cloud build compiles the iPhone app without signing. To install it on iPhones (TestFlight or the App Store) you need an Apple Developer account (about USD 99 a year). Decide if iPhone goes live at launch; see DECISIONS.md.

## 12. Voice on the phones
Voice uses the phone's own Google speech service. On each shop phone: open Google app settings > Voice > Languages and add **Urdu (Pakistan)**, and turn on offline speech if offered. For spoken answers, add Urdu under Settings > Text-to-speech (Google). Without these the mic still works through the AI (needs the AI keys in step 3), and typing always works.

## 13. Payment accounts
Owner > Me > Payment accounts: account title, JazzCash, Easypaisa, Raast ID, bank and IBAN, card machine. These show on Take Payment so the partner can tell customers where to send money.

## 14. Nightly report email (daily, weekly and monthly)

Every night at 11 pm Pakistan time the server emails the owner one report with three parts: today, the last 7 days and this month, each compared with the period before (sales, clients, average bill, services, barbers, new customers with names and phones, payments, expenses, no-shows, ratings, cash drawer).

1. In the app: Owner > Me > My profile. Type your email, tap Save. The "Nightly report email" switch turns it on or off.
2. Make a sending account. Free and simple: a Gmail address for the shop (for example ustara.reports@gmail.com). Turn on 2-step verification, then create an **App password** at https://myaccount.google.com/apppasswords.
3. In Netlify set `SMTP_USER=ustara.reports@gmail.com`, `SMTP_PASS=<the app password>` and, once the website is live, `WEB_PORTAL_URL=https://<project-id>.web.app/app/`. (Other providers: also set `SMTP_HOST` and `SMTP_PORT`.) Redeploy.
4. Test: My profile > "Send today's report now".

The password stays in Netlify's environment variables; it is never in the code or the repository. The same Gmail also sends sign-in codes by email when the shop phone is off.

## 15. Website and web portal

The website, the customer portal and the owner portal live in the second repository, https://github.com/azamali1144/ustara-web. Its README has the steps. In short: add a Web app in Firebase (Project settings > Your apps > Web), turn on Hosting (free on Spark), and add the repository secrets listed there. Every push to its main branch then builds this app for the web and puts everything on `https://<project-id>.web.app`.

Barbers and the partner cannot use the web portal (owner's decision); they see a "please use the phone app" page. The owner acting for them from Backoffice still works on the web.
