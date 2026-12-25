import 'dart:io';

/// Registers STKPad++ per-user on Windows so it appears in the "Open with"
/// list and in Settings > Default apps, without administrator rights.
///
/// Everything is written under `HKCU\Software\Classes` and
/// `HKCU\Software\STKPad++`, so uninstalling is a matter of deleting the
/// portable folder plus these two keys.
class WindowsFileAssociation {
  WindowsFileAssociation._();

  static const String appName = 'STKPad++';
  static const String applicationKey =
      r'HKCU\Software\Classes\Applications\stkpad.exe';
  static const String progIdKey = r'HKCU\Software\Classes\STKPad++.File';
  static const String capabilitiesKey = r'HKCU\Software\STKPad++\Capabilities';
  static const String registeredAppsKey = r'HKCU\Software\RegisteredApplications';
  static const String installPathKey = r'HKCU\Software\STKPad++';

  /// Text, markup, configuration and source-code extensions associated with
  /// STKPad++ in the "Open with" menu.
  static const List<String> extensions = [
    '.txt', '.text', '.log', '.md', '.markdown', '.rst',
    '.json', '.jsonc', '.xml', '.yaml', '.yml', '.toml', '.ini', '.cfg',
    '.conf', '.env', '.properties', '.csv', '.tsv',
    '.html', '.htm', '.css', '.scss', '.less', '.js', '.jsx', '.mjs',
    '.ts', '.tsx', '.vue', '.svelte',
    '.py', '.pyw', '.java', '.kt', '.kts', '.c', '.h', '.cpp', '.cc',
    '.cxx', '.hpp', '.cs', '.go', '.rs', '.rb', '.php', '.lua', '.swift',
    '.dart', '.sql', '.sh', '.bash', '.zsh', '.bat', '.cmd', '.ps1',
    '.gradle', '.cmake', '.dockerfile', '.gitignore', '.editorconfig',
  ];

  /// Pure builder for the `reg add` argument lists (testable without Windows).
  ///
  /// Each entry is the argument list passed after `reg` (i.e. starting with
  /// `add`).
  static List<List<String>> buildRegistrationCommands(String executablePath) {
    final quotedExe = '"$executablePath"';
    final openCommand = '$quotedExe "%1"';
    final icon = '$quotedExe,0';
    final commands = <List<String>>[];

    // 1) Applications\stkpad.exe -> appears in the "Open with" list.
    commands.add([
      'add', applicationKey, '/v', 'FriendlyAppName', '/t', 'REG_SZ',
      '/d', appName, '/f',
    ]);
    commands.add([
      'add', '$applicationKey\\DefaultIcon', '/ve', '/t', 'REG_SZ',
      '/d', icon, '/f',
    ]);
    commands.add([
      'add', '$applicationKey\\shell\\open\\command', '/ve', '/t', 'REG_SZ',
      '/d', openCommand, '/f',
    ]);
    for (final ext in extensions) {
      commands.add([
        'add', '$applicationKey\\SupportedTypes', '/v', ext, '/t', 'REG_SZ',
        '/d', '', '/f',
      ]);
    }

    // 2) ProgID describing STKPad++ documents.
    commands.add([
      'add', progIdKey, '/ve', '/t', 'REG_SZ', '/d', '$appName Document', '/f',
    ]);
    commands.add([
      'add', progIdKey, '/v', 'FriendlyTypeName', '/t', 'REG_SZ',
      '/d', '$appName Document', '/f',
    ]);
    commands.add([
      'add', '$progIdKey\\DefaultIcon', '/ve', '/t', 'REG_SZ', '/d', icon, '/f',
    ]);
    commands.add([
      'add', '$progIdKey\\shell\\open\\command', '/ve', '/t', 'REG_SZ',
      '/d', openCommand, '/f',
    ]);

    // 3) OpenWithProgids per extension so Explorer offers STKPad++ directly.
    for (final ext in extensions) {
      commands.add([
        'add', r'HKCU\Software\Classes\' '$ext\\OpenWithProgids',
        '/v', 'STKPad++.File', '/t', 'REG_SZ', '/d', '', '/f',
      ]);
    }

    // 4) RegisteredApplications + Capabilities for Settings > Default apps.
    commands.add([
      'add', installPathKey, '/v', 'InstallPath', '/t', 'REG_SZ',
      '/d', executablePath, '/f',
    ]);
    commands.add([
      'add', registeredAppsKey, '/v', appName, '/t', 'REG_SZ',
      '/d', r'Software\STKPad++\Capabilities', '/f',
    ]);
    commands.add([
      'add', capabilitiesKey, '/v', 'ApplicationName', '/t', 'REG_SZ',
      '/d', appName, '/f',
    ]);
    commands.add([
      'add', capabilitiesKey, '/v', 'ApplicationDescription', '/t', 'REG_SZ',
      '/d', 'Fast offline code and text editor by IT Club STK', '/f',
    ]);
    commands.add([
      'add', capabilitiesKey, '/v', 'ApplicationIcon', '/t', 'REG_SZ',
      '/d', icon, '/f',
    ]);
    for (final ext in extensions) {
      commands.add([
        'add', '$capabilitiesKey\\FileAssociations', '/v', ext, '/t', 'REG_SZ',
        '/d', 'STKPad++.File', '/f',
      ]);
    }
    return commands;
  }

  static Future<({bool ok, String message})> _run(
      List<String> arguments) async {
    try {
      final result = await Process.run(
        'reg',
        arguments,
        stdoutEncoding: const SystemEncoding(),
        stderrEncoding: const SystemEncoding(),
      );
      return (
        ok: result.exitCode == 0,
        message: '${result.stdout}\n${result.stderr}'.trim(),
      );
    } catch (e) {
      return (ok: false, message: e.toString());
    }
  }

  /// Returns true when STKPad++ is registered for the current executable.
  static Future<bool> isRegistered({String? executablePath}) async {
    if (!Platform.isWindows) return false;
    final query = await _run(['query', applicationKey, '/v', 'FriendlyAppName']);
    if (!query.ok) return false;
    if (executablePath == null) return true;
    final pathQuery = await _run(['query', installPathKey, '/v', 'InstallPath']);
    return pathQuery.ok &&
        pathQuery.message.toLowerCase().contains(executablePath.toLowerCase());
  }

  /// Writes all per-user registry entries for [executablePath].
  static Future<bool> register({String? executablePath}) async {
    if (!Platform.isWindows) return false;
    final exe = executablePath ?? Platform.resolvedExecutable;
    var ok = true;
    for (final args in buildRegistrationCommands(exe)) {
      final result = await _run(args);
      if (!result.ok) ok = false;
    }
    return ok;
  }

  /// Registers once per executable location; cheap when already up to date.
  static Future<bool> ensureRegistered({String? executablePath}) async {
    if (!Platform.isWindows) return false;
    final exe = executablePath ?? Platform.resolvedExecutable;
    if (await isRegistered(executablePath: exe)) return true;
    return register(executablePath: exe);
  }
}
