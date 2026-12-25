import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart'
    show SynchronousFuture, TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stkpad_mobile/core/l10n/app_localizations.dart';
import 'package:stkpad_mobile/core/models/editor_tab.dart';
import 'package:stkpad_mobile/core/services/platform_capabilities.dart';
import 'package:stkpad_mobile/core/services/saf_bridge.dart';
import 'package:stkpad_mobile/core/syntax/language_spec.dart';
import 'package:stkpad_mobile/features/preview/preview_screen.dart';

/// Loads English strings synchronously from disk so widget tests settle
/// deterministically without waiting on asynchronous asset bundle I/O.
class _SyncL10nDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _SyncL10nDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en';

  @override
  Future<AppLocalizations> load(Locale locale) {
    final decoded = json.decode(
      File('assets/l10n/en.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final flat = <String, String>{};
    void flatten(Map<String, dynamic> source, String prefix) {
      source.forEach((key, value) {
        final path = prefix.isEmpty ? key : '$prefix.$key';
        if (value is Map<String, dynamic>) {
          flatten(value, path);
        } else {
          flat[path] = value.toString();
        }
      });
    }

    flatten(decoded, '');
    return SynchronousFuture(AppLocalizations(locale, flat, flat));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      _SyncL10nDelegate(),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  group('PlatformCapabilities', () {
    test('embedded WebView is limited to Android, iOS and macOS', () {
      const supported = [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ];
      const unsupported = [
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ];
      for (final platform in supported) {
        debugDefaultTargetPlatformOverride = platform;
        expect(PlatformCapabilities.supportsEmbeddedWebView, isTrue,
            reason: platform.name);
        expect(PlatformCapabilities.isDesktop,
            platform == TargetPlatform.macOS,
            reason: platform.name);
      }
      for (final platform in unsupported) {
        debugDefaultTargetPlatformOverride = platform;
        expect(PlatformCapabilities.supportsEmbeddedWebView, isFalse,
            reason: platform.name);
        expect(PlatformCapabilities.isDesktop,
            platform == TargetPlatform.windows ||
                platform == TargetPlatform.linux,
            reason: platform.name);
      }
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('Desktop (non-Android) behaviour', () {
    test('SAF bridge reports no Android document or permission support',
        () async {
      const bridge = SafBridge();
      expect(bridge.supportsDocuments, isFalse);
      expect(bridge.supportsStoragePermissions, isFalse);
      // Missing plugin channel on desktop must degrade to safe defaults.
      expect((await bridge.storageStatus()).isGranted, isTrue);
      expect(await bridge.consumeIncomingDocuments(), isEmpty);
    });

    testWidgets('HTML preview falls back to source on Windows without a WebView',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;

      final tab = EditorTab(
        id: 'pc-html',
        title: 'page.html',
        initialContent: '<html><body><h1>STKPad++ PC</h1></body></html>',
        language: CodeLanguage.html,
      );
      addTearDown(tab.dispose);

      await tester.pumpWidget(_wrap(PreviewScreen(tab: tab)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.textContaining('Embedded HTML preview is not available'),
        findsOneWidget,
      );
      expect(find.textContaining('<h1>STKPad++ PC</h1>'), findsOneWidget);
      // The JS console only exists when a live WebView is available.
      expect(find.byIcon(Icons.terminal_rounded), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('HTML preview fallback also applies on Linux', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;

      final tab = EditorTab(
        id: 'pc-html-linux',
        title: 'index.html',
        initialContent: '<p>Linux desktop</p>',
        language: CodeLanguage.html,
      );
      addTearDown(tab.dispose);

      await tester.pumpWidget(_wrap(PreviewScreen(tab: tab)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(SelectableText), findsOneWidget);
      expect(find.textContaining('<p>Linux desktop</p>'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('Markdown preview still renders natively on Windows',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;

      final tab = EditorTab(
        id: 'pc-md',
        title: 'notes.md',
        initialContent: '# Desktop heading\n\nSome **bold** text.',
        language: CodeLanguage.markdown,
      );
      addTearDown(tab.dispose);

      await tester.pumpWidget(_wrap(PreviewScreen(tab: tab)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final markdown = tester.widget<Markdown>(find.byType(Markdown));
      expect(markdown.data, contains('Desktop heading'));
      expect(markdown.selectable, isTrue);
      debugDefaultTargetPlatformOverride = null;
    });
  });
}
