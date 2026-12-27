# STKPad++ — PC buraxılışı (Windows · Linux · macOS)

**IT Club — ADNSU nəzdində Sənaye və Texnologiya Kolleci (STK, TGT STK)**
> *"Texnologiya hər kəs üçün!"*
>
> Chairman / Lead: **Cahandar Məcidli**

STKPad++ — Notepad++-dən ilhamlanan, offline işləyən, çoxdilli (AZ / TR / EN / RU) kod redaktoru və yüngül IDE-dir. Flutter ilə yazılıb. Bu repozitoriya (`stkitclub/stkpad-plus-plus`) proqramın əsas mənbəyidir: **PC (masaüstü)** versiyası üçün Windows runner, masaüstü fayl dialoqları və platforma fallback-ləri buradadır; Android buraxılışı (`stkpad-plus-plus-mobile`, 1.0.0) də eyni Dart kod bazasından qurulur.

Layihə artıq `stkpad-src.zip` daxilində deyil: bütün mənbə kodu birbaşa bu repozitoriyanın kökündədir (open-source layout).

## Xüsusiyyətlər

- **Çoxtablı redaktor**: tab yaratma, dəyişmə, pinləmə, sıralama, dublikat, ad dəyişmə, bağlama.
- **17 dil üçün sintaksis vurğulaması və yoxlama**: Python, JavaScript/TypeScript (JSX daxil), HTML, CSS, C/C++, Java, C#, PHP, SQL, JSON, XML, Markdown, YAML, Bash. Tokenizer açar sözləri, sətir/rəy comment-ləri, çoxsətirli/triple string-ləri, ədədləri (hex/bin/oct/float/suffix), tipo/funksiya adlarını, operator/punktuasiyanı, HTML/XML/JSX teq və atributlarını, entity-ləri, JSON/YAML açarlarını, CSS hex rənglərini və vahidlərini, Markdown başlıq/bold/link/sitat siyahılarını, Bash/PHP dəyişənlərini, preprocessor/include sətirlərini və decorator/annotation-ları ayrı-ayrı token kimi rəngləyir. Mötərizə uyğunluğu string/comment/regex daxilindəki mötərizələri saymır; diaqnostika uyğunsuz/qapanmamış mötərizə, qapanmamış string/block comment, HTML comment və Python girinti səhvlərini (gözlənilən blok, artıq girinti, uyğunsuz dedent) sətir/sütunla göstərir. 120 000 simvoldan uzun fayllarda vurğulama caret ətrafındakı sətirə uyğunlaşdırılmış pəncərədə davam edir.
- **Ağıllı redaktə**: avto-indent, bracket/quote auto-close, redaktə edilə bilən kod qatlaması (folding — sətrə klikləyəndə avtomatik açılır və kursor həmin sətrə qoyulur), sətir nömrələri, word-wrap, pinch-to-zoom (toxunma panellərdə).
- **Axtarış və dəyişdirmə**: Regex, böyük/kiçik hərfə həssaslıq, tam söz, bütün açıq tablarda axtarış, canlı highlight.
- **Fayl idarəsi (PC)**: `Fayl aç` masaüstü fayl dialoqu (`file_picker`) ilə orijinal faylı açır və tab onun **tam yolunu** (`filePath`) yadda saxlayır — fayl app qovluğuna kopyalanmır. `Save` dəyişiklikləri həmin faylın üzərinə yerində yazır. `Save as` sistemin “Farklı saxla” dialoqunu açır və seçilən yerə yazır. Başlıqsız tab üçün `Save` faylı `Documents/STKPadWorkspace` (workspace) qovluğuna yazır; mövcud faylın üzərinə yazmır. Workspace explorer, son fayllar və fayl statistikası işləyir.
- **Preview**: Markdown native render olunur (offline, split-view). HTML preview Android/iOS/macOS-da daxili WebView ilə canlı (JS console ilə) işləyir; **Windows və Linux-da** `webview_flutter` dəstəyi olmadığı üçün HTML preview tətbiqi çökmədən məlumat qeydi + sənədin mənbə kodu görünüşünə keçir (JS console gizlədilir).
- **Formatlaşdırma və yoxlama**: JSON pretty/minify/validate, HTML/XML format, SQL keyword format, bracket diagnostics + qapanmamış string/comment yoxlaması.
- **Developer tools**: Base64, URL encode/decode, SHA-256/SHA-1/MD5, hex color picker.
- **Diff**: iki açıq tab arasında LCS əsaslı sətir-sətir diff.
- **Temalar**: Dark, Light, AMOLED, Monokai, Dracula. Bütün komponent rəngləri `ColorScheme` və `AppThemeTokens` (`ThemeExtension`) vasitəsilə gəlir; ekranlarda hardcoded hex rəng yoxdur.
- **Lokalizasiya**: Azərbaycan, Türk, English, Русский (420 açar, tam parity).
- **Klaviatura və masaüstü (v1.1)**: `Ctrl+S`/`Ctrl+Shift+S`/`Ctrl+Alt+S`, `Ctrl+N`/`Ctrl+O`/`Ctrl+W`, `Ctrl+Tab`, `Ctrl+F`/`Ctrl+H`, `Ctrl+P`, `Ctrl+Z`/`Ctrl+Y`, `Ctrl+=`/`Ctrl+-`/`Ctrl+0`, `Ctrl+G`, `Ctrl+/`, `Alt+Z` və `F11` tam ekran; `F1` və ya menyudan “Klaviatura qısa yolları” dialoqu; bütün dialoq sahələrində `Enter` ilə təsdiq; tab və fayl siyahısında sağ klik menyusu; “Birlikdə aç” (Open with) üçün `HKCU` səviyyəsində avtomatik qeydiyyat və `scripts/register_windows_open_with.ps1`; “Open with” ilə açılan fayl artıq işləyən pəncərədə yeni tab kimi açılır (tək nüsxə + `WM_COPYDATA`).
- **Fərdi toolbar simvolları (v1.1)**: Developer toolbar-a öz simvolunuzu əlavə edin (simvol, ad/ipucu, kateqoriya, kursor mövqeyi — simvoldan sonra və ya cütün içində); fərdi simvollar `SharedPreferences`-də saxlanılır, sağ klik/uzun basma ilə silinir.
- **Animasiyalı təcrübə**: animasiyalı splash (loqo/ad/şüar/versiya + irəliləyiş), splash → redaktor keçidi, səhifə keçidləri (`PageTransitionsTheme`), tema dəyişikliyi animasiyası, tab və folding/edit keçidləri. `MediaQuery.disableAnimations` (hərəkəti azaltma) tam dəstəklənir. Hərəkət token-ları: `AppMotion`. Qeyd: Windows-da `MediaQuery.disableAnimations` üçün əlillik ayarı yoxdursa animasiyalar standart işləyir.
- **Session restore**: açıq tablar və redaktə parametrləri `SharedPreferences`-də saxlanılır.
- **Masaüstü inteqrasiyası (v1.3, PC)**: Explorer-dən pəncərəyə sürüşdürüb buraxılan (drag & drop) fayllar yeni tablarda açılır; `stkpad.exe --goto fayl:setir[:sutun]` əmri faylı açıb kursoru həmin mövqeyə qoyur; pəncərənin ölçüsü, mövqeyi və maksimallaşdırma vəziyyəti `%LOCALAPPDATA%\STKPad++\window_state.txt`-də yadda saxlanılır və növbəti işə salınmada bərpa olunur; `scripts/install_windows.ps1` istifadəçi səviyyəsində quraşdırma (Start menyu qısayolu + Open with qeydiyyatı) və `-Uninstall` dəstəkləyir.
- **Versiya**: `1.3.0+4` (splash, About və `pubspec.yaml`-da sinxron).

