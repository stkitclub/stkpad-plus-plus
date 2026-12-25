import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stkpad/core/l10n/app_settings_controller.dart';
import 'package:stkpad/core/models/toolbar_custom_symbol.dart';
import 'package:stkpad/core/services/desktop_bridge.dart';
import 'package:stkpad/core/services/windows_file_association.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DesktopBridge', () {
    test('existingFilesFromArgs keeps existing files and ignores flags', () {
      final dir = Directory.systemTemp.createTempSync('stkpad_bridge_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}${Platform.pathSeparator}hello.dart')
        ..writeAsStringSync('void main() {}');
      final files = DesktopBridge.existingFilesFromArgs([
        '--enable-dart-profiling',
        '-v',
        dir.path,
        '${dir.path}${Platform.pathSeparator}missing.txt',
        file.path,
        '  ${file.path}  ',
      ]);
      expect(files, [file.path, file.path]);
    });

    test('setFullscreen degrades to the cached state without a plugin', () async {
      DesktopBridge.fullscreen.value = false;
      final result = await DesktopBridge.setFullscreen(true);
      // No native channel in unit tests: the call must not throw and returns
      // the last known state.
      expect(result, isFalse);
      expect(DesktopBridge.fullscreen.value, isFalse);
    });
  });

  group('WindowsFileAssociation', () {
    final commands = WindowsFileAssociation.buildRegistrationCommands(
      r'C:\Apps\STKPad++\stkpad.exe',
    );

    String joined(List<String> args) => args.join(' ');

    test('registers the application, ProgID, OpenWithProgids and capabilities', () {
      final all = commands.map(joined).toList();
      expect(
        all.any((c) =>
            c.contains(r'Applications\stkpad.exe') &&
            c.contains('FriendlyAppName') &&
            c.contains('STKPad++')),
        isTrue,
      );
      expect(
        all.any((c) =>
            c.contains(r'Applications\stkpad.exe\shell\open\command') &&
            c.contains(r'"C:\Apps\STKPad++\stkpad.exe" "%1"')),
        isTrue,
      );
      expect(
        all.any((c) =>
            c.contains(r'HKCU\Software\Classes\STKPad++.File') &&
            c.contains('shell\\open\\command')),
        isTrue,
      );
      expect(
        all.any((c) =>
            c.contains(r'.dart\OpenWithProgids') &&
            c.contains('STKPad++.File')),
        isTrue,
      );
      expect(
        all.any((c) =>
            c.contains(r'RegisteredApplications') &&
            c.contains(r'Software\STKPad++\Capabilities')),
        isTrue,
      );
      expect(
        all.any((c) =>
            c.contains(r'Capabilities\FileAssociations') &&
            c.contains('.py') &&
            c.contains('STKPad++.File')),
        isTrue,
      );
      // Per-user only: never writes to HKLM.
      expect(all.any((c) => c.toUpperCase().contains('HKLM')), isFalse);
    });

    test('ships a manual PowerShell registration script mirroring the keys', () {
      final script = File('scripts/register_windows_open_with.ps1');
      expect(script.existsSync(), isTrue);
      final text = script.readAsStringSync();
      expect(text, contains(r'HKCU:\Software\Classes\Applications\stkpad.exe'));
      expect(text, contains('STKPad++.File'));
      expect(text, contains('OpenWithProgids'));
      expect(text, contains('RegisteredApplications'));
      expect(text, contains('-Unregister'));
    });
  });

  group('ToolbarCustomSymbol', () {
    test('round-trips through JSON and falls back to "other" category', () {
      const entry = ToolbarCustomSymbol(
        symbol: '=>',
        name: 'Lambda',
        category: ToolbarSymbolCategory.operators,
        cursorInside: false,
      );
      expect(ToolbarCustomSymbol.fromJson(entry.toJson()), entry);
      final fallback = ToolbarCustomSymbol.fromJson({
        'symbol': '::',
        'category': 'unknown',
      });
      expect(fallback.category, ToolbarSymbolCategory.other);
      expect(fallback.tooltip, '::');
    });

    test('category l10n keys are unique and stable', () {
      final keys = ToolbarSymbolCategory.values.map((c) => c.l10nKey).toSet();
      expect(keys.length, ToolbarSymbolCategory.values.length);
      expect(keys, contains('toolbar.categoryOperators'));
    });
  });

  group('AppSettingsController custom symbols', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('validates, adds, de-duplicates and persists custom symbols', () async {
      final controller = AppSettingsController();

      expect(
        AppSettingsController.validateCustomSymbol(
          '   ',
          toolbarSymbols: controller.toolbarSymbols,
          customSymbols: controller.customSymbols,
        ),
        'required',
      );
      expect(
        AppSettingsController.validateCustomSymbol(
          '12345',
          toolbarSymbols: controller.toolbarSymbols,
          customSymbols: controller.customSymbols,
        ),
        'tooLong',
      );
      expect(
        AppSettingsController.validateCustomSymbol(
          '(',
          toolbarSymbols: controller.toolbarSymbols,
          customSymbols: controller.customSymbols,
        ),
        'exists',
      );

      const entry = ToolbarCustomSymbol(
        symbol: '=>',
        name: 'Fat arrow',
        category: ToolbarSymbolCategory.operators,
      );
      expect(await controller.addCustomToolbarSymbol(entry), isTrue);
      expect(await controller.addCustomToolbarSymbol(entry), isFalse);
      expect(controller.customSymbols, [entry]);

      // Persisted across a fresh controller instance.
      final reloaded = AppSettingsController();
      await reloaded.loadSaved();
      expect(reloaded.customSymbols, [entry]);

      await reloaded.removeCustomToolbarSymbol('=>');
      expect(reloaded.customSymbols, isEmpty);
    });
  });

  group('Windows native runner', () {
    test('exposes the stkpad/platform channel, file forwarding and full screen', () {
      final cpp = File('windows/runner/flutter_window.cpp').readAsStringSync();
      expect(cpp, contains('"stkpad/platform"'));
      expect(cpp, contains('takePendingFiles'));
      expect(cpp, contains('openFiles'));
      expect(cpp, contains('setFullscreen'));
      expect(cpp, contains('WM_COPYDATA'));
      expect(cpp, contains('MonitorFromWindow'));

      final main = File('windows/runner/main.cpp').readAsStringSync();
      expect(main, contains('CreateMutexW'));
      expect(main, contains('CommandLineToArgvW'));
      expect(main, contains('FindWindowW'));
      expect(main, contains('L"STKPad++"'));
    });
  });
}
