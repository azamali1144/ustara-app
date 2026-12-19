# USTARA Barber Co. web portal: features and modules

*Plan only, nothing built yet. Prepared 19 Dec 2026.*

## 1. What it is and who it's for

The web portal has three parts. All three use the same Firebase backend, data and rules as the mobile app, so a booking made on the web appears in the app straight away, and the reverse.

| Part | Who | Address (example) | Sign-in |
| --- | --- | --- | --- |
| **Public website** | Anyone searching on Google, Instagram or WhatsApp | `ustara.pk` | None |
| **Customer portal** | Clients | `ustara.pk/my` | Phone number + SMS code (same account as the app) |
| **Owner portal** | You (Muhammad Azam), and later a manager if you allow it | `ustara.pk/owner` | Phone + SMS code, owner role only, plus a second check on new devices |

**Why the web as well as the app:**
- Customers can book from a Google search or an Instagram link without installing anything. This is the fastest route to new clients.
- You get a big-screen control room for reports, payroll, settings and the Backoffice, which is easier from a laptop when you're away from the shop.

Barbers and the partner stay on the phone app. Their work happens at the chair and the counter, by voice.

---

## 2. Public website (marketing, free advertising, SEO)

Goal: be found on Google, look premium, and turn visitors into bookings in two taps.

| Module | What it has |
| --- | --- |
| Home | Hero photo or video of the shop (the 3D walkthrough until real photos exist), tagline "Sharp. Every time.", **Book now** and **WhatsApp us** buttons, live "people waiting now" counter |
| Services and prices | Every service in English and Urdu with price and time, pulled live from the app's service list, so prices are never out of date |
| Barbers | Photo, name, specialities, rating, "Book with Ali" button |
| Gallery | Before and after photos, fades and beards (owner uploads from the portal) |
| Reviews | Best customer ratings from the app, plus a link to the Google review page |
| Offers | Launch offer, memberships, groom packages, referral reward |
| Location and hours | Google Map, B1 corner shop directions ("down the stairs, turn left"), opening hours, parking note |
| Contact | WhatsApp, phone, Instagram, TikTok |
| Get the app | Android download link (later Play Store and App Store), with a QR code |
| Language | English / اردو switch, with proper Urdu (Nastaliq, right to left) |
| SEO basics | Page titles and descriptions, "barber near me" schema (LocalBusiness), a fast page on cheap phones, sitemap, Open Graph images for WhatsApp and Instagram shares |
| Tracking | Free analytics: visits, where people came from, how many tapped Book or WhatsApp |

---

## 3. Customer portal

Same account and data as the app. Everything that is easy to do on a phone browser.

| Module | Features |
| --- | --- |
| Sign in | Phone number (no +92 to type) and SMS code. New customers sign up here too, and are counted in Insights as joined from the web |
| Book | Pick services, barber or "any barber", day and free time slot. Book for a family member. Deposit step for repeat no-shows (JazzCash, Easypaisa or Raast details shown) |
| Book again | One tap to repeat the last visit |
| Live queue | Join the walk-in line from home, see your number and wait time, get a WhatsApp message when it's nearly your turn |
| My bookings | Upcoming and past bookings. Move or cancel within the shop's rules. Add to Google Calendar |
| Rewards | Stamp card, free cuts, level, referral code with share buttons, credit balance |
| Membership | See plans, ask to join, pay details, cuts left this month |
| Packages | Groom and event package request, quote, accept |
| Receipts | Every bill with services, discount, payment method. Download as PDF |
| Rate a visit | Stars and comment after each visit, plus a link to post on Google |
| Profile | Name, photo, language, message preferences (promotions on or off) |
| Ask the shop | Chat box (and mic on supported browsers) for "how long is the line?", "is Ali free at 6?" and similar questions. It uses the same voice agent rules as the app |

---

## 4. Owner portal (your control room)

Everything in Owner mode, laid out for a big screen, plus things that are easier with a keyboard. Only the owner role can open it.

### 4.1 Live

| Module | Features |
| --- | --- |
| Live dashboard | Today's sales, clients, cash in drawer, chairs busy, queue with wait times, approvals waiting. Updates live with no refresh |
| Live floor | The 3 chairs: who is in each, which service, minutes in chair, who's next. Move a client between barbers |
| Cameras | Links or embeds for the shop cameras, next to the door-camera count against bills |
| Alerts | Low ratings, cash differences, discounts over limit, deleted bills, late opening, low stock |

### 4.2 Reports and Insights (bigger versions of the app's Insights)

| Module | Features |
| --- | --- |
| Sales | By day, week, month, any date range. Compare with the last period. By payment method |
| Services | Count and money for every service (haircut, fade, beard, shave, facial and so on), trend over time |
| Customers | New customers with name, phone, time and source. Returning vs new. Top customers. Regulars missing 30+ days, with a one-click WhatsApp "we miss you" message |
| Barbers | Clients, sales, average bill, tips, rating, repeat customers, busiest hours, time with clients vs waiting |
| Busy times | Heatmap of day × hour, to plan staff and offers |
| Bookings | App vs web vs walk-in, no-shows, cancellations, average wait |
| Money out | Expenses by type, discounts, free cuts, membership cover, deleted bills, profit after expenses |
| Export | Every table to Excel/CSV and PDF, plus a monthly report you can email or print |

