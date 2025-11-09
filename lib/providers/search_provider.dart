import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../repository/task_repository.dart';

final globalSearchProvider = AsyncNotifierProvider<GlobalSearchNotifier, List<Task>>(
      () => GlobalSearchNotifier(),
);

final taskRepositoryProvider = Provider((ref) => TaskRepository());

class GlobalSearchNotifier extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() async => [];

  Future<void> search(String q) async {
    if (q.trim().isEmpty) {
      state = const AsyncData([]);
      return;
    }
    final results = await ref.read(taskRepositoryProvider).search(q);
    state = AsyncData(results);
  }
}
