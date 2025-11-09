import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/search_provider.dart';
import '../widgets/task_tile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  static const route = '/search';
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctl = TextEditingController();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(globalSearchProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Finding Task')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _ctl,
              decoration: InputDecoration(
                labelText: 'Search by title or tags',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => ref.read(globalSearchProvider.notifier).search(_ctl.text),
                ),
              ),
              onSubmitted: (v) => ref.read(globalSearchProvider.notifier).search(v),
            ),
          ),
          Expanded(
            child: results.when(
              data: (items) => items.isEmpty
                  ? const Center(child: Text('No results'))
                  : ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => TaskTile(task: items[i]),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
