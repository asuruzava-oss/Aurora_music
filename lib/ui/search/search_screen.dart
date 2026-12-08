import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/search_provider.dart';
import '../../providers/source_provider.dart';
import '../widgets/track_tile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      ref.read(searchQueryProvider.notifier).state = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final results = ref.watch(searchResultsProvider(query));
    final registry = ref.watch(sourceRegistryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Поиск')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Трек, исполнитель, альбом…',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _onChanged,
              onSubmitted: (v) =>
                  ref.read(searchQueryProvider.notifier).state = v,
              textInputAction: TextInputAction.search,
            ),
          ),
          Expanded(
            child: results.when(
              data: (grouped) {
                if (query.trim().isEmpty) {
                  return const Center(
                    child: Text('Найдите музыку локально и онлайн'),
                  );
                }
                final children = <Widget>[];
                for (final source in registry.sources) {
                  final tracks = grouped[source.id] ?? [];
                  if (tracks.isEmpty) continue;
                  children.add(
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Row(
                        children: [
                          Text(source.displayName,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(width: 8),
                          if (!source.isConfigured)
                            const Chip(
                              label: Text('не настроен', style: TextStyle(fontSize: 11)),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ),
                  );
                  children.addAll(
                    tracks.map(
                      (t) => TrackTile(
                        track: t,
                        contextTracks: tracks,
                        contextIndex: tracks.indexOf(t),
                      ),
                    ),
                  );
                }
                if (children.isEmpty) {
                  return const Center(child: Text('Ничего не найдено'));
                }
                return ListView(children: children);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Ошибка поиска: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
