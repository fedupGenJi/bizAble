<div align="center">

<img src="mobile/assets/branding/bizable_icon_1024.png" alt="BizAble logo" width="120" />

# BizAble

**A voice-first business assistant for small shopkeepers in Nepal, built for people with disabilities.**

Record sales, purchases, stock and credit by speaking in Nepali or English, and hear your business explained in plain words.

![Flutter](https://img.shields.io/badge/Flutter-Android%20%7C%20iOS-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-Python%203.12-009688?logo=fastapi&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Neon-4169E1?logo=postgresql&logoColor=white)
![Render](https://img.shields.io/badge/Deployed%20on-Render-46E3B7?logo=render&logoColor=white)
![Languages](https://img.shields.io/badge/Languages-नेपाली%20%7C%20English-C8102E)

</div>

---

## Why BizAble

Many small business owners in Nepal keep their accounts on paper, or don't keep them at all. For owners who are blind, have low vision, have limited hand movement or don't read easily, ordinary bookkeeping apps are hard to use.

BizAble is built around **speaking instead of typing**. You say what happened, for example *"आज ५ वटा पाउरोटी बेचें"* ("sold 5 loaves of bread today"). The app fills in the entry, reads it back, and saves it when you say **हुन्छ** ("okay").

## Features

| | |
|---|---|
| 🎙️ **Voice entry** | Speak a sale, purchase, expense or return in Nepali or English. Speech is recognised **on the phone**, so it works without internet. |
| 🧾 **Voice forms** | Any form can be filled by voice, one question at a time. Say *"change garnu parcha"* to fix a field and **खारेज** to cancel. |
| 📦 **Inventory** | Stock levels, low-stock alerts, restocking from dealers, and the cost and profit of each product. |
| 💸 **Credit and invoices** | Track who owes you. Send invoices with a QR code and a pay link (eSewa). |
| 📊 **Insights** | Daily and monthly summaries and plain-language business advice, read aloud if you like. |
| ♿ **Accessibility** | A **Simplified** mode (one screen, four big boxes, one big mic), large text, high contrast, read-aloud and adjustable speaking speed. |
| 🇳🇵 **Made for Nepal** | Nepali and English, the Bikram Sambat calendar, and amounts in Rs. |
| 📶 **Works offline** | Entries made offline are queued and sync when the signal returns. |

## How it works

```mermaid
flowchart LR
    U(["🧑 Shop owner"]) -- speaks --> MIC["🎙️ Mic"]
    MIC --> STT["On-device speech-to-text<br/>Whisper (EN) · IndicConformer (NE)"]
    STT --> NLU["Form tagger<br/>fills fields one by one"]
    NLU --> CONFIRM{"Read back:<br/>is this right?"}
    CONFIRM -- "हुन्छ / yes" --> SAVE[("Saved entry")]
    CONFIRM -- "change garnu parcha" --> NLU
    CONFIRM -- "खारेज / cancel" --> X(["Cancelled"])
    SAVE --> TTS["🔊 Spoken reply"]
    TTS --> U
```

## Architecture

```mermaid
flowchart TB
    subgraph Phone["📱 Flutter app (Android / iOS)"]
        direction TB
        UI["Screens<br/>Home · Sales & Purchases · Inventory · Profile"]
        VOICE["Voice layer<br/>sherpa-onnx · platform TTS"]
        STATE["AppState<br/>offline queue · settings"]
        UI <--> STATE
        VOICE <--> UI
    end

    subgraph Render["☁️ Render"]
        API["FastAPI /v1 API"]
        JOBS["Background jobs<br/>reminders · overdue invoices"]
        WEB["Web pages<br/>pay page · dealer portal demo"]
    end

    DB[("🐘 Neon PostgreSQL")]

    STATE -- "HTTPS + JWT" --> API
    API --> DB
    JOBS --> DB
    WEB --> DB

    API -. sign-in .-> GOOGLE["Google Sign-In"]
    API -. push .-> FCM["Firebase Cloud Messaging"]
    API -. payments .-> ESEWA["eSewa"]
    API -. optional .-> AI["AI advice · ElevenLabs voice"]
```

## Project structure

```text
bizAble/
├── mobile/                  Flutter app
│   ├── lib/
│   │   ├── app/             App shell, state, theme, speech and voice sessions
│   │   ├── data/            API client, repositories, offline demo data
│   │   ├── domain/          Products, transactions, invoices, metrics
│   │   ├── features/        One folder per screen (assistant, inventory, invoices, …)
│   │   ├── l10n/            English and Nepali strings
│   │   └── ui/              Shared widgets (voice bar, forms, rows, icons)
│   ├── assets/              Branding, form-tagger model (speech models fetched separately)
│   ├── tool/                Speech-model fetcher and form-tagger training
│   ├── android/ · ios/      Native speech engines and platform TTS
│   └── test/                Widget, voice and resilience tests
│
├── backend/                 FastAPI service
│   ├── app/
│   │   ├── routers/         /v1 endpoints (auth, products, transactions, invoices, …)
│   │   ├── services/        Stock, profit, credit, payments, insights, push
│   │   ├── models/          SQLAlchemy models
│   │   └── web/             Pay page and demo web app
│   ├── alembic/             Database migrations
│   └── tests/               API tests against a real PostgreSQL
│
├── BACKEND_API.md           API reference
├── render.yaml              Render deploy blueprint
└── docker-compose.yml       Local PostgreSQL
```

## Tech stack

| Layer | Tools |
|---|---|
| App | Flutter, Dart, `google_sign_in`, `firebase_messaging`, `nepali_utils` |
| Speech | `sherpa-onnx` with Whisper (English) and IndicConformer (Nepali), on the device. Android/iOS text-to-speech. ElevenLabs online voice (optional) |
| Language understanding | A small form-tagger model trained for this app ([`mobile/tool/nlu`](mobile/tool/nlu/README.md)) |
| Backend | FastAPI, SQLAlchemy (async), asyncpg, Alembic |
| Data | PostgreSQL on Neon |
| Hosting | Render (API), Firebase (push notifications) |

## Getting started

### Backend

```powershell
cd backend
py -3.12 -m venv .venv
.venv\Scripts\pip install -r requirements-dev.txt
copy .env.example .env          # fill in DATABASE_URL and JWT_SECRET
.venv\Scripts\alembic upgrade head
.venv\Scripts\uvicorn app.main:app --reload
```

The full guide, covering Neon, Render, eSewa and tests, is in [`backend/README.md`](backend/README.md).

### App

```powershell
cd mobile
dart run tool/fetch_speech_models.dart   # on-device speech models (~240 MB)
flutter run --dart-define=API_BASE_URL=https://bizable.onrender.com
```

To try it **without a server**, on built-in sample data:

```powershell
flutter run --dart-define=DEMO=true
```

Sign-in options, push notifications and release builds are covered in [`mobile/README.md`](mobile/README.md).

### Tests

```powershell
cd mobile;  flutter test
cd backend; .venv\Scripts\pytest          # needs TEST_DATABASE_URL, never Neon
```

## Documentation

- [`BACKEND_API.md`](BACKEND_API.md): every endpoint, with requests and responses
- [`backend/README.md`](backend/README.md): running, deploying and seeding the backend
- [`mobile/README.md`](mobile/README.md): running and building the app
- [`mobile/tool/nlu/README.md`](mobile/tool/nlu/README.md): how the voice form model is trained

---

<div align="center">
Built for the AIDA hackathon · Made in Nepal 🇳🇵
</div>
