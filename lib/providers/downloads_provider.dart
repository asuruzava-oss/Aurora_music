import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/track.dart';
import '../services/download_service.dart';
import 'source_provider.dart';

final downloadServiceProvider = Provider<DownloadService>(
  (ref) => DownloadService(),
);

class DownloadsNotifier extends Notifier<List<Track>> {
  @override
  List<Track> build() {
    return ref.watch(storageProvider).getDownloads();
  }

  Future<void> remove(String trackId) async {
    await ref.read(storageProvider).removeDownload(trackId);
    state = ref.read(storageProvider).getDownloads();
  }
}

final downloadsProvider =
    NotifierProvider<DownloadsNotifier, List<Track>>(DownloadsNotifier.new);
