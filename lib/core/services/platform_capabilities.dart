import 'package:flutter/foundation.dart';

/// Runtime capabilities that differ between desktop PCs and mobile targets.
///
/// The editor shares one Dart codebase between the Android build (SAF document
/// picker, embedded WebView, storage permissions) and the desktop PC build
/// (native file dialogs, no Android method channel). UI code asks these
/// helpers instead of hard-coding `Platform.isAndroid` so both variants stay
/// testable via `debugDefaultTargetPlatformOverride`.
class PlatformCapabilities {
  PlatformCapabilities._();

  /// Whether the current target can host the `webview_flutter` plugin.
  ///
  /// `webview_flutter` ships implementations for Android, iOS and macOS only;
  /// on Windows and Linux the HTML preview falls back to a source view.
  static bool get supportsEmbeddedWebView {
    if (kIsWeb) return false;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return true;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return false;
    }
  }

  /// Desktop operating systems (Windows, Linux, macOS).
  static bool get isDesktop {
    if (kIsWeb) return false;
    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
        return true;
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.fuchsia:
        return false;
    }
  }
}
