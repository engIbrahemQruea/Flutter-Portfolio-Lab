import 'dart:io';

import 'package:dvld/core/di/dependency_injection.dart';
import 'package:dvld/core/simple_bloc_observer.dart';
import 'package:dvld/dvld_app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  // await deleteDatabase(
  //   r'D:\FlutterProject\junior\flutter-portfolio-lab\apps\dvld\.dart_tool\sqflite_common_ffi\databases\dvld_database.db',
  // );
  //PHRV-KNZH
  await setupGetIt();
  Bloc.observer = SimpleBlocObserver();
  runApp(const DvldApp());
}
