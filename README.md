# WallpaperAI - iOS App

## Описание
iOS приложение для генерации обоев с поддержкой:
- Статичных и анимированных обоев
- Генерации обоев по описанию (AI)
- Подписки (StoreKit 2)
- Live Photo обоев (iOS 17+)

## Требования
- iOS 15.0+
- Xcode 15+
- Swift 5.9+

## Архитектура
- SwiftUI + MVVM
- StoreKit 2 для подписок
- Firebase/Supabase как BaaS

## Структура проекта
```
WallpaperAI/
├── App/
│   ├── WallpaperAIApp.swift
│   ├── AppDelegate.swift
│   └── Info.plist
├── Models/
│   ├── User.swift
│   ├── Quota.swift
│   ├── Subscription.swift
│   ├── GenerationJob.swift
│   ├── Wallpaper.swift
│   └── Style.swift
├── Services/
│   ├── AuthService.swift
│   ├── QuotaService.swift
│   ├── SubscriptionService.swift
│   ├── GenerationService.swift
│   └── StorageService.swift
├── ViewModels/
│   ├── HomeViewModel.swift
│   ├── GeneratorViewModel.swift
│   ├── PaywallViewModel.swift
│   └── SettingsViewModel.swift
├── Views/
│   ├── HomeView.swift
│   ├── GeneratorView.swift
│   ├── PaywallView.swift
│   ├── SettingsView.swift
│   ├── Components/
│   │   ├── WallpaperCard.swift
│   │   ├── StylePicker.swift
│   │   └── LoadingIndicator.swift
│   └── Onboarding/
│       ├── WelcomeView.swift
│       └── PermissionsView.swift
├── Resources/
│   ├── Assets.xcassets
│   └── Localizable.strings
├── Utilities/
│   ├── Extensions/
│   ├── Constants.swift
│   └── Helpers.swift
└── project.yml
```

## Подписка
- Free: 5 генераций
- Premium:
  - Режим А: 20 генераций сразу
  - Режим Б: 5 генераций в день

## License
MIT

## Backend MVP (added)

A new `backend/` folder is included with FastAPI + PostgreSQL Docker setup.

### Quick start

```bash
cd backend
docker compose up --build
```

API base: `http://localhost:8000`

Use header `X-User-Id` for MVP auth (replace with JWT in production).

### Main endpoints
- `GET /health`
- `GET /quota`
- `POST /quota/mode` (`immediate` or `daily`)
- `POST /generation/jobs`
- `GET /generation/jobs/{jobId}`
- `POST /generation/jobs/{jobId}/mock-complete` (dev only)
- `POST /quota/consume`
- `POST /iap/verify` (MVP mock)

### Notes
- `POST /iap/verify` is a mock verifier placeholder and must be replaced with real Apple JWS verification before production.
- Quota consumption is atomic (`SELECT ... FOR UPDATE`) to prevent double-spend.
