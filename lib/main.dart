import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:provider/provider.dart';
import 'core/l10n/app_localizations.dart';
import 'core/l10n/app_settings_controller.dart';
import 'core/services/desktop_bridge.dart';
import 'core/services/windows_file_association.dart';
import 'core/services/workspace_controller.dart';
import 'core/tools/goto_argument.dart';
import 'features/splash/app_root.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettingsController();
  await settings.loadSaved();

  final workspace = WorkspaceController(settings: settings);
  await workspace.initialize(restoreSession: settings.restoreSession);

  // Desktop file-open plumbing:
  // * Windows "Open with" / command line delivers the first files as process
  //   arguments (Dart entrypoint args).
  // * A second launch while STKPad++ is already running forwards files through
  //   the native `stkpad/platform` channel (WM_COPYDATA -> `openFiles`).
  DesktopBridge.install(onOpenFiles: workspace.openLocalFiles);
  // `--goto path:line[:col]` opens the file and places the caret there.
  final gotoTarget = GotoArgument.parse(args);
  if (gotoTarget != null) {
    final tab = await workspace.openLocalFile(gotoTarget.path);
    if (tab != null) {
      tab.jumpToLine(gotoTarget.line, column: gotoTarget.column);
    }
  }
  final launchFiles = DesktopBridge.existingFilesFromArgs(args);
  if (launchFiles.isNotEmpty) {
    await workspace.openLocalFiles(launchFiles);
  }
  final pendingFiles = await DesktopBridge.takePendingFiles();
  if (pendingFiles.isNotEmpty) {
    await workspace.openLocalFiles(pendingFiles);
  }

  // Per-user Windows integration ("Open with" list + Default apps). Cheap
  // no-op when already up to date and never blocks the UI.
  if (Platform.isWindows) {
    unawaited(WindowsFileAssociation.ensureRegistered().catchError((_) => false));
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppSettingsController>.value(value: settings),
        ChangeNotifierProvider<WorkspaceController>.value(value: workspace),
      ],
      child: const STKPadApp(),
    ),
  );
}

class STKPadApp extends StatelessWidget {
  const STKPadApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsController>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).tr('app.name'),
      theme: settings.themeData,
      themeAnimationDuration: const Duration(milliseconds: 360),
      themeAnimationCurve: Curves.easeOutCubic,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AppRoot(),
    );
  }
}
