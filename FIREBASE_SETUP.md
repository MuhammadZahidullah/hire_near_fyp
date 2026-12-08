# Firebase setup for HireNear

The app already uses your Firebase project (`android/app/google-services.json`).
You only need to do these steps once.

## 1. Authentication
Firebase Console -> **Authentication** -> Sign-in method -> make sure
**Email/Password** is enabled (it already is if sign-up works).

## 2. Firestore security rules
Firebase Console -> **Firestore Database** -> **Rules** -> paste the whole
`firestore.rules` file from this project -> **Publish**.

Without these rules the new chat, notification, review and wallet screens will
show "permission denied" in the debug console.

## 3. Indexes
None needed. Every query uses a single `where` and sorting happens in the app.

## 4. Old test data
Bookings made with the old version of the app use `userId` instead of
`customerId`, so they do not show up. Delete them from the `bookings`
collection in the console (optional).

## 5. Try the full flow (two phones or emulator + phone)
1. Sign up as a **Worker** (pick a profession and city). On the dashboard tap
   **Manage Services** and set your price, services and "About".
2. On another device sign up as a **Customer**. The worker appears under
   *Nearby Professionals* (choose the same city at the top left).
3. Open the worker -> **Book Now** -> send the request.
4. On the worker phone: accept it, then Start Journey -> Start Service ->
   Mark Completed. Watch the customer's booking update live.
5. On the customer phone: **Rate Worker**. The worker's rating updates.
6. Chat from the booking or the worker profile.

## Collections the app creates

| Collection | One document is | Key fields |
|---|---|---|
| `users/{uid}` | a customer or worker | name, phone, city, area, isWorker, activeRole, skill, experience, price, priceType, services, description, rating, reviewCount, jobsCompleted, isOnline, isVerified, favoriteWorkerIds |
| `bookings/{id}` | a booking | code, customerId, workerId, names/phones, service, date, timeSlot, location, price, status, createdAt, acceptedAt..., reviewed |
| `chats/{uidA_uidB}` | a conversation | participants, names, avatars, phones, lastMessage, lastMessageAt, unread.{uid}, lastRead.{uid} |
| `chats/{id}/messages/{id}` | a message | senderId, text, type, createdAt |
| `notifications/{id}` | a notification | userId, title, body, type, bookingId, read, createdAt |
| `reviews/{id}` | a review | workerId, customerId, customerName, bookingId, rating, comment, helpful, createdAt |
| `transactions/{id}` | wallet entry | workerId, type (earning/withdrawal), amount, title, subtitle, status, createdAt |

## Marking a worker as Verified
There is no admin app yet. In the console open `users/{uid}` and set
`isVerified` to `true`. The green Verified badge appears everywhere.

## Paying out withdrawals
Withdrawal requests are `transactions` with `type: withdrawal` and
`status: processing`. After paying the worker, change `status` to `completed`
in the console.
