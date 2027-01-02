# Project Conventions Overlay

Project-specific paths, decisions, and reference features built on top of `docs/conventions/base/`. Never duplicate rules from `base/` here — only add what is specific to this repository.

## Service layout & real paths

- `lib/` — single Flutter application (`com.jmdev.app.desktop_control`). On Windows and Linux it is the **host** that receives commands; on Android it is the **remote** that sends them. `lib/main.dart` picks the role.
- `lib/ui/host/` — computer screen; `lib/ui/remote_pairing/`, `lib/ui/remote_browser/`, `lib/ui/remote_control/`, `lib/ui/remote_keyboard/`, `lib/ui/remote_pointer/` and `lib/ui/remote_settings/` — phone screens. Each platform registers only its own routes and dependencies, so never mix them.
- `lib/domain/use_cases/handle_remote_request.dart` — the only path from the network to the computer; authorization happens here.
- `lib/data/services/volume/`, `lib/data/services/text_input/`, `lib/data/services/keyboard/`, `lib/data/services/browser_window/`, `lib/data/services/default_browser/`, `lib/data/services/system_tray/` and `lib/data/services/pointer/` — native access per operating system; `lib/data/services/linux/`, `lib/data/services/x11/`, `lib/data/services/wayland/` and `lib/data/services/win32/` hold what they share on each one.
- `linux/runner/resources/icons/` — application icon in every size; the 512×512 file is the original. `windows/runner/resources/app_icon.ico` and the Android mipmaps come from it, the latter split into background and foreground so that launchers can shape it.
- `lib/data/models/control_api.dart` — paths, headers and field names shared by both ends.
- `lib/di/` — GetIt modules; `lib/routing/` — go_router routes; `lib/l10n/` — ARB files.
- `test/integration/` — real TLS connections on the loopback interface.

## Per-project decisions

- **Does the Flutter app need multiple languages (enables `flutter_localizations` + `intl` + ARB files from day one)?** → Yes: English (template, `lib/l10n/app_en.arb`) and Spanish (`lib/l10n/app_es.arb`). Assumed from the developer's other projects.
- **Platforms** → Android, Windows and Linux. iOS is out of scope because it needs a Mac to build. Assumed.
- **Release signing** → Android release builds use the debug key, at the developer's request. A key of its own is needed before publishing.
- **Titles** → The computer screen has no app bar, because the title bar of its window already shows the name.
- **Git** → Only the `main` branch: commits go straight to it.
- **Commands** → Closed list in `RemoteCommand`. Never add one that runs arbitrary programs or shell input.
- **Trust** → Pairing by single-use code (2 minutes), certificate pinned by SHA-256 fingerprint, one revocable token per device, only its hash stored on the computer.
- **Browser** → Controlled with the shortcuts Chromium and Firefox share ([browser_shortcuts.dart](../../lib/data/models/browser_shortcuts.dart)), only after its window has received the keyboard, so that no other program gets them. Only going to a page launches it, when none is open: the default browser of the system, always with a web page ([browser_address.dart](../../lib/data/models/browser_address.dart)) and never with a file or another program.
- **Video sites** → Controlled with the shortcuts each site documents ([video_shortcuts.dart](../../lib/data/models/video_shortcuts.dart)). They are single letters, so they are only pressed in a browser window whose title shows the site.
- **System tray** → The icon, its menu and hiding the window live in the runners (`system_tray` in `linux/runner/` and `windows/runner/`); Dart only sends the texts and starts or stops the server. Never hide the window without a visible icon. Its icon is the one of the application. Only one instance runs; opening the application again shows its window.
- **Text, keys and pointer on Wayland** → Through the remote desktop portal ([remote_desktop_session.dart](../../lib/data/services/wayland/remote_desktop_session.dart)), which asks the user for permission. Every call to the portal goes through [desktop_portal.dart](../../lib/data/services/wayland/desktop_portal.dart), because the first one decides which application the permission belongs to. Keys are sent by keycode: GNOME presses the wrong key for some keysyms, and ignores the missing ones without an error.
- **Browser on Wayland** → Only with the GNOME Shell extension in `linux/gnome-extension/`, since GNOME lets no program focus the window of another. It answers whether a window was found and never its title. Add each GNOME version to its `metadata.json` only after trying it.
- **Installing on Linux** → `linux/packaging/install.sh` travels in the bundle. Without its menu entry the portal does not recognize the application.
- **Computer window** → Limited to 360×480–640×900 and not maximizable, because its content is one narrow column. Set in `linux/runner/my_application.cc` and `windows/runner/win32_window.cpp`.
- **Rendering on Linux** → By the CPU and without Impeller, set in `linux/runner/my_application.cc`. The window is small and mostly hidden, and OpenGL took about 22 MB of private memory more. Measure again before adding animations or going back.
- **Destructive actions** (unpairing, removing a phone) → Always ask through `confirmDestructiveAction`.

## Reference features ("Adding something new")

Copy these existing features when implementing new ones:

- **New command**: [remote_command.dart](../../lib/domain/models/remote_command.dart) → [remote_command_codec.dart](../../lib/data/models/remote_command_codec.dart) → [desktop_repository.dart](../../lib/data/repositories/desktop_repository.dart) → [handle_remote_request.dart](../../lib/domain/use_cases/handle_remote_request.dart).
- **Native service per operating system**: [volume_service.dart](../../lib/data/services/volume/volume_service.dart) with its Linux and Windows implementations, selected in [host_module.dart](../../lib/di/host_module.dart).
- **Video site**: [video_site.dart](../../lib/domain/models/video_site.dart) → [video_shortcuts.dart](../../lib/data/models/video_shortcuts.dart) → [video_site_controls.dart](../../lib/ui/remote_control/widgets/video_site_controls.dart). Only add actions whose shortcut the site documents.
- **Screen with its Cubit**: [remote_control_cubit.dart](../../lib/ui/remote_control/view_models/remote_control_cubit.dart) and [remote_control_screen.dart](../../lib/ui/remote_control/widgets/remote_control_screen.dart).

## Day-1 mechanical enforcement checklist

Wire these up during project bootstrap so tooling catches violations automatically instead of relying on prompt memory:

- [x] `.gitignore` lists `.env`, local secret/config overrides, build output, and dependency directories before the first commit.
- [x] No `Co-Authored-By` or AI-attribution trailers in commits.
- [x] `flutter analyze` (or `dart analyze`) passes clean with zero warnings/lints.
- [x] `FlutterError.onError`, `PlatformDispatcher.instance.onError`, and release `ErrorWidget.builder` wired at startup.