## Texnologiyalar

- Flutter (stable) + Material 3 (`material_ui` + `cupertino_ui` compatibility packages)
- `provider`, `shared_preferences`, `file_picker`, `path_provider`
- `flutter_markdown_plus` (maintained fork; əvəz edilmiş `flutter_markdown` əvəzinə), `webview_flutter`, `share_plus`, `crypto`
- Windows masaüstü runner: `windows/` (CMake + C++ host, `STKPad++` pəncərə adı, `assets/branding/stkpad_app_icon.png`-dən yaradılmış `app_icon.ico`, 1360×860 açılış ölçüsü)
- Platforma qabiliyyətləri: `lib/core/services/platform_capabilities.dart` (`PlatformCapabilities.supportsEmbeddedWebView`, `isDesktop`)
- Android native kanal (yalnız Android build üçün): `android_overlay/app/src/main/kotlin/.../MainActivity.kt` (`stkpad/platform` MethodChannel) — SAF sənəd əməliyyatları və yaddaş icazələri
- GitHub Actions ilə APK build + `flutter analyze` / `flutter test` gate (`.github/workflows/build-apk.yml`)

## Tələblər

- **Flutter stable** (lokal mühitdə test olunub: Flutter 3.50.4; kod `Color.withValues`, `Color.r/g/b`, `CardThemeData` kimi yeni API-lərdən istifadə edir, buna görə köhnə Flutter versiyaları ilə uyğun deyil).
- **Dart SDK 3.6+** (pubspec-dəki `>=3.3.0` məhdudiyyəti köhnədir; bax: [`docs/ANALYSIS.md`](docs/ANALYSIS.md)).
- **Windows build üçün**: Visual Studio (Community/Distribution) **“Desktop development with C++”** workload-u, Windows 10/11 SDK və CMake (VS ilə gəlir). Plugin simlinkləri üçün Windows **Developer Mode** aktiv olmalıdır, əks halda `flutter pub get`/build “Building with plugins requires symlink support” xətası verir.
- **Linux build üçün**: `clang`, `cmake`, `ninja-build`, `pkg-config`, GTK 3 development headers (`libgtk-3-dev`).
- **macOS build üçün**: Xcode (Full) və CocoaPods.
- Android build üçün **JDK 21** və **Android SDK** (yalnız Android hədəfi üçün).

