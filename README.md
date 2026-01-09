# PlateMate

Aplikasi mobile Flutter untuk tracking nutrisi harian, log makanan, air, dan profil kesehatan, dengan dukungan AI untuk estimasi nutrisi.

## Tim (Kelompok 1)
| Nama | NPM |
| --- | --- |
| Sita Novitasari | 085023006 |
| Sabran Jamila | 085023011 |
| Nehemiah Stephen | 085023019 |
| Reynaldi Bayu Aji | 085023012 |


## Ringkas Arsitektur
- Flutter + Dart, Riverpod sebagai state management.
- Supabase untuk Auth dan database.
- Spoonacular API untuk data nutrisi makanan.
- Google Gemini AI untuk estimasi nutrisi dari teks dan foto.
- RevenueCat untuk premium subscription (opsional, feature flag).

## Konfigurasi Project

### Prasyarat
- Flutter SDK 3.10+ dan Dart 3.x.
- Android Studio atau Xcode (untuk build mobile).

### API Keys dan Environment
Project menerima konfigurasi via `--dart-define`.

Wajib:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `GEMINI_API_KEY`

Opsional:
- `GEMINI_MODEL` (default: `gemini-2.5-flash`)
- `REVENUECAT_ANDROID_API_KEY`
- `REVENUECAT_IOS_API_KEY`
- `ENV` (dev | staging | prod)

Contoh run (PowerShell):
```powershell
flutter run `
  --dart-define=SUPABASE_URL="https://your-project.supabase.co" `
  --dart-define=SUPABASE_ANON_KEY="your_supabase_anon_key" `
  --dart-define=GEMINI_API_KEY="your_gemini_key" `
  --dart-define=GEMINI_MODEL="gemini-2.5-flash" `
  --dart-define=ENV="dev"
```

Opsional (RevenueCat):
```powershell
--dart-define=REVENUECAT_ANDROID_API_KEY="your_rc_android_key" `
--dart-define=REVENUECAT_IOS_API_KEY="your_rc_ios_key"
```

Catatan konfigurasi penting:
- Supabase dibaca dari `--dart-define` di `lib/services/supabase_config.dart` dan akan error jika kosong.
- Spoonacular API key diset di `lib/services/nutrition_api_service.dart` pada konstanta `_apiKey`.

### Konfigurasi Supabase (DB)
Skema SQL contoh:
- `supabase/user_profiles.sql`
- `supabase/weight_logs.sql`

Tabel lain yang dipakai aplikasi:
- `food_logs`
- `water_logs`

Sesuaikan RLS policy sesuai kebutuhan keamanan data.

## Menjalankan Project
- Install dependencies: `flutter pub get`
- Jalankan app dengan `flutter run` + `--dart-define` (lihat contoh di atas)

## Pemilihan API (Alasan)
- Supabase: cepat untuk Auth + Postgres + RLS, cocok untuk MVP mobile.
- Spoonacular: database makanan dan nutrisi lengkap, mudah diintegrasikan.
- Gemini AI: parsing bahasa natural (termasuk Bahasa Indonesia) dan multimodal (teks dan foto).
- RevenueCat: standar industri untuk subscription dan entitlements di mobile.

## Alur Data (Data Flow)
Alur umum:
```
Views (UI) -> Riverpod Providers -> Services -> API/DB -> Models -> UI
```

Contoh flow:
- Food search: UI -> `food_search_provider` -> `NutritionAPIService` -> Spoonacular -> `Food` -> UI.
- AI estimation: UI -> `ai_estimation_provider` -> `GeminiAIService` -> Gemini -> `Food` -> UI.
- Auth/Profile: UI -> `auth_provider` / `user_profile_provider` -> `AuthService` / `UserService` -> Supabase.

## Manajemen State (Riverpod)
- `StateProvider`: state sederhana (input text, flag loading).
- `FutureProvider`: fetch data async (search, detail, estimation).
- `StreamProvider`: auth state dan connectivity.
- `StateNotifierProvider`: state kompleks (auth flow, premium flow, food search).

## Struktur Kode (High-Level)
```
lib/
  constants/      # theme, warna, config, strings
  l10n/           # localization (ARB + generated)
  models/         # data models (Food, UserProfile, Logs)
  providers/      # Riverpod state management
  services/       # API layer (Supabase, Gemini, Spoonacular, RevenueCat)
  router/         # go_router config
  utils/          # calculator, validators, error handler
  views/          # screens
  widgets/        # reusable widgets + animations
```

## Implementasi State Management (Contoh)
- `auth_provider.dart`: auth stream dari Supabase, controller login/logout.
- `user_profile_provider.dart`: CRUD profil via Supabase.
- `food_log_provider.dart`, `water_log_provider.dart`, `weight_log_provider.dart`: log harian.
- `food_search_provider.dart`: search ke Spoonacular.
- `ai_estimation_provider.dart`: estimasi AI via Gemini.
- `premium_provider.dart`: status premium via RevenueCat + mock mode.

## Error Handling dan Offline
- `ErrorHandler` di `lib/utils/error_handler.dart` untuk normalisasi error.
- `NetworkUtils` di `lib/utils/network_utils.dart` untuk cek koneksi dan DNS lookup.

Built with care by Sita, Sabran, Nehe, dan Bayu using Flutter.
