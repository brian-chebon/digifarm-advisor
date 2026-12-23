# DigiFarm Advisor

A mobile-first platform for Kenyan smallholder farmers, combining agri-info services (weather, market prices, advisory) with a peer-to-peer marketplace for produce and farm inputs, paid via M-PESA.

## Overview

DigiFarm Advisor targets the ~5M smallholder farmers in Kenya who are underserved by current digital agritech offerings. It unifies real-time market prices, localized weather, SMS/USSD alerts, and direct buyer–seller transactions in a single Flutter app, with offline-first behavior for low-connectivity rural areas.

See [`DigiFarm Advisor (Kenya) – Executive Summary.md`](./DigiFarm%20Advisor%20%28Kenya%29%20%E2%80%93%20Executive%20Summary.md) for full market research, product spec, architecture, and roadmap.

## Stack

- **Client:** Flutter (Android-first, Dart)
- **Backend:** Dart Frog
- **Auth:** Firebase Auth (phone + OTP)
- **Database & Storage:** Supabase (Postgres + Realtime + Storage, with RLS)
- **Payments:** M-PESA Daraja (STK Push)
- **SMS / USSD:** Africa's Talking
- **Notifications:** Firebase Cloud Messaging
- **Weather:** OpenWeather API

## Repository Layout

```
.
├── digifarm_app/         # Flutter client (lib/, assets/, test/)
├── digifarm_backend/     # Dart Frog API (routes/, lib/, test/)
├── supabase/             # Schema migrations, seed data, edge functions
├── digifarm_project_structure.md         # Detailed file-by-file breakdown
└── DigiFarm Advisor (Kenya) – Executive Summary.md
```

For the full directory tree and per-file responsibilities, see [`digifarm_project_structure.md`](./digifarm_project_structure.md).

## Core Features (MVP)

- **Home dashboard** – daily weather + top crop prices, bilingual (English / Swahili)
- **Marketplace** – post and browse produce/input listings with photos and location
- **Chat** – in-app buyer–seller messaging via Supabase Realtime
- **M-PESA checkout** – STK Push initiated from listing detail
- **SMS / USSD fallback** – price queries and alerts for basic-phone users
- **Offline mode** – SQLite cache, queued actions, sync on reconnect
- **KYC** – optional ID upload for trust badges

## Getting Started

### Prerequisites
- Flutter SDK (stable channel)
- Dart SDK ≥ 3.0
- Supabase CLI
- A Firebase project with phone auth enabled
- Daraja sandbox credentials (M-PESA)

### Environment

Copy `.env.example` to `.env` in both `digifarm_app/` and `digifarm_backend/`, then fill in your own keys. See the env section in [`digifarm_project_structure.md`](./digifarm_project_structure.md) for the full list of required variables (Supabase, Firebase, Daraja, Africa's Talking, OpenWeather).

### Run the app

```bash
cd digifarm_app
flutter pub get
flutter run
```

### Run the backend

```bash
cd digifarm_backend
dart pub get
dart_frog dev
```

### Apply database schema

```bash
cd supabase
supabase db push
```

## Status

Early development (v0.0.1). MVP scope and phased roadmap are defined in the executive summary.

## License

TBD.