## Test və analiz

```bash
flutter pub get
flutter analyze --no-pub   # No issues found!
flutter test --no-pub      # 310 test: unit + widget + PC/desktop + brend + release hüquqi yoxlamaları
```

Testlər `test/` qovluğundadır: `DevUtils`, `PathUtils`, `SearchReplacer`, `TextEncodingCodec`, formatter-lər (`JsonTools`, `MarkupFormatter`, `SqlFormatter`, `BracketDiagnostics`), sintaksis tokenizer/highlighter (`test/syntax/syntax_tokenizer_test.dart`), `EditorTab`, `line_diff`, `WorkspaceController`, `AppSettingsController`, SAF sənəd/icazə axını (`test/services/saf_document_test.dart`), PC platforma testləri (`test/platform/pc_platform_test.dart`: WebView dəstəyi matrisi, Windows/Linux HTML fallback-u, Markdown preview, masaüstü SafBridge fallback-i, `STKPad++` brend/repo yoxlaması, PC-də toxunmağa xas seçimlərin gizlədilməsi), lokalizasiya parity-si və tam tətbiq smoke widget testi. CI workflow-u (`build-apk.yml`) APK build-dən əvvəl `flutter analyze` və `flutter test` işlədir.

### Fayl açma/saxlama (PC / masaüstü)

