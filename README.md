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
