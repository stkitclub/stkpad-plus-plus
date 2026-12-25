# Changelog — STKPad++

Bütün əhəmiyyətli dəyişikliklər bu faylda qeyd olunur. Format
[Keep a Changelog](https://keepachangelog.com/) prinsipinə əsaslanır, versiya
nömrəsi [Semantic Versioning](https://semver.org/) izləyir.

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
