# VoxVision AI

VoxVision AI is a Flutter mobile/desktop app with a Python FastAPI backend. The initial deliverable is **Phase 1**: an adaptive app shell, interactive demo diagrams, locally persisted learning sessions, and an API health endpoint.

The app starts without API credentials. Demo diagrams are deterministic examples—not AI-generated explanations. AI generation, voice, PDF processing, web/image research, and cloud sync are not implemented yet; the UI identifies those limitations rather than returning fake results.

## Project layout

- `app/` — Flutter application for Android, Windows, and other supported Flutter targets.
- `backend/` — independent FastAPI service.
- `docs/` — platform setup, architecture, and API notes.

## Prerequisites

- Flutter SDK on the stable channel, including Dart.
- For Android: Android Studio, Android SDK/platform tools, and an accepted Android SDK license.
- For Windows desktop: Windows 10/11 and Visual Studio 2022 with the **Desktop development with C++** workload.
- Python 3.10+ for the backend.

## Run on Windows

In PowerShell:

```powershell
flutter doctor
.\scripts\bootstrap_flutter.ps1
Set-Location app
flutter run -d windows
```

Flutter must have its Windows desktop support enabled. If needed, enable it with `flutter config --enable-windows-desktop`, then run `flutter doctor` again.
The bootstrap script uses `flutter create` to generate the native Android and Windows runner projects required by Flutter tooling. Windows plugin builds require symbolic-link support; enable Developer Mode in Windows Settings (`start ms-settings:developers`) before bootstrapping if Flutter asks for it.

## Optional browser preview

The browser preview is useful when native platform toolchains are not installed; Flutter for Android/Windows remains the primary app:

```powershell
cd app
if (-not (Test-Path .\web)) { flutter create --platforms=web --project-name voxvision_ai . }
flutter run -d chrome --web-hostname 127.0.0.1 --web-port 8080
```

## Run on Android

Start an emulator or connect a device with USB debugging enabled:

```powershell
flutter doctor --android-licenses
flutter devices
.\scripts\bootstrap_flutter.ps1
cd app
flutter pub get
flutter run -d <device-id>
```

For a debug Android emulator, the health-check client uses `10.0.2.2` to reach the host machine. For a physical device, provide a host address reachable on the same network, for example:

```powershell
flutter run -d <device-id> --dart-define=VOXVISION_API_URL=http://192.168.1.20:8000
```

Do not use the emulator host address in a release deployment. Configure a deployed HTTPS API URL instead:

```powershell
flutter build apk --release --dart-define=VOXVISION_API_URL=https://api.example.com
```

## Run the backend

From the repository root:

```powershell
py -3 -m venv backend\.venv
.\backend\.venv\Scripts\python.exe -m pip install -e .\backend
.\backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --reload --host 0.0.0.0 --port 8000
```

Check `http://127.0.0.1:8000/api/v1/health` or the interactive API documentation at `http://127.0.0.1:8000/docs`.

## Checks and packaging

```powershell
cd app
flutter analyze
flutter test
flutter build windows
flutter build apk
```

Backend checks:

```powershell
.\backend\.venv\Scripts\python.exe -m pip install -e "backend[dev]"
.\backend\.venv\Scripts\python.exe -m pytest backend\tests
```

Windows setup, iOS/macOS setup, architecture, and API details are in [`docs/`](docs/).

## Privacy and configuration

The Phase 1 client stores session data on-device using platform preferences. It makes no AI, speech, document, or search requests. The backend health endpoint reports only service status. Never put provider secrets in Flutter or commit them to `.env`; backend provider configuration will be introduced in a later phase.
