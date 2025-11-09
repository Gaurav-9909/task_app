import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task_list.dart';
import '../repository/list_repository.dart';

final listRepositoryProvider = Provider((ref) => ListRepository());

final listsProvider = AsyncNotifierProvider<ListsNotifier, List<TaskList>>(() => ListsNotifier());

class ListsNotifier extends AsyncNotifier<List<TaskList>> {
  @override
  Future<List<TaskList>> build() => _load();

  Future<List<TaskList>> _load() async {
    final repo = ref.read(listRepositoryProvider);
    return repo.all();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<void> add(String name) async {
    final repo = ref.read(listRepositoryProvider);
    await repo.create(name);
    await refresh();
  }

  Future<void> rename(int id, String name) async {
    await ref.read(listRepositoryProvider).rename(id, name);
    await refresh();
  }

  Future<void> remove(int id) async {
    await ref.read(listRepositoryProvider).delete(id);
    await refresh();
  }
}
