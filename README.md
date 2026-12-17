# Mehfil

**Plan every event, beautifully.**

Mehfil is a full-stack event planning and guest management application with dedicated **Host** and **Guest** experiences. It pairs a cross-platform **Flutter** client (`app/`) with a **TypeScript / Node.js / Express** REST API (`backend/`) backed by **MongoDB Atlas**, **Cloudinary**, and **Gmail SMTP**, ready for serverless deployment on **Vercel**.

---

## Repository Structure

```text
mehfil/
├── app/                      # Flutter application (Android, iOS, Web)
│   └── lib/
│       ├── constants/        # Routes, roles, colors, and APIENDPOINTS
│       ├── controllers/      # GetX state & API controllers
│       ├── models/           # Invitation design & location models
│       ├── services/         # ApiClient, CloudinaryUploadService, GeocodingService, InviteShareService
│       ├── theme/            # Light & dark Material themes
│       └── views/            # Auth, Host, Guest, and Settings UI screens
└── backend/                  # Express + TypeScript serverless REST API
    ├── api/                  # Vercel serverless entry point (api/index.ts)
    ├── src/
    │   ├── config/           # Env, cached Mongoose connection, Cloudinary setup
    │   ├── controllers/      # Route handlers
    │   ├── middlewares/      # JWT auth, role authorization, Zod validation, rate limits, error handler
    │   ├── models/           # User, Otp, Event, EventGuest, SeatingTable
    │   ├── routes/           # Express routers (/api/auth, /api/users, /api/events, /api/guest, /api/uploads)
    │   ├── services/         # Business logic & Nodemailer email service
    │   ├── utils/            # AppError, OTP, JWT/hashing, serializers
    │   └── validations/      # Zod request schemas
    ├── tests/                # Jest + Supertest + mongodb-memory-server integration tests
    └── vercel.json           # Vercel routing config
```

---

## Key Features

### Host Panel
- **Email OTP Auth & Multi-Device Sessions:** Host sign-up with 6-digit email verification, OTP resend with cooldown, immediate login on verification, forgot/reset password via OTP, and multi-device JWT access/refresh token rotation.
- **Event Creation & Venue Map Picker:** Create events (Wedding, Birthday, Corporate Event, Engagement, Anniversary, or Custom) with an interactive **OpenStreetMap** picker (`flutter_map`), throttled **Nominatim** place search & reverse-geocoding, and device GPS centering (`geolocator`).
- **Event Management:** Live countdown timer, editable event details, full **Timeline Activities CRUD**, and **Cloudinary** event gallery photo uploads/deletions.
- **Invitation Card Studio:** Customizable templates, fonts, colors, copy, and sharing via WhatsApp, system share sheet (rendered card PNG + details), or clipboard.
- **Guest Book & Credentials:** Invite guests with an explicit email or auto-generated `@mehfil.guest` login, one-time temporary password (with host-triggered credential reset for re-sharing), and RSVP status filtering (`Accepted`, `Pending`, `Cancelled`).
- **Per-Event Seating Management:** Auto-seeded tables on event creation, single & batch table setup (`Round` / `Rectangle`), party-size capacity validation, and guest assignment/unassignment.

### Guest Panel
- **Host-Provisioned Access:** Guest accounts are created exclusively through host invitations (no self-signup).
- **My Invitations:** Displays only events the guest is explicitly invited to, with pull-to-refresh support.
- **Event Details & RSVP:** View countdown, event timeline, venue map, read-only photo gallery, and assigned seating table; RSVP (`Going` / `Can't make it`) with automatic seating unassignment if declined.
- **Gift Registry:** Browse categorized gift ideas (`Men`, `Women`, `Kids` × `Accessories`, `Watches`, `Rings`, `Shoes`) with external product links.

### Shared Profile & Settings
- Edit profile details (`name`, `email`, `phone`, `dateOfBirth`, `gender`), upload/remove Cloudinary profile avatars, change password, configure notification preferences, toggle light/dark mode, and persist sessions across restarts via `SharedPreferences`.

---

## Tech Stack

| Layer | Technologies |
| --- | --- |
| **Frontend** | Flutter (Dart `^3.13.7`), GetX, `http`, `shared_preferences`, `image_picker`, `flutter_map`, `flutter_map_animations`, `latlong2`, `geolocator`, `share_plus`, `url_launcher`, `google_fonts`, `phosphoricons_flutter` |
| **Backend** | Node.js, TypeScript, Express, Mongoose, Zod, JWT (`jsonwebtoken`), `bcryptjs`, `helmet`, `express-rate-limit`, Nodemailer |
| **Database & Storage** | MongoDB Atlas, Cloudinary (signed direct image uploads + server-side cleanup) |
| **Maps & Geocoding** | OpenStreetMap tiles + Nominatim geocoding API |
| **Deployment** | Vercel Serverless (`@vercel/node`) |

---

## Getting Started

### 1. Backend Setup (`backend/`)

