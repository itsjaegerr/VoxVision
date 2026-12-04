# Windows setup

## Flutter desktop app

1. Install the stable Flutter SDK and add `flutter\bin` to `PATH`.
2. Install Visual Studio 2022 and select the **Desktop development with C++** workload.
3. Enable Windows Developer Mode if Flutter reports that plugin builds require symlink support. Open Settings with `start ms-settings:developers`.
4. In PowerShell, run `flutter doctor` and resolve any Windows toolchain issues.
5. Generate the native runner projects and run the app:

```powershell
.\scripts\bootstrap_flutter.ps1
cd app
flutter pub get
flutter run -d windows
```

To build a Windows release package:

```powershell
flutter build windows --release
```

The output is placed under `app\build\windows\x64\runner\Release` (the exact intermediate path can vary by Flutter version).

## FastAPI backend

From the repository root:

```powershell
py -3 -m venv backend\.venv
.\backend\.venv\Scripts\python.exe -m pip install -e .\backend
.\backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --reload --host 0.0.0.0 --port 8000
```

The backend binds to all interfaces so an Android emulator or LAN device can reach it. Use a firewall rule and trusted network appropriate to your environment; do not expose this development server publicly.

Run backend tests with:

```powershell
.\backend\.venv\Scripts\python.exe -m pip install -e "backend[dev]"
.\backend\.venv\Scripts\python.exe -m pytest backend\tests
```
