# DigiFarm Advisor – Project Structure

> **Stack:** Flutter (UI) · Dart (Backend via Dart Frog) · Firebase Auth · Supabase (Database + Storage)

---

## Flutter Client App

```text
digifarm_app/
├── pubspec.yaml
├── analysis_options.yaml
├── .env                            # Supabase URL/keys, Firebase config
│
├── android/
│   └── app/
│       └── google-services.json    # Firebase config (Android)
│
├── assets/
│   ├── images/                     # App icons, onboarding illustrations
│   ├── translations/
│   │   ├── en.json                 # English strings
│   │   └── sw.json                 # Swahili strings
│   └── fonts/
│
├── lib/
│   ├── main.dart                   # App entry, Firebase/Supabase init
│   ├── app.dart                    # MaterialApp, routing, theme
│   │
│   ├── config/
│   │   ├── app_config.dart         # Environment variables loader
│   │   ├── routes.dart             # Named route definitions
│   │   ├── theme.dart              # App theme (colors, typography)
│   │   └── constants.dart          # API paths, crop enums, defaults
│   │
│   ├── models/
│   │   ├── user_model.dart         # User profile (id, name, phone, location, kyc)
│   │   ├── listing_model.dart      # Produce/input listing
│   │   ├── message_model.dart      # Chat message
│   │   ├── order_model.dart        # Marketplace order + M-PESA ref
│   │   ├── price_feed_model.dart   # Crop price entry
│   │   └── weather_model.dart      # Weather forecast data
│   │
│   ├── services/
│   │   ├── auth_service.dart       # Firebase Auth (phone OTP, sign-in/out)
│   │   ├── supabase_service.dart   # Supabase client init + helpers
│   │   ├── listing_service.dart    # CRUD listings via Supabase
│   │   ├── chat_service.dart       # Real-time chat (Supabase Realtime)
│   │   ├── order_service.dart      # Create order, call backend for M-PESA
│   │   ├── price_service.dart      # Fetch crop prices (from backend/Supabase)
│   │   ├── weather_service.dart    # Fetch weather (OpenWeather API)
│   │   ├── sms_service.dart        # Africa's Talking SMS helpers
│   │   ├── notification_service.dart # FCM push notifications
│   │   └── offline_sync_service.dart # Queue offline actions, sync on reconnect
│   │
│   ├── providers/                  # State management (Riverpod or Provider)
│   │   ├── auth_provider.dart
│   │   ├── listings_provider.dart
│   │   ├── chat_provider.dart
│   │   ├── prices_provider.dart
│   │   └── weather_provider.dart
│   │
│   ├── screens/
│   │   ├── splash_screen.dart      # Connectivity check, load cached data
│   │   ├── onboarding/
│   │   │   ├── onboarding_screen.dart
│   │   │   └── language_select_screen.dart
│   │   ├── auth/
│   │   │   ├── login_screen.dart          # Phone + OTP via Firebase
│   │   │   └── profile_setup_screen.dart  # Name, village, crops grown
│   │   ├── home/
│   │   │   ├── home_screen.dart           # Dashboard tiles
│   │   │   ├── weather_card.dart
│   │   │   └── price_card.dart
│   │   ├── marketplace/
│   │   │   ├── listings_screen.dart       # Browse/filter listings
│   │   │   ├── listing_detail_screen.dart # View + Buy/Chat buttons
│   │   │   ├── new_listing_screen.dart    # Post produce/input form
│   │   │   └── my_listings_screen.dart    # Manage own listings
│   │   ├── chat/
│   │   │   ├── inbox_screen.dart          # Conversation list
│   │   │   └── chat_screen.dart           # Messages + M-PESA pay link
│   │   ├── orders/
│   │   │   └── orders_screen.dart         # Order history & status
│   │   └── settings/
│   │       ├── settings_screen.dart       # Language, notifications, data
│   │       └── profile_screen.dart        # Edit profile, KYC upload
│   │
│   ├── widgets/
│   │   ├── listing_tile.dart       # Reusable listing card
│   │   ├── crop_dropdown.dart      # Crop type selector
│   │   ├── price_badge.dart        # Price display chip
│   │   ├── offline_banner.dart     # "You are offline" indicator
│   │   ├── mpesa_button.dart       # Styled M-PESA pay button
│   │   └── loading_indicator.dart
│   │
│   └── utils/
│       ├── validators.dart         # Form validation (phone, price, qty)
│       ├── formatters.dart         # Currency (KSh), date, quantity
│       ├── connectivity.dart       # Online/offline detection
│       └── local_db.dart           # SQLite (sqflite) cache helpers
│
└── test/
    ├── services/
    │   ├── auth_service_test.dart
    │   └── listing_service_test.dart
    ├── providers/
    │   └── listings_provider_test.dart
    └── widgets/
        └── listing_tile_test.dart
```

---

## Dart Backend (Dart Frog)

