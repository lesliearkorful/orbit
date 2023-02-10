import 'dart:developer';

import 'package:get_it/get_it.dart';

import '../database/database_service.dart';

GetIt sl = GetIt.instance;

void setupServiceLocator() {
  log('Setting up service locator');
  sl.registerLazySingleton<DatabaseService>(() => DatabaseService());
}
