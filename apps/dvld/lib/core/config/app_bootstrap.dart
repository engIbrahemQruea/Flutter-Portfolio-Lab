import 'dart:io';

import 'package:dvld/core/config/app_config.dart';
import 'package:dvld/core/di/dependency_injection.dart';
import 'package:dvld/core/simple_bloc_observer.dart';
import 'package:dvld/dvld_app.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:window_manager/legacy.dart';

// This file is responsible for bootstrapping the application with the provided configuration.
// It initializes necessary dependencies,
// sets up the database for desktop platforms,
//and configures the app's title for Windows.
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

  await setWindowsTitle(appConfig.appName);

  await setupGetIt();
  Bloc.observer = SimpleBlocObserver();
  runApp(const DvldApp());
}
