# Desktop Control

Control a Windows or Linux computer from an Android phone over the local network.

**On the phone** the app shows only the controls and the settings of the paired computer:

- **Mouse**: touchpad, the three buttons and a wheel strip, with adjustable sensitivity and acceleration.
- **Keyboard**: text, common keys and combinations with Ctrl, Alt, Shift and Super.
- **Browser**: open a page or search, move through pages and tabs, zoom and full screen.
- **Media**: play, pause and skip in any player, controls of their own for YouTube and Netflix, and the volume.

**On the computer** it shows only the server: its status and address, the phones with access and the certificate fingerprint. Closing or minimizing the window leaves the server running in the system tray, whose menu opens the window, stops or starts the server, or quits.

## Screenshots

### Phone

| Mouse | Keyboard | Browser | Media |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/phone-mouse.png" width="200" alt="Touchpad, wheel strip and mouse buttons"> | <img src="docs/screenshots/phone-keyboard.png" width="200" alt="Text field, modifiers and common keys"> | <img src="docs/screenshots/phone-browser.png" width="200" alt="Address field, navigation, tabs and zoom"> | <img src="docs/screenshots/phone-media.png" width="200" alt="YouTube controls and volume"> |

### Computer

| Server | Pairing a phone |
| :---: | :---: |
| <img src="docs/screenshots/computer-server.png" width="320" alt="Server status, paired phones and certificate fingerprint"> | <img src="docs/screenshots/computer-pairing.png" width="320" alt="QR code to pair a phone"> |

## Stack

- **App**: Flutter 3.50 (Dart 3.14), one codebase for the computer and the phone
- **State, navigation, injection**: flutter_bloc, go_router, GetIt
- **Native access**: `dart:ffi` (X11/XTEST, libxkbcommon and GIO on Linux, `SendInput`, Core Audio and the shell on Windows), the remote desktop portal and a GNOME Shell extension on Wayland, `wpctl` or `pactl` on Linux, and the system tray in the C++ code of each runner
- **Connection**: WebSocket over TLS with a pinned self-signed certificate

## Prerequisites

- Flutter 3.50.4 or newer
- **Android**: Android SDK, phone with Android 7 or newer
- **Linux**: `sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev libsecret-1-dev`, plus a running keyring (GNOME Keyring or KWallet), PipeWire with WirePlumber or `pulseaudio-utils` for the volume, and an X11 session or GNOME 50 on Wayland (Ubuntu 26.04)
- **Windows**: Visual Studio with *Desktop development with C++* and the *C++ ATL* component

## Getting started

1. Install the packages:
   ```bash
   flutter pub get
   ```
2. Start the app on the computer:
   ```bash
   flutter run -d linux     # or: flutter run -d windows
   ```
3. Install it on the phone:
   ```bash
   flutter run -d <phone-id>
   ```
4. On the computer choose **Pair a phone**, and scan the code with the phone. Both must be on the same network.

If the phone cannot reach the computer, allow TCP port 47800 for the local network in the computer's firewall, for example:

```bash
sudo ufw allow from 192.168.0.0/16 to any port 47800 proto tcp
```

## Installing it

The [releases](https://github.com/juanmadev5/desktop-control/releases) have the Windows version and the Android package for 64-bit ARM phones:

1. On the computer, extract the whole zip to a permanent folder and run `desktop_control.exe` from there. It needs the [Visual C++ Redistributable](https://learn.microsoft.com/cpp/windows/latest-supported-vc-redist) for x64.
2. On the phone, open the APK and allow installing from that source.

### Building it

For Linux, or to use your own signing key. Release builds do not depend on the development tools:

1. On the computer, copy the whole bundle to a permanent folder and run `desktop_control` from there. It does not work without the files next to it.
   ```bash
   flutter build linux --release      # build/linux/x64/release/bundle/
   flutter build windows --release    # build/windows/x64/runner/Release/ (on Windows)
   ```
   On Linux, run `./install.sh` from that folder. It adds the application to the menu and, on GNOME, installs the extension that the browser controls need: log out and back in to start it. `./install.sh --uninstall` removes both.
2. On the phone, with USB debugging enabled:
   ```bash
   flutter build apk --release --split-per-abi --target-platform android-arm64 --split-debug-info=build/symbols
   adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
   ```
   The package only holds the code of 64-bit ARM phones, which makes it about a third of the size of one for every phone. For a 32-bit phone use `android-arm` and install `app-armeabi-v7a-release.apk`. Keep `build/symbols`: `flutter symbolize` needs it to read the stack traces of that build.

   On Windows, if it fails with `Could not close incremental caches`, the project and the packages are on different drives: add `-P kotlin.incremental=false`.

Installing a new version keeps the pairing, as long as the Android package is signed with the same key.

## Configuration

There are no environment variables. The computer's certificate and the pairing tokens live in the system's secure storage. Android release builds are signed with the debug key, which is only fit for personal use: publishing the app needs a key of its own, and changing it means uninstalling the app and pairing again.

## Available commands

```bash
flutter analyze              # Static analysis
flutter test                 # Unit, widget and loopback integration tests
flutter gen-l10n             # Regenerate translations after editing the ARB files
flutter build apk            # Android package for every architecture
flutter build linux          # Linux bundle
flutter build windows        # Windows bundle (on Windows)
```

## Security

- Nothing is accepted before pairing. The code is random, works once and expires in two minutes.
- The phone only talks to the computer whose certificate it saw in the QR code.
- Each phone has its own token, and removing it from the list closes its connection at once.
- The computer accepts a closed list of actions. The only program it starts is the default browser, always with a web page and never with a file. Even so, a paired phone can do whatever someone at the keyboard could, so pair only phones you trust.

## Known limitations

- On Wayland only GNOME 50 is supported. The first time a phone uses the keyboard or the mouse, the computer asks for permission: turn on **Allow Remote Interaction** and choose **Share**. It is remembered if the application was installed with `install.sh`, and GNOME shows an orange icon while it is in use.
- On Wayland, a text with characters that the active keyboard layout lacks, such as `ñ` on the American one or an emoji, is pasted with Ctrl+V. That replaces the clipboard, and does not work in terminals. Caps Lock also changes the text that is typed.
- On Wayland, without the GNOME extension only opening pages works among the browser controls.
- Going to a page starts the default browser of the computer when none is open; searches then use Google instead of the search engine of the browser. The other browser controls need one already open: Chrome, Chromium, Edge, Brave, Opera, Vivaldi, Firefox, LibreWolf or Waterfox. With several, the one used last receives them.
- On Windows, windows running as administrator ignore the keyboard and the mouse. Windows also reserves Ctrl+Alt+Del for the physical keyboard.
- The YouTube and Netflix controls need the video in the visible tab of a browser window, and do nothing while the cursor is in a text box of the page.
- On a desktop without a system tray, closing the window stops the server.
- When the server restarts, the phone does not reconnect by itself: choose **Retry** or open the app again.

## Project structure

```text
lib/
├── ui/        # Screens and Cubits: host (computer), remote_* (phone)
├── domain/    # Models and the use case that authorizes every request
├── data/      # Repositories, native and network services, wire formats, shortcuts
├── di/        # Dependency registration
├── routing/   # Routes
└── l10n/      # English and Spanish texts
test/          # Unit, widget and integration tests
linux/runner/, windows/runner/  # Window, system tray and icons of the computer app
```
