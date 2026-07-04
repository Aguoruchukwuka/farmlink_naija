# FarmLink Naija 🌾

**Linking Farmers. Connecting Markets.**

A Flutter mobile application connecting smallholder farmers and buyers across Nigeria, with offline-first architecture and bilingual (English/Hausa) support.

---

## Features

- **Dual-language UI** — English and Hausa throughout
- **Farmer Dashboard** — real-time stats, market prices, sync status
- **Create Listings** — post produce with crop, quantity, price, location
- **Browse Market** — buyers search and filter active listings
- **Listing Detail Page** — full info, price breakdown, contact-farmer CTA
- **Buyer ↔ Seller Messaging** — thread list + chat screen with unread badge
- **Market Prices** — live per-crop price feed with offline cache & seed defaults
- **OTP Verification** — phone-based auth with 4-digit OTP (reserved for backend)
- **Offline-first** — SQLite local cache + sync queue; works without internet
- **Background Sync** — queues failed operations and retries automatically
- **Role-aware Navigation** — different bottom-nav for farmers vs buyers
- **Session Persistence** — login survives app restart; multiple accounts supported

---

## Architecture

```
lib/
├── core/
│   ├── constant/       # AppColors, AppStrings, AppConstants
│   ├── database/       # SQLite via sqflite (DatabaseHelper)
│   ├── models/         # Crop, UserRole, UserModel, ListingModel, BuyerInterest, MessageModel, SyncQueueItem
│   ├── network/        # ApiClient (Dio)
│   ├── providers/      # AppProvider, AuthProvider, ListingProvider, MarketProvider, MessagesProvider
│   ├── sync/           # SyncService (background queue processor)
│   └── theme/          # AppTheme (Material 3)
├── features/
│   ├── auth/screens/   # Splash, Register, Login, OTP, ProfileSetup, Dashboard, MyListings, CreateListing, Profile
│   ├── buyer/screens/  # Browse, MarketPrices, Notifications, ListingDetail
│   └── messages/screens/ # Messages (thread list), Chat
├── route/              # AppRouter, AuthGuard (role-aware)
└── shared/
    ├── utils/          # NavUtils (role-aware bottom-nav builder)
    └── widgets/        # AppButton, AppTextField, BottomNavBar, CropSelectorGrid, ListingCard, …
```

---

## Database Schema (v7)

| Table | Purpose |
|---|---|
| `users` | Account records + `is_logged_in` session marker |
| `listings` | Farmer produce listings |
| `buyer_interests` | Buyer interest requests on listings |
| `messages` | Buyer ↔ seller chat messages, grouped by `thread_id` |
| `market_prices` | Cached crop prices |
| `sync_queue` | Outbox for offline sync retries |

`thread_id` format: `<sortedUserA>_<sortedUserB>_<listingId>` — deterministic, so two users always see the same thread for a given listing.

---

## Getting Started

### Prerequisites
- Flutter 3.x (`flutter --version`)
- Dart SDK ^3.5.0

### Run

```bash
flutter pub get
flutter run
```

### Build (Android)
```bash
flutter build apk --release
```

---

## Dependencies

| Package | Purpose |
|---|---|
| `provider` | State management |
| `sqflite` | Local SQLite database |
| `path` | Database path helper |
| `dio` | HTTP client |
| `uuid` | Generate listing & message IDs |
| `shared_preferences` | Lightweight key-value storage |

---

## Environment Config

Update `lib/core/constant/app_constant.dart`:

```dart
static const String baseUrl = "https://api.farmlinknaija.com";
```

Replace with your staging/production backend URL before building. When the API is unreachable, the app falls back to local SQLite cache and seeded default market prices.

---

## Supported Crops

Tomatoes (Tumatir) • Onions (Albasa) • Groundnuts (Gyada) • Maize (Masara) •
Sorghum (Dawa) • Cowpeas (Wake) • Pepper (Barkono) • Yam (Doya) • Cassava (Rogo)

---

## Recent Fixes (v1.1)

This release resolves the following issues that were blocking the core user flows:

1. **Login & Signup** — `AuthProvider.login/register` now marks the active session via `is_logged_in = 1` in the DB, so `getCurrentUser()` reliably returns the logged-in user (not just the first row). Multiple accounts can coexist on the same device.
2. **Database persistence** — `logout()` no longer wipes the entire `users` table; it only clears the session flag, so the account remains available for re-login. `_onUpgrade` performs additive migration (adds columns / creates missing tables) instead of dropping data.
3. **Create listing** — `ListingProvider.addListing` inserts locally, queues for sync, and avoids duplicate entries in `allListings`. `CreateListingScreen` reports provider error messages on failure and pops with a success flag on completion.
4. **View listing** — New `ListingDetailScreen` (`/listing-detail`) shows full crop / price / quantity / farmer info, increments views when the visitor is not the owner, and exposes a "Contact Farmer" CTA.
5. **Buyer ↔ seller messaging** — New `messages` table + `MessagesProvider` + `MessagesScreen` (thread list with unread badge) + `ChatScreen` (per-thread conversation). Tapping "Contact Farmer" on a listing opens a chat thread tied to that listing.
6. **Role-aware routing** — `BottomNavBar` now renders different items for farmers vs buyers, with correct active indices. `NavUtils` centralises the navigation logic. `AuthGuard` optionally enforces role-based access via `allowedRoles`.
7. **Misc** — Fixed `SyncService` field-name bug (`retryCount` → `retry_count`), `MarketProvider` now tolerates either numeric or `{price: …}` API responses and seeds Nigerian defaults when offline, `ListingProvider.refreshListingsTable` preserves locally-created unsynced listings during cloud refresh, replaced `Colors.black.withValues(...)` with `withOpacity(...)` for older-Flutter compatibility, normalised CRLF → LF across all Dart sources.
"# farmlink_naija" 
"# farmlink_naija" 
