import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'app_database.dart';
import 'database_factory_io.dart';

final databaseProvider = FutureProvider<Database>(
  (ref) => AppDatabase.open(factory: resolveDatabaseFactory()),
);
