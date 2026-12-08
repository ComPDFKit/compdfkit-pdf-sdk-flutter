# ComPDFKit Flutter Example

A feature-rich sample app demonstrating PDF viewing, annotation, forms, page editing, content editing, search, security, and UI customization with `compdfkit_flutter`.

![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android%20%7C%20Web-blue)
![Dart](https://img.shields.io/badge/dart-%3E%3D3.4.0-blue)
![Flutter](https://img.shields.io/badge/flutter-%3E%3D3.22.0-blue)


<p align="center">
  <b>Android</b>
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <b>iOS</b>
</p>
<p align="center">
  <img src="../screenshots/screenshot_android.jpg" alt="Android" width="280"/>
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="../screenshots/screenshot_ios.png" alt="iOS" width="280"/>
</p>


---

## Quick Start

```bash
cd example
flutter pub get            # Install dependencies
flutter run                # Run on device/emulator
```

### License Setup

1. Obtain a license from [ComPDFKit](https://www.compdf.com).
2. Save it to `assets/license_key_flutter.xml`.
3. The app loads this file automatically via `AppAssets.licenseKeyFlutter`.

The WebViewer runtime is intentionally not committed to this repository. From
the repository root, prepare the verified 3.0.0 runtime before the first Web run:

```bash
./tool/bootstrap_webviewer_runtime.sh
```

The script downloads the official archive once into a shared local cache and
installs only the runtime into the ignored `web/compdfkit-webviewer/` directory.
That directory directly contains `webviewer.global.js` and `webviewer/`.
Codex worktrees can run the same command in their Local Environment setup script.

The Web example includes a default evaluation key. After preparing the
runtime, start it with:

```bash
flutter run -d chrome
```

To override the example key, keep your Web license in a local JSON file that
is not committed:

```json
{"COMPDFKIT_WEB_LICENSE":"<your Web license XML>"}
```

Then run:

```bash
flutter run -d chrome --dart-define-from-file=/absolute/path/to/web-license.json
```

To host the versioned runtime at another same-origin path, also pass:

```bash
--dart-define=COMPDFKIT_WEB_ASSET_BASE_URL=/vendor/compdfkit/3.0.0/
```

The current WebViewer bridge reads the controller from an iframe and therefore
does not support a cross-origin CDN URL. A reverse proxy or CDN path exposed
through the Flutter application's own origin is supported.

The Web example uses `compdfkit_web.dart`; native examples continue to use the
Android/iOS APIs and are not exposed through the Web controller. Both platform
entrypoints use the `CPDFReaderWidget` name, but return different, isolated
controller types. Replace the evaluation key before shipping a production
application.

---

## Feature Index

| Category | Description | Examples |
|----------|-------------|----------|
| **Viewer** | PDF open & display | Basic Viewer, Open External File, Modal Viewer, Dark Theme |
| **Annotations** | Create, edit, delete, import/export, render preview | Add/Edit/Delete Annotation, Render Appearance, XFDF, Custom Stamps, API Mode |
| **Forms** | Form fields & data | Create/Fill Fields, Default Style, Import/Export Data, API Mode |
| **Pages** | Page operations | Insert, Delete, Rotate, Move, Split, Thumbnails |
| **Security** | Passwords, watermarks, signatures | Set/Remove Password, Watermark, Permissions, Digital Signature |
| **Content Editor** | Text & image editing | Text/Image Editing, Edit Mode, Undo/Redo |
| **Widget Controller** | Viewer controls | Save, Zoom, Display Settings, Thumbnails, Snip/Preview Mode |
| **Search & Navigation** | Find & navigate | Text Search, Outline, Bookmarks, Page Navigation |
| **UI Customization** | Toolbar, context menu, style, and reader callback customization | Toolbar, Context Menu, UI Style, Event Listeners, Editor Selection Events, Reader UI Callbacks |
| **Document API** | Headless API usage | Open Document, Info, XFDF, Bookmarks, Render, Search |

### Use the UI Customization examples

- **Toolbar Customization** shows how to replace built-in toolbar actions with custom items.
- **Context Menu Customization** shows how to tailor the long-press menu for reader actions.
- **UI Style Customization** shows how to apply reader appearance settings.
- **Event Listeners** focuses on annotation and form creation events from `CPDFReaderWidgetController`.
- **Editor Selection Events** focuses on content editor selection state and edit area actions.
- **Reader UI Callbacks** focuses on widget-level callbacks such as search back and style dialog dismissal.

Check the category registry files under `lib/examples/*/_registry.dart` for the current in-app sample list.

---

## Project Structure

```
lib/
├─ main.dart                  # Entry point
├─ constants/                 # AppAssets & other constants
├─ cpdf_reader_page.dart      # Shared reader host
├─ app/                       # Home, Category, Settings pages
├─ examples/                  # Feature samples by category
├─ features/                  # Reusable PDF modules
├─ widgets/                   # Common UI components
├─ utils/, model/, theme/     # Helpers, models, theming
```

---

## Requirements

### Android

- Android Studio + NDK
- `minSdkVersion` >= 21, `compileSdkVersion` >= 33

### iOS

- Xcode 12+ & CocoaPods
- iOS 15.0+

### Web

- A modern browser with WebAssembly support
- A ComPDFKit Web license

---

## Build & Test

```bash
# Android APK
flutter build apk

# iOS (run CocoaPods first)
cd ios && pod install && cd ..
flutter build ios

# Analysis & tests
flutter analyze
flutter test
flutter test integration_test/
```

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| CocoaPods error | Run `pod install` in `ios/` |
| Android NDK missing | Install NDK via SDK Manager |
| License not applied | Verify `assets/license_key_flutter.xml` exists and is listed in `pubspec.yaml` |

---

## References

- [Flutter SDK Guide](https://www.compdf.com/guides/pdf-sdk/flutter/overview)
- [GitHub Repository](https://github.com/ComPDFKit/compdfkit-pdf-sdk-flutter)
