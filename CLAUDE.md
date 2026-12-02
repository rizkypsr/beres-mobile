# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Flutter app for the "Beres" bank sampah (waste bank) service: sell waste (jual sampah), waste pickup donations (sedekah / jemput sampah), balance transfer, PPOB bill payments, UMKM shop, environment-learning challenges, and transaction logs. UI copy is Indonesian.

- Dart package name is `ovo_ui` (legacy from an OVO UI template) — all imports are `package:ovo_ui/...`, even though the Android/iOS app id is `com.beres.mobile`.
- Version lives in `pubspec.yaml` (`version: X.Y.Z+build`); bump the build number for each store release.

## Commands

```bash
flutter pub get
flutter run                      # debug on connected device/simulator
flutter analyze                  # lints from flutter_lints (analysis_options.yaml)
flutter build appbundle --release
flutter build ipa --release
./check_elf_alignment.sh build/app/outputs/flutter-apk/app-release.apk   # verify 16KB page-size alignment of native libs (Play requirement)
dart run flutter_native_splash:create    # regenerate splash from pubspec config
dart run flutter_launcher_icons          # regenerate launcher icons
```

There is no `test/` directory; no automated tests exist.

Android release signing reads `android/key.properties` (keyAlias, keyPassword, storeFile, storePassword); release builds fail to sign without it.

## Backend / environment

All endpoints are constants in `lib/Constant/ApiUrl.dart`, built from `baseUrl` / `baseUrlApi`. Production vs staging is switched by commenting/uncommenting the two base URL lines there — check which is active before building a release. Controllers also build some URLs inline as `'$baseUrlApi/...'`.

There is no auth token/session layer. Users are identified by a user ID that is entered manually or scanned from a QR code via the `features/verification` flow (ID → PIN check against `/elearnings/check-pin`); the verification screens return `{userId, userType}` through `Get.back(result: ...)` and the calling screen passes the ID into the next feature's controller.

## Architecture

Two coexisting code layouts:

1. **`lib/features/<feature>/`** — newer code; prefer this for new work. Each feature has:
   - `controllers/` — `GetxController` subclasses holding `.obs` state and doing HTTP calls directly with `package:http` + `json.decode` (no repository/service layer). Errors are surfaced via `Fluttertoast` or `Get.snackbar`.
   - `models/` or `entities/` (home uses the misspelled `entitties/`) — plain classes with `fromJson`/`toJson`.
   - `presentations/` — screens, plus `presentations/widgets/`.
2. **`lib/Screen/`** — legacy code (mostly `Screen/Home/Component/`), with `*_services.dart` files doing fetches inside widgets. Newer features still import a few things from here (e.g. `SuccessPage` from `Screen/Home/Component/response.dart`), so don't delete legacy files without checking references.

Shared pieces: `lib/core/presentations/widgets/` (bottom nav, form fields, YouTube player), `lib/Constant/` (API URLs, colors, theme), `lib/Screen/Theme.dart` (`mytheme()` applied in `main.dart`).

### State management & navigation (GetX)

- App root is `GetMaterialApp` → `MainScreen` (`lib/main_screen.dart`): a `PageView` (currently only `HomeScreen`) with a docked FAB (`MainFAB`, QR entry) and `BottomNav`.
- Controllers are created in screens with `Get.put(Controller()..fetchX(id))` and retrieved by child widgets/next screens with `Get.find<Controller>()`. Multi-step flows (e.g. jual sampah: product screen → cart → confirmation; transfer → saldo → confirmation) depend on the controller still being registered, so `Get.find` will throw if a screen is reached without its parent having `Get.put` it.
- On successful submission, flows explicitly `Get.delete<...>()` their controllers to reset state before navigating to the success page.
- Navigation mostly uses `Get.to(...)` / `Get.back(...)`, with some plain `Navigator.push` remaining.