- **Mövcud faylı açmaq**: `Fayl aç` (`importViaSaf`) masaüstüdə `FilePicker.pickFiles` ilə sistemin Open dialoqunu göstərir; seçilən faylın mütləq yolu `EditorTab.filePath`-ə yazılır və fayl yerində açılır.
- **Saxlama**: `Save` (`saveTab`) `filePath` olan tabı birbaşa həmin fayla yazır (encoding və sətir sonu qorunur). `Save as` (`exportViaSaf`) `FilePicker.saveFile` ilə sistemin Save dialoqunu açır, seçilən yerə yazır və tabı yeni fayla bağlayır.
- **Başlıqsız tab**: `Save` faylı `Documents/STKPadWorkspace` qovluğuna sanitizasiya olunmuş adla yazır (digər açıq tabların faylını əvəz etmir, ad toqquşmasında `_2`, `_3` əlavə edir).
- **Workspace**: `Documents/STKPadWorkspace` (Windows/Linux/macOS `Documents` qovluğu); workspace explorer fayl/klasör yaratma, ad dəyişmə, silmə və cari qovluqda açmağı dəstəkləyir. Path traversal qarşısı alınır.
- **İcazələr**: PC-də runtime storage icazəsi tələb olunmur; Android-ə xas “Yaddaşa giriş icazəsi” kartı PC build-də göstərilmir.
- **Drag & drop / Open-with**: Windows “Open with” faylı işləyən pəncərədə yeni tab kimi açır (`WM_COPYDATA`), digər yolla işləyən nüsxəni ön plana gətirir. Explorer-dən pəncərəyə sürüşdürülüb buraxılan fayllar (`WM_DROPFILES`) də yeni tablarda açılır; qovluqlar nəzərə alınmır.
- **CLI `--goto`**: `stkpad.exe --goto "C:\path\file.dart:42:5"` (və ya `--goto=...`) faylı açır və kursoru 1 əsaslı sətir/sütuna qoyur; sütun verilməsə 1 qəbul edilir, dəyərlər sənədin sərhədlərinə sıxılır. `--goto` ilk işə salınmada tətbiq olunur.
- **Pəncərə həndəsəsi**: pəncərə bağlananda (və ölçü/mövqeyi dəyişdikdən sonra) normal ölçü, mövqe və maksimallaşdırma vəziyyəti `%LOCALAPPDATA%\STKPad++\window_state.txt`-də saxlanılır; ekrandan kənarda qalmış köhnə geometriya bərpa olunmur, tam ekran rejimindən çıxanda əvvəlki vəziyyət qorunur.
- **Quraşdırma skripti**: `powershell -ExecutionPolicy Bypass -File scripts\install_windows.ps1` `Release` qovluğunu (və ya `STKPad++-PC-Windows-*.zip` arxivini) `%LOCALAPPDATA%\Programs\STKPad++`-a köçürür, Start menyusunda qısayol yaradır və Open with qeydiyyatını edir; `-Uninstall` ilə hər şey geri qaytarılır.

### Fayl açma/saxlama və icazə davranışı (Android)

- **Mövcud faylı açmaq** (`Fayl aç (sistem seçicisi)` / `Fayl aç`): `ACTION_OPEN_DOCUMENT` (`content://` URI) istifadə olunur; `takePersistableUriPermission` ilə icazə daimi saxlanılır. Tab `documentUri` saxlayır, **fayl app-in data qovluğuna kopyalanmır**. `Save` dəyişiklikləri həmin orijinal `content://` URI-yə yazır.
- **Yeni / adsız tab saxlanması**: `ACTION_CREATE_DOCUMENT` ilə istifadəçi özü yer və ad seçir; app öz qovluğuna avtomatik yazmır. `Fərqli saxla (sistem seçicisi)` yeni sənəd yaradır və tabı ona keçirir. Picker ləğv olunarsa tab dəyişməz qalır.
- **Direct workspace** (`Download/STKPadWorkspace`): yalnız əlavə icazə ilə birbaşa yazıla bilər. Android 6–10 üçün `READ/WRITE_EXTERNAL_STORAGE` runtime sorğusu, Android 11+ üçün `MANAGE_EXTERNAL_STORAGE` (“All files access”) ayar ekranı açılır. İcazə verilməsə belə SAF ilə işləmə davam edir.
- **UI**: ilk işə salınmada izahedici `Allow storage access?` dialoqu; `Settings → Yaddaşa giriş icazəsi` ekranında cari status, “İcazə ver” və “Vəziyyəti yenilə” düymələri; status `resumed` olduqda avtomatik yenilənir.
- **Session/rename**: `documentUri` sessiya JSON-da saxlanır və bərpa olunur; rename `DocumentsContract.renameDocument` ilə edilir (provider dəstəkləmirsə ad yalnız tabda dəyişir).

## Quraşdırma və işə salma (PC)

### 1. Repozitoriyanı klonla

```bash
git clone https://github.com/stkitclub/stkpad-plus-plus.git stkpad++
cd stkpad++
```

> Qeyd: repo — <https://github.com/stkitclub/stkpad-plus-plus>; mənbə kod `stkpad-plus-plus-mobile` (`v1.0.0`) buraxılışından götürülüb.

### 2. Asılılıqları hazırla

```bash
flutter config --enable-windows-desktop
flutter pub get
```

`flutter create` artıq bu repo-da bir dəfə işlədilib və `windows/` runner-i commit olunub. Yenidən generasiya lazım olsa:

```bash
flutter create --platforms=windows --org az.edu.adnsu.stk.itclub --project-name stkpad .
```