1. **Install dependencies:**
   ```bash
   cd backend
   npm install
   ```

2. **Configure environment variables:**
   Copy `backend/.env.example` to `backend/.env` and fill in your credentials:
   ```env
   PORT=5000
   NODE_ENV=development
   CORS_ORIGINS=*

   # MongoDB Atlas
   MONGO_URI=mongodb+srv://<username>:<password>@<cluster>.mongodb.net/mehfil?retryWrites=true&w=majority

   # JWT
   ACCESS_TOKEN_SECRET=your_access_token_secret_here
   REFRESH_TOKEN_SECRET=your_refresh_token_secret_here
   ACCESS_TOKEN_EXPIRY=15m
   REFRESH_TOKEN_EXPIRY=7d

   # Email (Gmail App Password)
   SMTP_HOST=smtp.gmail.com
   SMTP_PORT=587
   SMTP_USER=your_email@gmail.com
   SMTP_PASS=your_app_password_here

   # Cloudinary
   CLOUDINARY_CLOUD_NAME=your_cloud_name
   CLOUDINARY_API_KEY=your_api_key
   CLOUDINARY_API_SECRET=your_api_secret
   ```

3. **Run locally or verify build/tests:**
   ```bash
   npm run dev        # Start local dev server (ts-node-dev)
   npm run typecheck  # TypeScript check
   npm run build      # Compile to dist/
   npm test           # Run Jest + Supertest integration suite
   ```

4. **Vercel Deployment:**
   - Set Vercel **Root Directory** to `backend`.
   - Add all environment variables from `.env.example` in Vercel Project Settings.
   - Ensure MongoDB Atlas Network Access allows connections from Vercel (`0.0.0.0/0`).
   - Verify deployment with `GET /api/health`.

---

### 2. Flutter App Setup (`app/`)

1. **Configure API Base URL:**
   All backend endpoints are centralized in [`app/lib/constants/apis.dart`](app/lib/constants/apis.dart) inside `APIENDPOINTS._baseUrl` (currently pointed at `https://mehfil-eta.vercel.app/api`). Update `_baseUrl` if running against a local server.

2. **Install packages and run:**
   ```bash
   cd app
   flutter pub get
   flutter run
   ```

3. **Build Android Release APK:**
   ```bash
   flutter build apk --release
   ```

---

## API Overview

Base prefix: `/api`

| Module | Endpoints |
| --- | --- |
| **Health** | `GET /health` |
| **Auth** | `POST /auth/signup`, `POST /auth/resend-otp`, `POST /auth/verify-otp`, `POST /auth/login`, `POST /auth/refresh`, `POST /auth/logout`, `POST /auth/forgot-password`, `POST /auth/reset-password` |
| **Users** | `GET /users/me`, `PATCH /users/me`, `PATCH /users/me/avatar`, `DELETE /users/me/avatar`, `PATCH /users/me/password`, `PATCH /users/me/notifications` |
| **Events (Host)** | `GET /events`, `POST /events`, `GET /events/:eventId`, `PATCH /events/:eventId`, `DELETE /events/:eventId` |
| **Activities (Host)** | `POST /events/:eventId/activities`, `PUT /events/:eventId/activities`, `PATCH /events/:eventId/activities/:activityId`, `DELETE /events/:eventId/activities/:activityId` |
| **Invitations & Photos (Host)** | `PUT /events/:eventId/invitation`, `POST /events/:eventId/photos`, `DELETE /events/:eventId/photos/:photoId` |
| **Guest Book (Host)** | `GET /events/:eventId/guests`, `POST /events/:eventId/guests`, `PATCH /events/:eventId/guests/:guestId`, `POST /events/:eventId/guests/:guestId/reset-credentials`, `DELETE /events/:eventId/guests/:guestId` |
| **Seating (Host)** | `GET /events/:eventId/tables`, `POST /events/:eventId/tables`, `POST /events/:eventId/tables/batch`, `PATCH /events/:eventId/tables/:tableId`, `DELETE /events/:eventId/tables/:tableId`, `POST /events/:eventId/tables/:tableId/assign`, `DELETE /events/:eventId/tables/:tableId/assign/:guestId` |
| **Guest Portal** | `GET /guest/invitations`, `GET /guest/invitations/:eventId`, `PATCH /guest/invitations/:eventId/rsvp` |
| **Uploads** | `POST /uploads/signature` |

---

## Cloudinary Signed Upload Flow

To stay within Vercel's serverless payload limits, images (avatars, event gallery photos, and optional invitation snapshots) are uploaded directly from Flutter to Cloudinary:
1. Flutter requests a signed upload payload from `POST /api/uploads/signature`.
2. Flutter uploads image bytes directly to Cloudinary (`https://api.cloudinary.com/v1_1/<cloudName>/image/upload`).
3. Flutter persists the returned `{ url, publicId }` on the corresponding user/event endpoint, and the backend automatically deletes replaced/removed assets from Cloudinary.
