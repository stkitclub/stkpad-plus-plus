# Changelog — STKPad++

Bütün əhəmiyyətli dəyişikliklər bu faylda qeyd olunur. Format
[Keep a Changelog](https://keepachangelog.com/) prinsipinə əsaslanır, versiya
nömrəsi [Semantic Versioning](https://semver.org/) izləyir.

## [1.3.0] — 2026-12-27

Windows PC buraxılışı 1.3.0: sətir əməliyyatları, axtarış və parametrlər, bərpa/konflikt qoruması, geniş ekran düzümü və masaüstü inteqrasiyası.

- Versiya `1.3.0+4` (`pubspec.yaml`, `AppBrand.appVersion`, `AppBrand.buildNumber`); `CHANGELOG.md` `[1.3.0]` və sənədlər sinxron.
- **Sətir əməliyyatları, bookmark və outline (A2)**: `EditorTab` / paylaşılan `EditingOps` səviyyəsində sətir duplikasiyası, silmə, yuxarı/aşağı köçürmə, sıralama, təkrar sətirlərin silinməsi, trim və böyük/kiçik hərf çevirmə; bookmark API-si, növbəti/əvvəlki bookmark və klaviatura qısayolları; lokallaşdırılmış Outline paneli (simvol siyahısı) və status sətrində bookmark pill-i; `stkpad_core` üçün property əsaslı testlər.
- **Axtarış və dəyişdirmə (A3)**: seçim daxilində axtarış (`inSelection`), yanlış regex üçün canlı xəta önizləməsi (`regexError`), qovluq üzrə axtarış (`FolderSearch`), nəticə sayları, sıfır uyğunluq və seçim mesajları; bütün yeni mətnlər 4 dildə.
- **Formatlaşdırma və parametrlər (A4)**: saxlayarkən formatlaşdırma (`formatOnSave`) və yeni fayllar üçün standart sətir sonluğu / kodlaşdırma seçimləri (`defaultLineEnding`, `defaultEncoding`); Settings-də idarəetmə və `WorkspaceController` I/O axınında tətbiq.
- **Bərpa və fayl qoruması (B)**: yarımçıq sessiyadan yadda saxlanmamış qaralamaların bərpası (`stkpad_recovery_drafts`, `restoreRecoveryDrafts`, `discardRecoveryDrafts`) və açılışda bərpa/imtina dialoqu; xarici fayl dəyişikliklərinin aşkarlanması (`checkExternalConflict`, `reloadTabFromDisk`) və **Overwrite / Reload from disk / Cancel** dialoqu; atomik `.tmp` + rename yazma və istəyə bağlı `.bak` ehtiyat nüsxəsi (`backupOnSave`).
- **UI düzüm matrisi (D+E)**: 4 dil × 3 ekran ölçüsü (`360x800`, `800x1280`, `1280x800`) × 3 mətn miqyası (`1.0`, `1.5`, `2.0`) üçün redaktor, açılan menyu və dar ekranda Settings səhifəsi üçün overflow testləri; dar AppBar başlığında daşmanın düzəldilməsi; l10n parity testlərinə UTF-8/BOM-suz JSON və dörd dil faylının mövcudluğu yoxlamaları; `docs/LOCALIZATION_QA.md`-də matris örtüyü.
- **Masaüstü inteqrasiyası (F)**: Explorer-dən pəncərəyə sürüşdürüb buraxılan faylların (`WM_DROPFILES`) yeni tablarda açılması; `stkpad.exe --goto fayl:sətir[:sütun]` və `--goto=...` CLI əmri (`jumpToLine`, 1 əsaslı sətir/sütun, sərhədə sıxma); pəncərə ölçüsü/mövqeyi/maksimallaşdırma vəziyyətinin `%LOCALAPPDATA%\STKPad++\window_state.txt`-də saxlanılıb bərpası; `scripts/install_windows.ps1` ilə istifadəçi səviyyəsində quraşdırma, Start menyu qısayolu, Open-with qeydiyyatı və `-Uninstall`.
- **Lokalizasiya**: 4 dildə (`az`, `tr`, `en`, `ru`) 420 açar, tam parity və placeholder uyğunluğu.
- **Testlər**: 310 test — yeni editing ops property testləri, axtarış/qovluq axtarışı, parametrlər, bərpa/konflikt, `--goto`/CLI, responsive-locale matrisi, Windows qablaşdırma və release sənəd yoxlamaları.

## [1.2.0] — 2026-12-26

Windows PC buraxılışı 1.2.0: canlı sintaksis diaqnostikası, Problems paneli, paylaşılan `stkpad_core` və lint/dil düzəlişləri.

- Versiya `1.2.0+3` (`pubspec.yaml`, `AppBrand.appVersion`, `AppBrand.buildNumber`); `CHANGELOG.md` `[1.2.0]` və sənədlər sinxron.
- **Paylaşılan `stkpad_core` paketi**: sintaksis tokenizer/language spec, formatter-lər, encoding, diff, tools və yeni diaqnostika engine-i PC və Mobile arasında ortaq saf Dart paketi kimi `packages/stkpad_core`-a çıxarıldı; tətbiqdəki fayllar nazik wrapper-lərə çevrildi. `xml 7.2.0` və `yaml 3.1.4` yalnız diaqnostika skanerləri üçün istifadə olunur.
- **Canlı diaqnostika**: JSON, YAML, XML, HTML, JS/TS, Python, C/C++/C#/Java/PHP, CSS və SQL üçün ayrı-ayrı skanerlər; xətalar və xəbərdarlıqlar `severity`, `ruleId`, sətir/sütun, lokallaşdırılmış mesaj və mümkün olduqda quick fix ilə göstərilir. 120 000 simvoldan uzun fayllar fon isolate-də yoxlanılır; yazarkən köhnə markerlər dərhal silinir, 250 ms debounce və köhnəlmiş nəticələrin ləğvi var.
- **Problems paneli və status sətri**: status sətrində `3 error · 1 warning` sayları, massivdə `Checking…`; panelə toxunmaq və ya menyudan **Problems** seçmək siyahını açır. Elementə toxunmaq kursoru ora aparır, **Fix** düyməsi düzəlişi tətbiq edir (undo ilə geri qaytarıla bilər). `F8` / `Shift+F8` problemlər arasında keçir, `Ctrl+P` command palette-də **Problems** əmri var.
- **Lint parametri**: **Settings → Live syntax checking** (`stkpad_lint_enabled`, default aktiv) canlı yoxlamanı söndürür/açır.
- **Sintaksis rəngləmə düzəlişləri**: JSON yalnız ikiqat dırnaqlı stringləri tanıyır, CSS `#footer` operator+type kimi rənglənir, C-family preprocessor şərtləri, C# verbatim/interpolated/raw stringləri, C++ raw stringləri, Java/C# text block-ları, PHP `<?php` adaları, Python üçqat stringləri və s. düzgün tokenləşdirilir.
- **Lokalizasiya**: 4 dildə (`az`, `tr`, `en`, `ru`) 383 açar, tam parity və placeholder uyğunluğu; diaqnostika mesajları, panel, parametrlər və klaviatura qısayolları tərcümə olunub.
- **Testlər**: 218 test — 67 `stkpad_core` diaqnostika testi (fuzz, 10 MB fayl, 100k mötərizə, BOM/CRLF), yeni tokenizer rəngləmə testləri, diaqnostika UI/panel/quick-fix/F8 testləri və lint parametri testi.

## [1.1.0] — 2026-12-25

Windows PC buraxılışı 1.1.0: masaüstü inteqrasiyası, klaviatura qısayolları və
fərdi toolbar simvolları.

- Versiya `1.1.0+2` (`pubspec.yaml`, `AppBrand.appVersion`,
  `AppBrand.buildNumber`); `CHANGELOG.md` `[1.1.0]` və sənədlər sinxron.
- **Windows "Open with" və fayl ötürülməsi (2.1.1–2.1.2)**: `windows/runner/main.cpp`
  əmr sətri arqumentlərini (`CommandLineToArgvW`) fayl kimi qəbul edir; tək nüsxə
  mutex-i və `WM_COPYDATA` ilə ikinci çağırış faylı artıq işləyən pəncərəyə ötürür.
  `flutter_window.cpp`-də `stkpad/platform` MethodChannel (`takePendingFiles`,
  `openFiles`, `setFullscreen`, `toggleFullscreen`, `isFullscreen`, `focusWindow`,
  `fullscreenChanged`) əlavə olunub. Dart tərəfdə `DesktopBridge` (kanal olmayan
  platformalarda təhlükəsiz fallback), `main(List<String> args)` ilə başlanğıc
  fayllarının açılması və `WorkspaceController.openLocalFiles`/`removeRecent`.
  Yeni `WindowsFileAssociation` `HKCU\Software\Classes` + `RegisteredApplications`
  altında istifadəçi səviyyəsində qeydiyyat yaradır (admin tələb etmir), Settings-də
  “Windows integration” kartı və `scripts/register_windows_open_with.ps1`
  (`-Unregister` dəstəyi ilə) əlavə edilib.
- **Tam ekran (2.1.4)**: native `SetWindowLongPtr`/`SetWindowPos`/`MonitorFromWindow`
  ilə çərçivəsiz tam ekran və `WINDOWPLACEMENT` ilə əvvəlki ölçünün bərpası; `F11`,
  `Esc`, AppBar düyməsi, menyu və command palette əmri; tətbiq `fullscreenChanged`
  hadisəsi ilə sinxronlaşır.
- **Klaviatura qısayolları (1.3)**: `CallbackShortcuts` ilə `Ctrl+S`,
  `Ctrl+Shift+S`, `Ctrl+Alt+S`, `Ctrl+N`, `Ctrl+Shift+N`, `Ctrl+O`, `Ctrl+W`,
  `Ctrl+Tab`/`Ctrl+Shift+Tab`, `Ctrl+F`/`Ctrl+H`, `Ctrl+P`/`Ctrl+Shift+P`,
  `Ctrl+Z`/`Ctrl+Y`, `Ctrl+=`/`Ctrl+-`/`Ctrl+0`, `Ctrl+G`, `Ctrl+/`, `Alt+Z`,
  `F11`, `F1`; “Keyboard shortcuts” dialoqu (4 dildə) və command palette-də yuxarı/aşağı
  oxlarla seçim + `Enter` ilə işə salma.
- **Enter ilə təsdiq (1.1)**: fayl/qlobal ad dialoqları, tab adının dəyişdirilməsi,
  sətirə keçid, axtar/dəyişdir sahələri və fərdi simvol dialoqu `Enter` ilə təsdiqlənir.
- **Sağ klik (1.2)**: tab başlığında sağ klik tab menyusunu açır; fayl explorer-də
  fayl/qovluq və son fayllar üçün sağ klik kontekst menyusu (aç, adını dəyiş, sil /
  siyahıdan çıxar) əlavə edilib.
- **Fərdi toolbar simvolları (2.1.5)**: yeni `ToolbarCustomSymbol` modeli (simvol, ad,
  kateqoriya, kursor mövqeyi), `AppSettingsController`-də
  `stkpad_custom_toolbar_symbols` JSON prefs siyahısı, “Add custom symbol” dialoqu,
  `DevToolbar`-da fərdi çip/ipucu və sağ klik/uzun basma ilə silinmə.
- **UI təmizliyi (2.1.3)**: AppBar-da loqo plitəsi, aktiv tab adı və geniş ekran
  düzeni; status barında `ColorScheme`/`AppThemeTokens` əsaslı pill-şəkilli klikləyən
  göstəricilər (Ln/Col, read-only, highlight, diaqnostika, sətir sonu, encoding, dil).
- **L10n**: 4 dildə (`az/tr/en/ru`) yeni açarlar — cəmi **323 açar**, tam parity;
  `docs/LOCALIZATION_QA.md` yenilənib.
- **Testlər**: yeni `test/platform/v11_windows_features_test.dart` (DesktopBridge,
  WindowsFileAssociation komandaları, PowerShell skripti, custom symbol modeli və
  prefs persistence, native runner yoxlamaları) — cəmi **203 test**; `flutter analyze`
  təmizdir.

## [Unreleased] — PC (Windows / Linux / macOS) buraxılışı

- `stkpad++` qovluğunda PC versiyası: `windows/` runner commit olunub (`STKPad++`
  pəncərə adı, brend ikonu, 1360×860 ölçü, `Runner.rc` məhsul məlumatı).
- `lib/core/services/platform_capabilities.dart`: `PlatformCapabilities`
  (`supportsEmbeddedWebView`, `isDesktop`) ilə platforma qabiliyyətləri.
- HTML preview Windows/Linux-da çökmür: məlumat qeydi + mənbə kodu fallback-i,
  JS console yalnız WebView olan platformalarda; yeni `preview.htmlFallbackNotice`
  açarı 4 dildə (cəmi **277 açar**).
- Desktop workspace: `Documents/STKPadWorkspace`; Android-ə xas icazə kartı PC-də
  gizlədilir, Settings-də təkrar icazə kartı silinib.
- Yeni açar: `test/platform/pc_platform_test.dart` (WebView matrisi, Windows/Linux
  HTML fallback, Markdown preview, SafBridge desktop fallback) — cəmi **190 test**.
- Brendinq təmizləndi: tətbiq adı 4 dildə `STKPad++`, "Mobile"/"mobil" mətnləri
  PC-yə uyğun təsvirlərlə əvəzləndi (`app.name`, `app.tagline`,
  `home.welcome*`, `about.description`, snippet və qarşılama tabı).
- Dart paketi `stkpad_mobile` → `stkpad`, Windows exe `stkpad.exe`, CMake
  `project(stkpad)`/`Runner.rc` məhsul məlumatı yeniləndi; GitHub repo adı
  `stkpad-plus-plus`.
- Settings-də toxunmağa xas pinch-zoom və titrəmə seçimləri PC-də gizlədilir;
  brend/PC yoxlama testləri ilə birlikdə cəmi **194 test**.
- Windows release: `v*` teqi push olunanda `.github/workflows/build-windows.yml`
  GitHub Release yaradır (`STKPad++-PC-Windows-<teq>.zip` + `SHA256SUMS.txt`,
  başlıq `STKPad++ <versiya> (Windows PC)`); `.github/workflows/build-apk.yml`
  bu repoda yalnız CI artifact-ı qurur, APK release-i mobil repodan yayımlanır;
  workflow yoxlama testi ilə cəmi **195 test**.
- Sənədlər: `README.md` və `DISTRIBUTION.md` PC build təlimatları ilə yeniləndi
  (Visual Studio C++ workload, Developer Mode, `flutter build windows --release`).

## [1.0.0] — 2026-12-25

İlk stabil açıq mənbə buraxılışı — GitHub Releases vasitəsilə APK olaraq
yayımlanır.

- Versiya `1.0.0+1` (`pubspec.yaml`, `AppBrand.appVersion`,
  `AppBrand.buildNumber`).
- Animasiyalı splash və keçidlər, offline redaktor, 17 dil, 4 dilli interfeys,
  SAF ilə yerində redaktə, Open-With/Share, UTF-32, folding və böyük fayl
  vurğulaması 0.7.1-dəki bütün düzəlişlərlə birlikdə.
- Hüquqi paket tamdır: MIT `LICENSE`, `THIRD_PARTY_NOTICES.md`, `PRIVACY.md`,
  `SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`; tətbiqdə açıq mənbə
  lisenziyaları ekranı.
- GitHub Actions: `v*` teqi push olunanda APK build edilir, SHA-256 yoxlama
  faylı ilə birlikdə GitHub Release-ə əlavə olunur.

## [0.7.1] — 2026-12-25

İlk açıq mənbə, yayıma hazır buraxılış.

### Added

- **Animasiyalı açılış (splash) ekranı**: loqo, ad, şüar və versiyanın
  ölçü/fade/slide animasiyası, deterministik irəliləyiş göstəricisi; splash
  bitdikdə redaktora `AnimatedSwitcher` (fade + scale) keçidi. Geri düyməsi
  splash-ə qayıtmır.
- **Keçid animasiyaları**: bütün platformalarda vahid
  `AppPageTransitionsBuilder` (fade + slide + scale), tema dəyişikliyi üçün
  `themeAnimationDuration` / `themeAnimationCurve`, tab keçidi və
  folding/edit rejimi üçün `AnimatedSwitcher`/`AnimatedContainer`.
- **Hərəkəti azaltma dəstəyi**: `MediaQuery.disableAnimations` aktiv olduqda
  splash birbaşa redaktora keçir, route keçidləri animasiyasız olur.
- `AppMotion` hərəkət token-ları və `AppProgressBar` ortaq komponenti
  (`lib/core/theme/app_page_transitions.dart`).
- **Hüquqi və icma sənədləri**: `PRIVACY.md`, `THIRD_PARTY_NOTICES.md`,
  `SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, bu `CHANGELOG.md`.
- About ekranında **Açıq mənbə lisenziyaları** (`showLicensePage`) sətri və
  MIT lisenziya qeydi; 4 dildə `about.viewLicenses` açarı (cəmi **276 açar**).
- Release testləri: animasiya/splash/reduced-motion widget testləri, versiya
  uyğunluğu (pubspec ↔ `AppBrand`) və leqal sənədlərin yoxlanması.

### Changed

- Versiya `0.4.0+4` → **`0.7.1+7`** (`pubspec.yaml` və `AppBrand.appVersion` /
  `AppBrand.buildNumber`).
- Bütün rənglər tema/token-lərdən (`ColorScheme`, `AppThemeTokens`).
- Sənədləşmə yeniləndi: `README.md`, `DISTRIBUTION.md`, `docs/ANALYSIS.md`,
  `docs/LOCALIZATION_QA.md` (185 test, 276 açar).

### Fixed (əvvəlki 0.4.0-dan bəri)

- **Android Open-With / Share**: `ACTION_VIEW`, `ACTION_SEND` və
  `ACTION_SEND_MULTIPLE` intent-ləri native `MainActivity` tərəfindən qəbul
  edilir, `stkpad/platform` kanalı ilə Dart-a ötürülür və fayl/mətn tab kimi
  açılır (soyuq start, resume, işlək app).
- **SAF ilə yerində redaktə**: fayl app data qovluğuna kopyalanmır; `Save`
  orijinal `content://` URI-yə yazır, persistable icazə saxlanılır.
- **İcazə axını**: ilk açılış dialoqu və Settings-də yaddaşa giriş icazəsi
  ekranı; Android 6–10 runtime icazə, Android 11+ "All files access";
  imtina halında SAF işləməyə davam edir.
- **Redaktə edilə bilən folding**: sətrə/başlığa toxunanda avtomatik açılır,
  kursor sətrə qoyulur; klaviatura paneli folding-də də görünür.
- **UTF-32 LE/BE** encoding aşkarlanması, BOM-suz heuristika və encode/decode;
  4 dildə `encodings.utf32le` / `encodings.utf32be`.
- **Diaqnostika**: JS/TS regex literal-ları mötərizə balansından çıxarılır;
  Python girinti səhvləri (gözlənilən blok, artıq girinti, uyğunsuz dedent)
  aşkarlanır.
- **Böyük fayllar**: 120 000+ simvollu sənədlərdə vurğulama caret ətrafındakı
  pəncərədə davam edir, yerdə qalanı düz mətn kimi göstərilir.
- Syntax highlighting, tokenizer, formatter, diff, search/replace, preview,
  developer tools və undo/redo üzrə əvvəlki buraxılışda aşkarlanmış xətalar
  (ətraflı: `docs/ANALYSIS.md`).

## [0.4.0]

- İlkin daxili buraxılış: çoxtablı redaktor, 17 dil üçün sintaksis
  vurğulaması, temalar, 4 dilli lokalizasiya, formatlaşdırma alətləri,
  preview, diff, developer tools, SAF və intent dəstəyi.
