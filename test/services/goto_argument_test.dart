import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stkpad/core/models/editor_tab.dart';
import 'package:stkpad/core/services/desktop_bridge.dart';
import 'package:stkpad/core/tools/goto_argument.dart';

void main() {
  group('GotoArgument.parseValue', () {
    test('parses path:line and defaults the column to 1', () {
      final target = GotoArgument.parseValue('notes.txt:12');
      expect(target, isNotNull);
      expect(target!.path, 'notes.txt');
      expect(target.line, 12);
      expect(target.column, 1);
    });

    test('parses path:line:column', () {
      final target = GotoArgument.parseValue('lib/main.dart:7:5');
      expect(target!.path, 'lib/main.dart');
      expect(target.line, 7);
      expect(target.column, 5);
    });

    test('keeps Windows drive letters and spaces in the path', () {
      final target =
          GotoArgument.parseValue(r'C:\Users\Test User\my file.dart:42:9');
      expect(target!.path, r'C:\Users\Test User\my file.dart');
      expect(target.line, 42);
      expect(target.column, 9);
    });

    test('strips surrounding quotes', () {
      final target = GotoArgument.parseValue(r'"C:\dir\file.dart:3"');
      expect(target!.path, r'C:\dir\file.dart');
      expect(target.line, 3);
      expect(target.column, 1);
    });

    test('rejects malformed specs', () {
      for (final bad in [
        '',
        'notes.txt',
        'notes.txt:',
        'notes.txt:abc',
        'notes.txt:0',
        'notes.txt:-3',
        ':12',
        ':12:4',
        r'C:\file.dart',
        'a.dart:12:0',
        'a.dart:12:x',
      ]) {
        expect(GotoArgument.parseValue(bad), isNull, reason: bad);
      }
    });
  });

  group('GotoArgument.parse', () {
    test('parses both --goto value forms', () {
      final spaced = GotoArgument.parse(['app.exe', '--goto', 'a.dart:3:4']);
      expect(spaced!.path, 'a.dart');
      expect(spaced.line, 3);
      expect(spaced.column, 4);

      final equals = GotoArgument.parse(['--goto=b.dart:7']);
      expect(equals!.path, 'b.dart');
      expect(equals.line, 7);
      expect(equals.column, 1);
    });

    test('returns null without a valid goto switch', () {
      expect(GotoArgument.parse([]), isNull);
      expect(GotoArgument.parse(['file.dart']), isNull);
      expect(GotoArgument.parse(['--goto']), isNull);
      expect(GotoArgument.parse(['--goto', 'file.dart']), isNull);
      expect(
        GotoArgument.parse(['--goto', 'file.dart:0', 'file.dart']),
        isNull,
      );
    });
  });

  group('EditorTab.jumpToLine', () {
    EditorTab tabWith(String text) => EditorTab(
          id: 't',
          title: 't.txt',
          initialContent: text,
        );

    test('places a collapsed caret at the 1-based line and column', () {
      final tab = tabWith('one\ntwo\nthree');
      tab.jumpToLine(2, column: 2);
      expect(tab.controller.selection.isCollapsed, isTrue);
      expect(tab.controller.selection.baseOffset, 5);
      expect(tab.isDirty, isFalse);

      tab.jumpToLine(3, column: 4);
      expect(tab.controller.selection.baseOffset, 11);
      expect(tab.isDirty, isFalse);
    });

    test('clamps out-of-range line and column', () {
      final tab = tabWith('ab\ncd');
      tab.jumpToLine(99, column: 99);
      expect(tab.controller.selection.baseOffset, 5);
      tab.jumpToLine(0, column: 0);
      expect(tab.controller.selection.baseOffset, 0);
      tab.jumpToLine(1, column: 99);
      expect(tab.controller.selection.baseOffset, 2);
    });

    test('handles CRLF line endings and keeps existing dirty state', () {
      final tab = tabWith('aa\r\nbb\r\ncc');
      tab.jumpToLine(2, column: 2);
      expect(tab.controller.selection.baseOffset, 5);

      tab.replaceText('changed', cursorOffset: 0);
      expect(tab.isDirty, isTrue);
      tab.jumpToLine(1);
      expect(tab.isDirty, isTrue);
    });
  });

  test('existingFilesFromArgs does not treat a --goto value as a file', () {
    final dir = Directory.systemTemp.createTempSync('stkpad_goto_test_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } catch (_) {}
    });
    final plain = File('${dir.path}${Platform.pathSeparator}plain.txt')
      ..writeAsStringSync('x');
    final files = DesktopBridge.existingFilesFromArgs([
      '--goto',
      'plain.txt:12:3',
      plain.path,
    ]);
    expect(files, [plain.path]);
  });
}
