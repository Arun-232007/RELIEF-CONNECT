# RELIEF-CONNECT — Integrated Build

This folder combines the five submitted member modules.

## Master ownership
- Member 1: final app shell, authentication UI, affected-person UI, volunteer UI
- Member 2: backend contract, constants/enums, FastAPI/PostgreSQL
- Member 3: Drift/offline storage, API service, automatic sync, on-device AI
- Member 4: maps, location, alerts, shared widgets
- Member 5: NGO/Admin UI, priority/AI backend files, localization

## Backend
The Flutter API base URL is currently:

`http://10.193.88.65:8000`

Change it in:
- `lib/services/api_service.dart`
- `lib/core/constants/api_constants.dart`

## Run Flutter
From this directory:

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter devices
flutter run -d emulator-5554
```

## Build APK

```powershell
flutter build apk --release
```

APK output:

`build\app\outputs\flutter-apk\app-release.apk`

## Important integration behavior
- Login/register use the backend phone-number authentication contract.
- Affected-person help requests use the backend API when online.
- If the request cannot be sent, it is stored locally in Drift and added to the sync queue.
- `SyncService` listens for connectivity and automatically retries pending requests.
- Admin/NGO routes are included in the final router.
- Map/location permissions are enabled in AndroidManifest.xml.

## Known backend scope limitations
The supplied Member 2 backend does not currently expose dedicated endpoints for duplicate clusters, admin user management, NGO resources/allocations, or a priority queue. The integrated mobile code keeps those screens safe, while using the available `/api/requests`, `/api/admin`, `/api/alerts`, `/api/ngos/summary`, and volunteer endpoints where applicable.

The supplied Member 5 server-side AI files are included; the current backend uses the transparent priority fallback when no trained TFLite server model is present.