### 3. Windows build və işə salma

```bash
flutter run -d windows              # development
flutter build windows --release     # Release build
```

Release nəticəsi: `build\windows\x64\runner\Release\` qovluğu (içində `stkpad.exe`, `flutter_windows.dll`, `data\` və plugin DLL-ləri). **Paylaşarkən bütün `Release` qovluğunu** (və ya onun ZIP-ini) paylaşın, tək `.exe` faylını deyil. Qovluğu istənilən yerə köçürmək olar; installer (MSIX/MSI) bu buraxılışa daxil deyil.

### 3b. GitHub Actions ilə Windows PC build (Visual Studio olmadan)

`.github/workflows/build-windows.yml` workflow-u `windows-latest` runner-ində `flutter analyze`, `flutter test` və `flutter build windows --release` işlədir, `Release` qovluğunu ZIP-ə yığır və **`STKPad++-PC-Windows`** artifact-ı (plus `SHA256SUMS.txt`) kimi yükləyir. Push və ya **Actions → Build STKPad++ PC (Windows) → Run workflow** ilə işə salına bilər. `v*` teqi (məs. `v1.0.0`) push olunanda həmin workflow GitHub Release-i də yaradır: **Releases** səhifəsində `STKPad++-PC-Windows-v1.0.0.zip` + `SHA256SUMS.txt`.

### 4. Linux / macOS

```bash
flutter create --platforms=linux,macos --org az.edu.adnsu.stk.itclub --project-name stkpad .
flutter pub get
flutter build linux --release        # build/linux/x64/release/bundle/
flutter build macos --release        # build/macos/Build/Products/Release/stkpad.app
```

> Bu repoda yalnız `windows/` runner commit olunub; Linux/macOS runner-ləri yuxarıdakı `flutter create` ilə lokal yaradılır (`.gitignore`-dadır). Linux-da HTML preview da mənbə fallback-inə keçir; macOS-də həm WebView, həm də native file dialoqları işləyir.

### 5. APK / Android qeydi

Android build üçün `scripts/prepare_android.sh` və `scripts/build_apk.sh` (və `.github/workflows/build-apk.yml`) bu repoda da mövcuddur; `android/` qovluğu generasiya olunur və `.gitignore`-dadır. Bu repoda APK yalnız CI artifact-ı kimi qurulur; Android GitHub Release-ləri mobil repodan (`stkitclub/stkpad-plus-plus-mobile`) yayımlanır. Ətraflı: [`DISTRIBUTION.md`](DISTRIBUTION.md).

## Layihə strukturu

```text
.
├─ lib/
│  ├─ main.dart
│  ├─ core/
│  │  ├─ constants/      # brend, rənglər, versiya
│  │  ├─ diff/           # LCS sətir diff
│  │  ├─ encoding/       # UTF-8/16/32, ISO-8859-1, Win-1251/1254
│  │  ├─ formatters/     # JSON, HTML/XML, SQL, bracket diagnostics
│  │  ├─ l10n/           # JSON əsaslı lokalizasiya + settings controller
│  │  ├─ models/         # EditorTab, undo, folding, stat
│  │  ├─ services/       # WorkspaceController, SafBridge, PlatformCapabilities
│  │  ├─ snippets/       # dil template-ləri
│  │  ├─ syntax/         # dil qaydaları + highlighter
│  │  ├─ theme/          # 5 tema + syntax palette + keçid/hərəkət token-ları
│  │  └─ tools/          # Base64, URL, hash, hex rəng
│  └─ features/          # splash, editor, files, search, preview, diff, about, settings...
├─ assets/
│  ├─ branding/          # logo və ikonlar
│  └─ l10n/              # az, tr, en, ru JSON
├─ windows/              # masaüstü Windows runner (CMake, C++, ikon, tətbiq adı)
├─ android_overlay/      # adaptiv launcher ikonları + rənglər (Android)
├─ docs/
│  ├─ ANALYSIS.md        # tam analiz və bug hesabatı
│  └─ LOCALIZATION_QA.md
├─ scripts/
│  ├─ prepare_android.sh
│  └─ build_apk.sh
├─ test/                 # unit + widget smoke + PC platforma + release/leqal testləri
├─ .github/workflows/build-apk.yml   # Android APK CI artifact-ı
├─ .github/workflows/build-windows.yml # Windows PC build + GitHub Release (v* teqi)
├─ DISTRIBUTION.md
├─ CHANGELOG.md
├─ PRIVACY.md
├─ SECURITY.md
├─ CONTRIBUTING.md
├─ CODE_OF_CONDUCT.md
├─ THIRD_PARTY_NOTICES.md
├─ LICENSE
└─ pubspec.yaml
```

## Lokalizasiya

Bütün mətnlər `assets/l10n/{az,tr,en,ru}.json` fayllarındadır. Hazırda **420 açar** var və dörd dildə açar/placeholder parity tamdır (PC HTML fallback qeydi, klaviatura qısayolları, fərdi simvollar və Windows inteqrasiyası mətnləri də daxil). Terminologiya qərarları və QA qeydləri: [`docs/LOCALIZATION_QA.md`](docs/LOCALIZATION_QA.md).

## Keyfiyyət və məlum məhdudiyyətlər

Tam analiz, aşkar edilmiş problemlər və onların həlli [`docs/ANALYSIS.md`](docs/ANALYSIS.md) faylındadır. Əsas düzəlişlər:

- Sintaksis vurğulaması CSS `#hex`/`//`, C/C++ `#include` və Markdown `#` başlıqlarını düzgün ayırır; genişləndirilmiş tokenizer və yoxlama testləri `test/syntax/syntax_tokenizer_test.dart`-dədir.
- `DevUtils.toHexString` tam böyük hərfli `#RRGGBB` / `#RRGGBBAA` qaytarır; hex parse CSS `#RRGGBBAA` sırasını dəstəkləyir.
- Fayl açılışında CRLF/CR sətir sonları və UTF-8/UTF-16/UTF-32 BOM/encoding qorunur; saxlayarkən orijinal encoding və sətir sonu tətbiq olunur.
- Android "Open with" (VIEW) və "Share" (SEND/SEND_MULTIPLE) intent-ləri native `MainActivity` tərəfindən qəbul edilir, `stkpad/platform` kanalı ilə Dart-a ötürülür və fayl/mətn yeni və ya mövcud tab kimi açılır (soyuq start, resume və işləyən app zamanı).
- Path traversal qarşısı alınır: tab adları/fayl adları sanitizasiya olunur, workspace daxilində qalma yoxlanılır, mövcud fayl üzərinə yazılmır.
- Undo/redo, save baseline (dirty tracking), toplu bağlama təsdiqi, sessiya debounce-u və aktiv tabın qorunması düzəldilib.
- Command palette format əmrləri yalnız uyğun dil üçün göstərilir; regex replace capture group və zero-width match-ləri təhlükəsiz emal edir.
- Bütün async UI əməliyyatlarında `mounted` yoxlaması və xəta mesajları var; HTML preview canlı yenilənir və JS konsol logları məhdudlaşdırılıb.
- Orijinal fayl yerində redaktə: Android SAF `content://` URI-ləri persistable icazə ilə saxlanılır, `Save` orijinal fayla yazır (app data qovluğuna kopya yoxdur); PC-də fayl `filePath` ilə yerində açılır və yerində saxlanılır.
- PC uyğunlaşdırması: `PlatformCapabilities` ilə WebView dəstəyi yoxlanılır, Windows/Linux-da HTML preview mənbə fallback-i göstərir; `Settings`-də Android-ə xas icazə kartı gizlədilir və təkrar kart düzəldilib; Windows runner `STKPad++` adı, brend ikonu və 1360×860 ölçüsü ilə hazırlanıb; `.gitignore`-dan `/windows/` çıxarılıb.
- Brendinq və PC mətnləri: tətbiq adı 4 dildə `STKPad++`-dır, “Mobile”/“mobil” mətnləri PC-yə uyğun təsvirlərlə əvəzlənib; Dart paketi `stkpad`, Windows icra faylı `stkpad.exe` (CMake, `Runner.rc`, `AppBrand.repoName = 'stkpad-plus-plus'`); Settings-də toxunmağa xas pinch-zoom və titrəmə seçimləri PC-də gizlədilir.
- Windows release: `v*` teqi push olunanda `.github/workflows/build-windows.yml` GitHub Release yaradır (`STKPad++-PC-Windows-<teq>.zip` + `SHA256SUMS.txt`); APK release-i isə mobil repodan yayımlanır.
- `flutter analyze`: 0 issue; `flutter test`: 310 test keçir.

