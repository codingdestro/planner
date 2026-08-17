import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/repository_providers.dart';
import '../domain/streak.dart';

final streakProvider =
    AsyncNotifierProvider<StreakNotifier, Streak>(StreakNotifier.new);

class StreakNotifier extends AsyncNotifier<Streak> {
  @override
  Future<Streak> build() async {
    final repository = await ref.watch(logRepositoryProvider.future);
    final logs = await repository.getAll();
    return StreakCalculator.calculate(logs, DateTime.now());
  }
}
