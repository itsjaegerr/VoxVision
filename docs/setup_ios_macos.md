# iOS and macOS setup

Flutter supports iOS and macOS targets, but building them requires macOS with the relevant Apple tooling; they cannot be built from Windows.

On macOS, install Xcode and its command-line tools, accept the Xcode license, install Flutter, and run `flutter doctor`. Then:

```bash
cd app
flutter create --platforms=ios,macos --project-name voxvision_ai .
flutter pub get
flutter run -d macos
flutter run -d <ios-simulator-id>
```

For distribution, configure Apple signing and provisioning in Xcode before running `flutter build macos --release` or `flutter build ipa --release`. Set `VOXVISION_API_URL` to the deployed HTTPS backend for release builds.