```text
digifarm_backend/
├── pubspec.yaml
├── .env                            # Supabase service key, Daraja creds, AT key
├── dart_frog.yaml                  # Dart Frog config
│
├── lib/
│   ├── config/
│   │   ├── env.dart                # Load environment variables
│   │   └── supabase_admin.dart     # Supabase admin client (service role)
│   │
│   ├── models/                     # Shared/server-side models
│   │   ├── order.dart
│   │   ├── listing.dart
│   │   └── price_feed.dart
│   │
│   ├── services/
│   │   ├── mpesa_service.dart      # Daraja STK Push, C2B, callbacks
│   │   ├── sms_service.dart        # Africa's Talking SMS/USSD dispatch
│   │   ├── price_fetcher.dart      # Cron: scrape/fetch market prices → Supabase
│   │   ├── weather_fetcher.dart    # Cron: pull OpenWeather → Supabase
│   │   └── notification_service.dart # Send FCM via Firebase Admin
│   │
│   └── middleware/
│       └── auth_middleware.dart     # Verify Firebase ID tokens on requests
│
├── routes/
│   ├── _middleware.dart             # Global middleware (logging, CORS, auth)
│   │
│   ├── health.dart                 # GET /health
│   │
│   ├── payments/
│   │   ├── stk_push.dart           # POST /payments/stk_push  (initiate M-PESA)
│   │   └── callback.dart           # POST /payments/callback   (Daraja webhook)
│   │
│   ├── prices/
│   │   └── index.dart              # GET /prices?crops=maize,beans
│   │
│   ├── weather/
│   │   └── index.dart              # GET /weather?location=nakuru
│   │
│   ├── sms/
│   │   ├── send_alert.dart         # POST /sms/send_alert
│   │   └── ussd_callback.dart      # POST /sms/ussd_callback (AT webhook)
│   │
│   └── orders/
│       └── index.dart              # POST /orders (create order + trigger STK)
│
└── test/
    ├── routes/
    │   └── payments_test.dart
    └── services/
        └── mpesa_service_test.dart
```

---

## Supabase Database Schema

```text
supabase/
├── config.toml
│
├── migrations/
│   ├── 001_create_users.sql
│   ├── 002_create_listings.sql
│   ├── 003_create_messages.sql
│   ├── 004_create_orders.sql
│   ├── 005_create_price_feeds.sql
│   ├── 006_create_weather_data.sql
│   └── 007_rls_policies.sql        # Row Level Security policies
│
├── seed.sql                        # Sample crops, test users, demo listings
│
└── functions/                      # Supabase Edge Functions (optional)
    └── on_order_complete/
        └── index.ts                # Trigger: notify seller on payment confirm
```

### Tables Overview

<!-- markdownlint-disable MD060 -->
| Table           | Key Columns                                                        |
|-----------------|--------------------------------------------------------------------|
| `users`         | id (uuid), firebase_uid, name, phone, village, county, crops[], kyc_status, created_at |
| `listings`      | id, user_id (FK), category (produce/input), crop_type, qty, price, unit, photo_url, status, location (PostGIS), created_at |
| `messages`      | id, listing_id (FK), sender_id (FK), body, created_at             |
| `orders`        | id, listing_id (FK), buyer_id (FK), amount, status (pending/confirmed/failed), mpesa_receipt, created_at |
| `price_feeds`   | id, crop_type, price, source, county, recorded_at                  |
| `weather_data`  | id, county, temp_c, condition, forecast_json, recorded_at          |
<!-- markdownlint-enable MD060 -->

---

## Key Dependencies

### Flutter App (`pubspec.yaml`)

```yaml
dependencies:
  flutter: { sdk: flutter }
  firebase_core: ^3.0.0
  firebase_auth: ^5.0.0
  firebase_messaging: ^15.0.0
  supabase_flutter: ^2.0.0
  provider: ^6.1.0          # or riverpod
  dio: ^5.4.0
  sqflite: ^2.3.0
  image_picker: ^1.0.0
  intl: ^0.19.0
  connectivity_plus: ^6.0.0
  flutter_dotenv: ^5.1.0
```

### Dart Backend (`pubspec.yaml`)

```yaml
dependencies:
  dart_frog: ^1.1.0
  supabase: ^2.0.0
  dio: ^5.4.0               # For Daraja / OpenWeather HTTP calls
  dotenv: ^4.2.0
  firebase_admin: ^0.3.0    # Verify Firebase ID tokens
```

---

## Environment Variables

```env
# .env (both client & server reference their own copy)

# Supabase
SUPABASE_URL=https://xxxxx.supabase.co
SUPABASE_ANON_KEY=eyJ...
SUPABASE_SERVICE_KEY=eyJ...      # backend only

# Firebase
FIREBASE_PROJECT_ID=digifarm-ke

# M-PESA Daraja
DARAJA_CONSUMER_KEY=...
DARAJA_CONSUMER_SECRET=...
DARAJA_PASSKEY=...
DARAJA_SHORTCODE=123456
DARAJA_CALLBACK_URL=https://api.digifarm.co.ke/payments/callback

# Africa's Talking
AT_API_KEY=...
AT_USERNAME=digifarm
AT_SHORTCODE=12345

# OpenWeather
OPENWEATHER_API_KEY=...
```
