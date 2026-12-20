# Defaults used in Stage 1

The plan's 7 open decisions were not answered yet, so the app uses these defaults. Each one is a setting or a small change.

| Open decision | Default in the app | Where to change |
| --- | --- | --- |
| Opening date | Not needed by the app | – |
| Does Rs 5 to 6 lakh cover equipment and marketing | Not needed by the app | – |
| Launch offer | No offer is built in; the partner can give discounts up to the limit | Stage 2 adds offers and coupons |
| Do all barbers and the partner have Android phones | Built for Android first; voice entry also has a type-instead box | – |
| Android only at launch, or iPhone too | Both are built; only Android is installable until an Apple Developer account exists | docs/SETUP.md step 7 |
| Barber pay model | Earnings screen shows cuts, sales and tips only, no commission maths yet | Stage 2 payroll |
| Partner limits | Discount Rs 300, advance Rs 5,000, purchase Rs 3,000; cash gap alert above Rs 500 | `settings/shop` in Firestore |

Other choices made while building:

- **Opening hours** 10 am to 10 pm, 15-minute slots, 3 chairs.
- **Prices** (from the seed file, please confirm): haircut Rs 800, fade Rs 1,000, beard Rs 400, straight-razor shave Rs 500, kids cut Rs 600, hot towel Rs 200.
- **Discount above the partner's limit** is saved so the customer isn't kept waiting, and goes to the owner's approvals and alerts at once. Rejecting it is recorded against the bill.
- **Barber "Done"** marks the service finished and the bill is taken at the counter. A barber can also complete and record payment in one voice note.
- **Free cut** covers the most expensive haircut on the bill (haircut, fade or kids cut); extras are paid.
- **Friday prayer quiet time** 12:30 to 2:30 pm, plus no messages 10 pm to 10 am.
- **Free plan only** (20 Dec 2026, owner will not pay for Firebase): database in asia-south1 (Mumbai) on Firebase Spark; server on Netlify Functions free; sign-in codes by SMS from the shop phone (SMS Gateway for Android) or the owner's email; photos stored in the database.

## Stage 2 defaults

- **Levels**: Regular after 3 visits, Gold after 10, Brass after 25. Perks: priority slots (Regular), free hot towel (Gold), birthday shave (Brass). The perks are shown to customers; staff apply them.
- **Referral reward** Rs 200 for both people (`referralReward` in `settings/shop`), only for a customer on their first visit, used automatically on the next bill.
- **Commission** starts at 0% until you set each barber's salary and commission in Owner > Me > Payroll (the demo uses 25 to 30%). Tips go fully to the barber. Approved advances are taken off that month's pay.
- **Smart rebooking** uses the median gap between the customer's last 6 months of visits.
- **WhatsApp assistant** books only after the customer confirms a time, and never offers discounts.
- **Shop TV** shows first names only.

## Stage 3 defaults

- **Memberships**: USTARA Monthly Rs 2,500 (2 cuts) and Monthly Plus Rs 4,500 (4 cuts), both with unlimited beard trims, valid one month from activation. The customer asks in the app; the partner activates it after taking payment. Unused cuts do not carry over.
- **No-show deposit**: Rs 300 after 2 missed bookings (`depositAmount`, `noShowsForDeposit` in `settings/shop`). The deposit is recorded as money in when paid and taken off the final bill.
- **Group packages**: Groom Rs 6,000 per person, Groom squad Rs 2,000 per person; 10% off suggested for 4 or more people. The partner can change the quote before sending.
- **Footfall**: 15% of door counts are treated as companions (friends, kids) before comparing with cuts; a gap of 5 or more is flagged.
- **Ask the shop** answers only from the shop's numbers for the last 30 days and says so when it does not know.
- **Branches**: barbers, bookings and bills carry a branch; everything uses the main branch until a second one is added.

## Round 2 defaults
- Attendance comes from app use: the first "seen" of the day is arrival, the last is leaving; 90 minutes with no sign of the phone counts as left. Late means more than 15 minutes after opening. Shop Wi-Fi detection can be added later for even better accuracy.
- Voice: phone speech recognition first (ur-PK when the phone has it, else en-US), AI only for phrases the phone cannot place. Nothing is saved without a tick or a spoken "yes". The server checks the role again for every intent.
- Customers can use voice for questions, joining the line and cancelling their own booking only.
- Urdu times use صبح / دوپہر / شام / رات instead of AM/PM.
