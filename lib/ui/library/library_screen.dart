import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/downloads_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/library_provider.dart';
import '../widgets/track_tile.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracksAsync = ref.watch(localTracksProvider);
    final favorites = ref.watch(favoritesProvider);
    final downloads = ref.watch(downloadsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Библиотека'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'На устройстве'),
              Tab(text: 'Избранное'),
              Tab(text: 'Загрузки'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.invalidate(localTracksProvider),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            tracksAsync.when(
              data: (tracks) {
                if (tracks.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Локальные треки не найдены. Дайте приложению доступ к медиафайлам и нажмите «обновить».',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: tracks.length,
                  itemBuilder: (context, index) => TrackTile(
                    track: tracks[index],
                    contextTracks: tracks,
                    contextIndex: index,
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Ошибка: $e')),
            ),
            favorites.isEmpty
                ? const Center(child: Text('Пока пусто — отмечайте треки сердечком'))
                : ListView.builder(
                    itemCount: favorites.length,
                    itemBuilder: (context, index) => TrackTile(
                      track: favorites[index],
                      contextTracks: favorites,
                      contextIndex: index,
                    ),
                  ),
            downloads.isEmpty
                ? const Center(
                    child: Text('Скачанные треки появятся здесь (меню трека → «Скачать»)'),
                  )
                : ListView.builder(
                    itemCount: downloads.length,
                    itemBuilder: (context, index) => Dismissible(
                      key: ValueKey(downloads[index].id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.redAccent,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => ref
                          .read(downloadsProvider.notifier)
                          .remove(downloads[index].id),
                      child: TrackTile(
                        track: downloads[index],
                        contextTracks: downloads,
                        contextIndex: index,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