### 4.3 Team

| Module | Features |
| --- | --- |
| Attendance | Calendar for each person: arrived, left, late, breaks, hours. Monthly totals for payroll |
| Activity log | Full searchable log: who took which client, started, finished, services, payment, breaks, stock, cash drawer. Actions marked "by owner" when you acted for someone. Filter by person, day and type |
| Staff | Add or remove barbers and partners, chair numbers, photos, branches |
| Payroll | Pay rules (salary + commission), advances, payslips, mark paid, print payslips |
| Leave and advances | Approve or reject with a reason |

### 4.4 Shop setup

| Module | Features |
| --- | --- |
| Services and prices | Add, edit, hide services, English and Urdu names, price, minutes, deposit |
| Opening hours and holidays | Weekly hours, Eid and holiday closures, which block bookings automatically |
| Limits | Partner discount limit, stamps for a free cut, no-show deposit rule |
| Payment accounts | JazzCash, Easypaisa, Raast ID, bank and IBAN, card machine |
| Memberships and packages | Plans, prices, what's included |
| Stock | Items, reorder levels, purchases |
| Branches | Add a branch and switch every report by branch |

### 4.5 Marketing

| Module | Features |
| --- | --- |
| Offers | Create a launch offer or discount code with start and end dates. It shows on the website and in the app |
| Messages | Send a WhatsApp or push campaign to a chosen group (for example: not seen in 45 days), capped at 2 promotions a month to avoid uninstalls |
| Reviews | All reviews, reply helper (AI draft in English or Urdu), push good ones to the website |
| Website content | Edit the home text, gallery photos, barber profiles and offers without code |
| Referrals | Who referred whom, rewards paid |

### 4.6 Backoffice (the same as in the app, with more room)

| Module | Features |
| --- | --- |
| Act as someone | Open any customer, barber or partner view in a side panel and act for them (logged "by owner") |
| Features on or off | Per mode, plus web-only switches (online booking, web queue join, deposits) |
| Voice phrases | "You can say" phrases per mode in English and Urdu |
| Brand and theme | Logo, name, tagline, colours, applied to the app and the website together |
| Texts | Every heading and description in English and Urdu, side by side in a table, with search |
| Audit trail | Who changed which setting, and when |

---

## 5. Shared rules (same as the app)

- **One backend:** the same Firebase project, Cloud Functions and security rules. The web never writes money, stamps or roles directly. It calls the same server functions, which check the role.
- **Urdu:** a full Urdu version (Nastaliq, right to left), not only translated buttons. Owner text edits apply to the web as well.
- **Privacy:** customers see only their own data. Phone numbers are visible only to the owner and partner. The owner portal needs an extra check on a new device.
- **Fast on cheap phones and slow internet:** small pages, images compressed, works on 3G.
- **Few messages:** the same caps and quiet hours as the app.

---

## 6. Suggested build approach

| Part | Technology | Why |
| --- | --- | --- |
| Public website | A static site (for example Astro or Next.js static export) on Firebase Hosting | Google can read it (Flutter web is weak for SEO), it loads fast and hosting is free |
| Customer portal | Flutter web from the same code as the app | Reuses the existing screens, booking logic, Urdu and voice. Low cost |
| Owner portal | Flutter web from the same code, with a wide desktop layout (side menu, tables, charts) | Reuses Insights, Team, Backoffice and the backend. Only the layout is new |
| Domain | `ustara.pk` (about Rs 3,000–5,000 a year) or a free `ustara.web.app` to start | |
| Running cost | Firebase free tier covers a single shop. A few hundred rupees a month at most as usage grows | |

## 7. Suggested order

1. **Phase W1 (fastest client wins):** public website with services, prices, barbers, location, reviews, Book and WhatsApp buttons, plus customer sign-in, booking, queue join and My bookings.
2. **Phase W2 (your control room):** owner portal with the live dashboard, Insights reports with Excel/PDF export, attendance and activity log, and payroll.
3. **Phase W3 (growth):** offers and campaigns, website content editor, gallery, Backoffice on web, audit trail, branch reports.

## 8. Questions for you

1. Domain: **decided 19 Dec: start with the free Firebase address** (`ustara.web.app`); buy `ustara.pk` later.
2. Web booking deposits: **suggested: only for repeat no-shows (same as the app), plus groom/event packages.** Owner can switch on "deposit for everyone" in Backoffice later if web no-shows become a problem. (Owner unsure; awaiting confirmation.)
3. Should the partner also get owner-portal access with limited rights, or owner only?
4. Do you have real shop photos and barber photos yet, or should the site use the 3D walkthrough and brand art for now?
5. Which reports do you want emailed to you automatically (daily, weekly, monthly)?
