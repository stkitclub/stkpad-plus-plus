# Distribution Guide — STKPad++ (PC · Windows / Linux / macOS)

This document describes how STKPad++ is distributed as an open-source project, how the PC (desktop) build is produced, and how release APKs are produced for the Android edition.

## Distribution model

| Channel | What is published | Where |
|---|---|---|
| Source | Full Flutter/Dart source, assets, docs, scripts, CI workflow, committed `windows/` runner | This Git repository (root, no `src.zip`) |
| PC build (CI) | `STKPad++-PC-Windows-<ref>.zip` artifact (whole Release folder incl. EXE, DLLs, `data\`) + `SHA256SUMS.txt` | GitHub Actions run artifacts (`Build STKPad++ PC (Windows)`), 30-day retention |
| PC build (local) | `build\windows\x64\runner\Release\` folder (`stkpad.exe` + DLLs + `data\`), zipped for sharing | Built locally on Windows (or on a Windows CI runner); not committed |
| GitHub Release (Windows PC) | Pushing a `v*` tag (e.g. `v1.1.0`) builds the Windows release and publishes it automatically | Repository **Releases** page (`STKPad++-PC-Windows-<tag>.zip` + `SHA256SUMS.txt`) |
| CI preview APK | `STKPad++-release.apk` artifact (debug-signed, universal) | GitHub Actions run artifacts, 30-day retention |
| GitHub Release (Android) | Published from the mobile repository `stkitclub/stkpad-plus-plus-mobile` on its `v*` tag | Mobile repository **Releases** page (`STKPad++-Mobile-release.apk` + `SHA256SUMS.txt`) |

Binary artifacts (`.apk`, `.aab`, `build/`, `dist/`) are **not committed** to the repository. The canonical source of truth is the source tree itself; `stkpad-src.zip` was removed in favour of a normal open-source layout.

## Versioning

- App version: see `version:` in `pubspec.yaml` (`1.2.0+3` at the time of writing).
- Human-readable build label: `AppBrand.appVersion` and `AppBrand.buildNumber` in `lib/core/constants/app_brand.dart` (keep in sync with `pubspec.yaml`; enforced by `test/l10n/l10n_parity_test.dart` and `test/release/release_docs_test.dart`).
- Before a release, update both values, update `CHANGELOG.md`/`README.md`, and tag the commit (e.g. `v1.1.0`).

## Automated distribution via GitHub Actions

### Windows PC release — `.github/workflows/build-windows.yml`

Triggers:
- push to `main` or `master`;
- push of a tag starting with `v` (e.g. `v1.1.0`) — also publishes a GitHub Release;
- manual `workflow_dispatch`.

What it does on `windows-latest`:
1. Fetches Dart packages, runs `flutter analyze --no-pub` and `flutter test --no-pub`.
2. Builds `flutter build windows --release`.
3. Zips the `Release` folder to `dist\STKPad++-PC-Windows-<ref>.zip` (contains `stkpad.exe`, DLLs and `data\`) and writes `dist\SHA256SUMS.txt`.
4. Uploads artifact **`STKPad++-PC-Windows`** (30-day retention).
5. On a `v*` tag, creates or updates the GitHub Release titled `STKPad++ <version> (Windows PC)` and attaches the ZIP plus `SHA256SUMS.txt` (`GITHUB_TOKEN` with `contents: write`).

Download: repository **Releases** page, or **Actions** → latest successful run → **Artifacts** → `STKPad++-PC-Windows`.

### Android APK build — `.github/workflows/build-apk.yml`

Triggers:
- push to `main` or `master`;
- push of a tag starting with `v` (builds only — no GitHub Release here; Android releases are published from the mobile repository);
- manual `workflow_dispatch`.

What it does:
1. Stages a clean copy of the repository into `build_src/`.
2. Scaffolds Android with `flutter create --platforms=android --org az.edu.adnsu.stk.itclub --project-name stkpad .` if `android/` is absent.
3. Applies `android_overlay` launcher icons/colors/MainActivity and patches `AndroidManifest.xml` (label, round icon, Open-With/Share intent filters, storage permissions).
4. Bumps `file_picker`'s Android `compileSdk` to 36 when needed (Flutter stable compatibility).
5. Runs `flutter pub get`, `flutter analyze --no-pub`, `flutter test --no-pub` and `flutter build apk --release`.
6. Copies the APK to `dist/STKPad++-release.apk`, writes `dist/SHA256SUMS.txt`, and uploads artifact **`STKPad++-Release-APK`**.

Download: repository **Actions** tab → latest successful run → **Artifacts** → `STKPad++-Release-APK`. For the public Android release see <https://github.com/stkitclub/stkpad-plus-plus-mobile/releases>.

> CI builds are release-mode but signed with the default Flutter debug keystore because no production keystore is committed. They are suitable for testing/sideloading, not for Play Store submission.

## Local PC (Windows) build

Prerequisites: Flutter stable 3.50.x, Visual Studio (Community or Build Tools) with the **“Desktop development with C++”** workload, Windows 10/11 SDK, CMake (bundled with VS), and Windows **Developer Mode** enabled (plugins require symlink support). `windows/` is committed, so no `flutter create` is needed.

```powershell
# from repository root (PowerShell)
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter build windows --release
```

Output: `build\windows\x64\runner\Release\` containing `stkpad.exe`, `flutter_windows.dll`, the plugin DLLs and `data\`. Zip the **whole folder** to distribute; for local per-user installation use the bundled `scripts\install_windows.ps1` script described below. `flutter run -d windows` starts a debug build.

### Per-user Windows install script

`scripts\install_windows.ps1` installs the portable build for the current user without administrator rights (no MSIX/MSI tooling required):

```powershell
# Install from the local Release build (default source) or from a release ZIP:
powershell -ExecutionPolicy Bypass -File scripts\install_windows.ps1
powershell -ExecutionPolicy Bypass -File scripts\install_windows.ps1 -Source "dist\STKPad++-PC-Windows-v1.3.0.zip"
# Custom location, skip shortcuts or file associations:
powershell -ExecutionPolicy Bypass -File scripts\install_windows.ps1 -InstallDir "D:\Apps\STKPad++" -NoShortcut -NoAssociations
# Remove files, the Start Menu shortcut and the Open-with registration:
powershell -ExecutionPolicy Bypass -File scripts\install_windows.ps1 -Uninstall
```

The script copies the Release folder (or extracts the ZIP) into `%LOCALAPPDATA%\Programs\STKPad++`, creates a Start Menu shortcut and calls `scripts\register_windows_open_with.ps1 -ExePath <installed exe>`. Uninstalling removes the shortcut, the install folder and the `HKCU` Open-with registration.

The Windows runner also supports files dropped onto the window from Explorer (`WM_DROPFILES`), `stkpad.exe --goto file:line[:column]` to open a file at a position, and remembers the window geometry in `%LOCALAPPDATA%\STKPad++\window_state.txt`.

A Windows CI workflow is included at `.github/workflows/build-windows.yml`: on push/manual run it runs `flutter analyze`, `flutter test`, `flutter build windows --release`, zips the Release folder and uploads the **`STKPad++-PC-Windows`** artifact (with `SHA256SUMS.txt`). On a `v*` tag it also publishes the GitHub Release with the ZIP and checksum. It needs no local Visual Studio installation.

Linux/macOS runners are not committed; generate them locally with `flutter create --platforms=linux,macos --org az.edu.adnsu.stk.itclub --project-name stkpad .` and build as usual. On Windows/Linux the HTML preview uses the source-code fallback (no embedded WebView).

## Local distribution build (Android APK)

Prerequisites: Flutter stable, JDK 21, Android SDK (accepted licenses), `python3` (used by the manifest/compileSdk patch).

```bash
# from repository root
bash scripts/prepare_android.sh
bash scripts/build_apk.sh
```

`scripts/build_apk.sh` runs `flutter build apk --release`, creates `dist/` and copies:

```text
dist/STKPad++-release.apk
```

`dist/` is git-ignored. To distribute locally, share that APK (or attach it to a GitHub Release).

## Production signing (optional)

For a Play Store / production-signed build, generate a keystore outside the repository and configure `android/key.properties` after `scripts/prepare_android.sh` creates `android/`:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/absolute/path/to/upload-keystore.jks
```

Then add the signing config to `android/app/build.gradle.kts` (or `build.gradle` depending on the Flutter template version). Never commit `key.properties`, `*.jks` or passwords; they are already in `.gitignore`.

## Release checklist

- [ ] `pubspec.yaml` version/build number bumped (current: `1.2.0+3`)
- [ ] `AppBrand.appVersion` / `AppBrand.buildNumber` match
- [ ] `CHANGELOG.md` updated and tagged (e.g. `v1.1.0`)
- [ ] `THIRD_PARTY_NOTICES.md` matches `pubspec.lock` (rerun `flutter pub deps --no-dev --style=compact` if dependencies changed)
- [ ] `PRIVACY.md`, `SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `LICENSE` present and current (`test/release/release_docs_test.dart` enforces presence/version)
- [ ] `dart format --output=none --set-exit-if-changed lib` (or `flutter format`)
- [ ] `flutter analyze --no-pub` is clean
- [ ] `flutter test --no-pub` passes (310 unit + widget + release tests)
- [ ] CI workflows are green and `STKPad++-PC-Windows` / `STKPad++-Release-APK` artifacts download
- [ ] Tag pushed (`git tag v1.1.0 && git push origin v1.1.0`) so the **Releases** page shows `STKPad++-PC-Windows-v1.1.0.zip` + `SHA256SUMS.txt`
- [ ] PC (Windows): `flutter build windows --release` succeeds on a machine with the Visual Studio C++ workload; the `Release` folder is zipped and smoke-tested (launch, open file, edit, Save, Save as, Markdown preview, settings/locale switch, workspace explorer, drag & drop open, `--goto file:line:col`, window geometry restore, `scripts\install_windows.ps1` install/uninstall)
- [ ] Smoke-test on a physical Android device: launch, open file, edit, save, import/export, preview, settings/locale switch
- [ ] Android APK release published from the mobile repository (`stkitclub/stkpad-plus-plus-mobile`)

## Platform notes

- PC (Windows/Linux/macOS): files are opened with the native file dialog and saved in place via their absolute path; untitled tabs save into `Documents/STKPadWorkspace`, and “Save as” opens the native save dialog. Markdown preview is native; HTML preview falls back to source on Windows/Linux because `webview_flutter` has no implementation there. `Share.shareXFiles` fallback is only meaningful on platforms with share support (Android/iOS/macOS); on Windows the native save dialog is the primary path.
- Windows shell integration: Explorer drag & drop opens dropped files as tabs, `--goto file:line[:column]` jumps to a position on first launch, and the normal window size/position/maximized state is stored per user in `%LOCALAPPDATA%\STKPad++\window_state.txt`. Off-screen or too-small saved geometry is ignored.
- Android workspace path: prefers `/storage/emulated/0/Download/STKPadWorkspace`, automatically falls back to app documents if scoped storage blocks direct writes.
- Android file import/export uses the Storage Access Framework via `stkpad/platform`; other platforms use `file_picker`.
- No network permission or backend is required; the editor is offline-first. The Windows runner uses only local file/registry APIs from Flutter and its plugins; no telemetry or network calls are made by app code.
