# CRM mobile app (Flutter)

Shell for the Real Estate Lead Management CRM mobile app (plan Phase 1). Placeholder identifiers (`com.example.crm_mobile`) are used until D2 (product name) is confirmed.

- State: Riverpod 3.5
- Routing: go_router 18 (stateful shell with 5 tabs: Home, Leads, Follow-ups, Properties, Profile; sign-in route)
- UI library: `material_ui` 1.14 (Flutter 3.50 deprecates `package:flutter/material.dart`)
- API client: generated package `packages/crm_api` (do not edit by hand; regenerate with `tool/generate_api.sh`)

```bash
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1   # Android emulator
```

Platform folders (`android/`, `ios/`) were created with `flutter create --org com.example` and target API 36 / iOS 15. They are not signed and must not be used for a store release. See `../README.md` and `../docs/phase-1/PHASE_1_REPORT.md`.
