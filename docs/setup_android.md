# Android setup

1. Install Android Studio and its Android SDK, platform tools, and an emulator image (or enable USB debugging on a device).
2. Run `flutter doctor --android-licenses`, accept the licenses, then verify with `flutter doctor`.
3. If Flutter asks for Windows symlink support during runner generation, enable Developer Mode with `start ms-settings:developers`.
4. From the repository root, generate the Android and Windows Flutter runners:

```powershell
.\scripts\bootstrap_flutter.ps1
```

5. Start an emulator and run:

```powershell
cd app
flutter devices
flutter run -d <device-id>
```

On the Android emulator, the development backend URL defaults to `http://10.0.2.2:8000`. A physical device needs a reachable LAN address supplied with `--dart-define=VOXVISION_API_URL=...`. A release build must use a deployed backend URL:

```powershell
flutter build apk --release --dart-define=VOXVISION_API_URL=https://api.example.com
```

Android build and runtime verification require the Android toolchain and device/emulator; they are not implied by the presence of Flutter source files.
