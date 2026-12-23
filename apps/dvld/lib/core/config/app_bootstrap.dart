import 'dart:io';

import 'package:dvld/core/config/app_config.dart';
import 'package:dvld/core/di/dependency_injection.dart';
import 'package:dvld/core/simple_bloc_observer.dart';
import 'package:dvld/dvld_app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:window_manager/legacy.dart';

Future<void> setWindowsTitle(String title) async {
  if (!Platform.isWindows) return;

  await windowManager.ensureInitialized();
  await windowManager.setTitle(title);
}

Future<void> bootstrapApp({required AppConfig appConfig}) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  if (Platform.isAndroid || Platform.isIOS) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  await setWindowsTitle(appConfig.appName);

  await setupGetIt();
  Bloc.observer = SimpleBlocObserver();
  runApp(const DvldApp());
}