Hələ də yalnız real mühitdə yoxlanıla bilən sahələr:

- **Windows build (`flutter build windows --release`)** bu mühitdə (Visual Studio C++ workload / Windows SDK olmadığı üçün) işlədilə bilmədi; `windows/` runner və CMake faylları commit olunub, Dart tərəfi `flutter analyze` və 310 testlə yoxlanılıb. Build üçün yuxarıdakı “Tələblər”ə baxın.
- **APK build, native SAF/platform kanalı və intent handler, WebView, pinch-zoom, share** bu mühitdə (JDK/Android SDK/cihaz olmadığı üçün) kompilyasiya/real cihazda yoxlanılmayıb; Dart tərəfi fake körpü ilə unit/widget testlərlə əhatə olunub, CI workflow APK-nı build edir.
- **HTML preview**: Windows/Linux-da canlı render və JS console yoxdur (mənbə görünüşü); real brauzer mühiti tələb olunur.
- **Sintaksis yoxlaması tam parser deyil**: mötərizə/string/comment/regex balansı və Python girintisi yoxlanır, lakin dilin tam qrammatik/semantik analizi (tip yoxlaması, JS ASI və s.) əhatə olunmur.

## Töhfə

1. Issue açın və ya mövcud issue-nu götürün.
2. Branch yaradın: `git checkout -b fix/qisa-ad`.
3. Dəyişiklikləri kiçik və fokuslu saxlayın; `flutter analyze` və mümkünsə `flutter test` işlədin.
4. Pull request açın və dəyişikliyin nəyi həll etdiyini qısaca yazın.

