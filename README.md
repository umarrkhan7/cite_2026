# CITE 2026 App

Flutter starter with **GetX** (state, routing, DI) and **Supabase** (auth + database), ready to build features on.

## Quick start

```bash
git clone <repo-url>
cd cite_2026_app
cp .env.example .env        # then put your Supabase URL and anon key in .env
flutter pub get
flutter run
```

Requirements: Flutter 3.32 or newer (Dart 3.8+). If you are on Flutter **3.50.0** exactly, upgrade (`flutter upgrade`): that release drops `.env` from Android builds.

`.env` is git-ignored. Every teammate creates their own copy. Never commit real keys.

```env
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-anon-or-publishable-key
```

Find both in Supabase dashboard > Project Settings > API. After changing `.env`, do a full restart (not hot reload).

### Sample data (optional)

The starter has a login screen and a Notes screen to prove Supabase works end to end. To use it, run `supabase/schema.sql` in the Supabase SQL Editor. For quick testing, you can turn off "Confirm email" under Authentication > Sign In / Providers > Email.

## Folder structure

```
lib/
├── main.dart                 # loads .env, inits Supabase, runs GetMaterialApp
├── routes/
│   ├── app_routes.dart       # route name constants (Routes.home ...)
│   └── app_pages.dart        # GetPage list: route -> view + binding
├── bindings/                 # one binding per screen (+ initial_binding for app-wide deps)
├── controllers/              # GetxControllers, one per screen
├── repo/                     # data layer: all Supabase calls live here
│   ├── base_repo.dart        # db getter + guard() error mapping -> AppException
│   ├── auth_repo.dart
│   └── notes_repo.dart       # sample CRUD, copy for new tables
├── models/                   # data classes with fromJson / toJson
├── services/
│   ├── app_config.dart       # reads values from .env
│   └── supabase_service.dart # Supabase.initialize + client getter
├── middlewares/              # GetMiddleware (auth guard)
├── views/                    # screens, one folder per feature
├── widgets/                  # reusable UI widgets
└── utils/
    ├── api/api_keys.dart     # .env key names, table and bucket names
    ├── assets/app_assets.dart
    ├── colors/app_colors.dart
    ├── strings/app_strings.dart
    ├── theme/app_theme.dart
    └── helpers/              # validators, snackbar helper
```

## Rules we follow

- Views extend `GetView<XController>` and hold no logic.
- Controllers call repositories, never `Supabase` directly.
- Repositories wrap every call in `guard(...)` so the UI gets a readable `AppException`.
- No hard-coded strings, colors or table names in views: use `utils/`.

## Adding a new screen (checklist)

1. `lib/models/item_model.dart` with `fromJson`.
2. `lib/repo/item_repo.dart` extending `BaseRepo` (add the table name to `Tables`).
3. `lib/controllers/item_controller.dart`.
4. `lib/bindings/item_binding.dart` that `lazyPut`s the repo and controller.
5. `lib/views/item/item_view.dart` extending `GetView<ItemController>`.
6. Add `Routes.item` in `app_routes.dart` and a `GetPage` in `app_pages.dart` (add `AuthMiddleware()` if it needs login).
7. Navigate with `Get.toNamed(Routes.item)`.

## Useful commands

```bash
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```

## Theme and colours (read before building a screen)

- All colours live in `lib/utils/colors/app_colors.dart`: `AppColors.light` and `AppColors.dark` palettes.
- In widgets, never write `Color(0x...)` or `Colors.xxx`. Use `context.colors.primary`, `context.colors.textPrimary`, etc.
  (`import '../../utils/helpers/context_ext.dart';`). Light/dark then works automatically.
- Ready-made pieces: `SoftCard`, `RoundIconButton`, `StatCard`, `GoalCard`, `SessionTile`, `context.colors.primaryGradient`, `softShadow`, `primaryGlow`.
- Theme mode: system by default; `Get.find<ThemeService>().toggle()` switches and remembers it.

## Setup (5 minutes)

1. Supabase > SQL Editor: paste and run `supabase/schema.sql`.
1b. Then run `supabase/02_admin_places.sql` (admin places table + `place-photos` bucket).
2. Supabase > Authentication > Sign In / Providers > Email: turn OFF "Confirm email" (faster testing).
3. `.env`: SUPABASE_URL, SUPABASE_ANON_KEY, GEOAPIFY_KEY (free key at myprojects.geoapify.com).
4. Register in the app, then make yourself admin in SQL Editor:
   `update public.profiles set is_admin = true where email = 'you@example.com';`
   Log out and in again: admins land on the Admin Dashboard, students on Home.

## Features

- Auth: register (name, email, password, confirm) / login with validation; role routing by `profiles.is_admin`; `AdminMiddleware` blocks students from `/admin`.
- Focus timer: 25/45/60 min (+1 min demo), start/pause/resume/give up, big countdown ring.
- Points & streak: awarded only by the `complete_session` database function.
- Progress: daily goal ring (editable, validated), points, streak, best streak, badges, history, leaderboard.
- Nearby places: GPS -> Geoapify (category in request) -> JSON parse -> Haversine distance -> sorted; search + category chips; list/map (OpenStreetMap) toggle; offline cache of last results.
- Place details: distance, favourite toggle, average rating, reviews, validated review form (one review per user per place; saving again edits it).
- Favourites: stored in Supabase per user; swipe to remove.
- Notifications: "timer paused" when you leave mid-session, and "session complete +points" (flutter_local_notifications; Android compileSdk 37 + desugaring set in android/app/build.gradle.kts).
- Admin (management only, cannot open the student app): dashboard charts (focus minutes per day, ratings breakdown, most favourited, top rated), places CRUD with photo upload to Storage, review moderation, students list with points/streak.
- Students see our admin-listed places (verified badge, photo) merged with live Geoapify places, sorted by Haversine distance.
- Errors handled: GPS off, permission denied / blocked (opens settings), no internet, API failure, empty results, invalid reviews.

## Anti-cheat (explain to judges)

- Clients cannot insert/update sessions or points (RLS + column grants). All writes go through `start_session` / `complete_session` / `cancel_session` (security definer).
- `started_at` / `completed_at` are SERVER time; completion is refused if less real time passed than the duration, so changing the phone clock does nothing.
- A session can earn points once (`status` must be `running`; row locked `for update`).
- Starting a session cancels any other running session of that user: no multi-device double points.
- Leaving the app auto-pauses the timer; time away is not counted.
- App restart: the unfinished session is restored as paused; the server still validates it.

