import 'package:planner/app.dart';
import 'package:planner/core/database/database_provider.dart';

import 'in_memory_database.dart';

Future<PlannerApp> buildAppWithInMemoryDb() async {
  final db = await openInMemoryDatabase();

  return PlannerApp(
    overrides: [
      databaseProvider.overrideWith((ref) async => db),
    ],
  );
}
