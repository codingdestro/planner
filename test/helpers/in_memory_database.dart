import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:planner/core/database/app_database.dart';

Future<Database> openInMemoryDatabase() async {
  sqfliteFfiInit();
  return AppDatabase.open(
    factory: databaseFactoryFfi,
    path: inMemoryDatabasePath,
  );
}