## Lisenziya və hüquqi sənədlər

Bu layihə **MIT License** altında açıq mənbə olaraq yayımlanır. Ətraflı:
[`LICENSE`](LICENSE).

Yayımdan əvvəl və açıq paylaşım üçün vacib sənədlər:

- [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) — bütün runtime və test
  asılılıqlarının versiyaları, lisenziyaları və müəllif hüquqları; MIT/BSD
  mətnləri, Apache-2.0/MPL-2.0 istinadları, Flutter `NOTICES` qeydi.
- [`PRIVACY.md`](PRIVACY.md) — məxfilik siyasəti: heç bir məlumat toplanmır,
  `INTERNET` icazəsi yoxdur, telemetriya/analitika/reklam yoxdur; bütün
  fayllar və parametrlər yalnız cihazda qalır.
- [`SECURITY.md`](SECURITY.md) — zəifliklərin gizli bildirilməsi və təhlükə
  modeli.
- [`CONTRIBUTING.md`](CONTRIBUTING.md) və
  [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) — töhfə qaydaları və davranış
  kodeksi.
- [`CHANGELOG.md`](CHANGELOG.md) — 1.1.0 və 1.0.0 buraxılış qeydləri.
- [`DISTRIBUTION.md`](DISTRIBUTION.md) — yayım modeli, PC və APK build, release
  checklist-i.

**Brend və əmtəə nişanı qeydi:** **STKPad++** adı, loqosu/ikonu və
*"Texnologiya hər kəs üçün!"* şüarı **IT Club STK (ADNSU nəzdində Sənaye və
Texnologiya Kolleci)**-nə məxsusdur; MIT lisenziyası mənbə kodunu əhatə edir,
klub adı/loqosundan təsdiq təəssüratı yaradan istifadə hüququ vermir.
**Notepad++** öz sahibinin (Don Ho) əmtəə nişanıdır; STKPad++
Notepad++-dan ilhamlanmış müstəqil layihədir, onunla əlaqəli deyil və
Notepad++ kodu/binarlarını ehtiva etmir.

Açıq mənbə lisenziyaları tətbiqin içində də mövcuddur: **About → Açıq mənbə
lisenziyaları** (`showLicensePage`).

İcma və hüquqi sənədlər, eləcə də versiya/leqal yoxlamaları `test/release/`
altındakı avtomatik testlərlə qorunur.

---

**STKPad++** — IT Club STK üçün hazırlanmışdır. *Texnologiya hər kəs üçün!*
