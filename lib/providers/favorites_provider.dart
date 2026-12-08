import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/track.dart';
import 'source_provider.dart';

class FavoritesNotifier extends Notifier<List<Track>> {
  @override
  List<Track> build() {
    return ref.watch(storageProvider).getFavorites();
  }

  bool isFavorite(String trackId) =>
      state.any((t) => t.id == trackId);

  Future<void> toggle(Track track) async {
    await ref.read(storageProvider).toggleFavorite(track);
    state = ref.read(storageProvider).getFavorites();
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<Track>>(FavoritesNotifier.new);
