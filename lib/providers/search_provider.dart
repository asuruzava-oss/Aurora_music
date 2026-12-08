import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/track.dart';
import 'source_provider.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

/// Результаты поиска, сгруппированные по источнику: sourceId -> треки.
final searchResultsProvider =
    FutureProvider.family<Map<String, List<Track>>, String>(
  (ref, query) async {
    final q = query.trim();
    if (q.isEmpty) return {};
    return ref.watch(sourceRegistryProvider).searchAll(q);
  },
);
