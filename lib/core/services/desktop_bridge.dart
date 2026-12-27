import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Receives file paths forwarded by the native Windows runner.
typedef OpenFilesHandler = Future<void> Function(List<String> paths);

/// Bridge to the native Windows runner (`stkpad/platform` method channel).
///
/// * File-open forwarding: initial files arrive as process entrypoint arguments
///   (`main(List<String> args)`), while files sent to an already running
///   instance arrive through this channel.
/// * Borderless full screen toggling (`setFullscreen`/`toggleFullscreen`).
///
/// On platforms without the channel (Android, iOS, tests) every call degrades
/// to a safe no-op.
class DesktopBridge {
  DesktopBridge._();

  static const MethodChannel channel = MethodChannel('stkpad/platform');

  /// Whether the native window is currently in borderless full-screen mode.
  static final ValueNotifier<bool> fullscreen = ValueNotifier<bool>(false);

  static OpenFilesHandler? _openFilesHandler;
  static bool _handlerInstalled = false;

  /// Installs the native -> Dart call handler. Safe to call repeatedly.
  static void install({OpenFilesHandler? onOpenFiles}) {
    if (onOpenFiles != null) _openFilesHandler = onOpenFiles;
    if (_handlerInstalled) return;
    _handlerInstalled = true;
    channel.setMethodCallHandler(_handleCall);
  }

  static Future<Object?> _handleCall(MethodCall call) async {
    switch (call.method) {
      case 'openFiles':
        final handler = _openFilesHandler;
        if (handler != null) await handler(_stringList(call.arguments));
        return null;
      case 'fullscreenChanged':
        fullscreen.value = call.arguments == true;
        return null;
    }
    return null;
  }

  static List<String> _stringList(Object? raw) {
    if (raw is List) {
      return raw
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
    }
    if (raw is String && raw.trim().isNotEmpty) return [raw.trim()];
    return const [];
  }

  /// Filters process arguments down to existing file paths, in order.
  ///
  /// Switches (`--foo`), directories and missing paths are ignored, so the
  /// same code works for `flutter run` debug flags and Windows "Open with".
  static List<String> existingFilesFromArgs(Iterable<String> args) {
    final list = args.toList(growable: false);
    final files = <String>[];
    for (var i = 0; i < list.length; i++) {
      final arg = list[i].trim();
      if (arg.isEmpty || arg.startsWith('-')) continue;
      if (arg.startsWith('--')) continue;
      // Never treat the value of a switch as a file argument.
      if (i > 0 && (list[i - 1].trim() == '--goto' ||
          list[i - 1].trim().startsWith('--goto='))) {
        continue;
      }
      try {
        if (File(arg).existsSync()) files.add(arg);
      } catch (_) {
        // Not a valid path: ignore.
      }
    }
    return files;
  }

  /// Drains file paths queued by the native runner before Dart was ready.
  static Future<List<String>> takePendingFiles() async {
    try {
      final raw = await channel.invokeMethod<Object?>('takePendingFiles');
      return _stringList(raw);
    } on MissingPluginException {
      return const [];
    } catch (_) {
      return const [];
    }
  }

  /// Sets borderless full-screen state and returns the resulting state.
  static Future<bool> setFullscreen(bool value) async {
    try {
      final result = await channel.invokeMethod<bool>('setFullscreen', value);
      fullscreen.value = result ?? value;
      return fullscreen.value;
    } on MissingPluginException {
      return fullscreen.value;
    } catch (_) {
      return fullscreen.value;
    }
  }

  /// Toggles full-screen state and returns the resulting state.
  static Future<bool> toggleFullscreen() =>
      setFullscreen(!fullscreen.value);

  static Future<void> focusWindow() async {
    try {
      await channel.invokeMethod<void>('focusWindow');
    } catch (_) {
      // Optional on non-Windows targets.
    }
  }
}
