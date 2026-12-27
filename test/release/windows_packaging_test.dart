import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Windows installer script installs, uninstalls and is documented', () {
    final installer = File('scripts/install_windows.ps1');
    expect(installer.existsSync(), isTrue);
    final script = installer.readAsStringSync();
    expect(script, contains('register_windows_open_with.ps1'));
    expect(script, contains('-Unregister'));
    expect(script, contains('Start Menu'));
    expect(script, contains('LOCALAPPDATA'));
    expect(script, contains(r'$Uninstall'));

    final distribution = File('DISTRIBUTION.md').readAsStringSync();
    expect(distribution, contains(r'scripts\install_windows.ps1'));
    expect(distribution, contains('--goto'));
    expect(distribution.toLowerCase(), contains('drag'));

    final readme = File('README.md').readAsStringSync();
    expect(readme, contains(r'scripts\install_windows.ps1'));
    expect(readme, contains('--goto'));
  });

  test('Windows runner wires drag & drop and window geometry persistence', () {
    final runner = File('windows/runner/flutter_window.cpp').readAsStringSync();
    expect(runner, contains('WM_DROPFILES'));
    expect(runner, contains('DragAcceptFiles'));
    expect(runner, contains('window_state.txt'));
    expect(runner, contains('RestoreWindowPlacement'));
    expect(runner, contains('SaveWindowPlacement'));

    final header = File('windows/runner/flutter_window.h').readAsStringSync();
    expect(header, contains('RestoreWindowPlacement'));
    expect(header, contains('SaveWindowPlacement'));
  });
}
