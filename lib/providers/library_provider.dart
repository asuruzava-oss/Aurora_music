import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/track.dart';
import '../services/local_library_service.dart';

final localLibraryServiceProvider = Provider<LocalLibraryService>(
  (ref) => LocalLibraryService(),
);

final localTracksProvider = FutureProvider<List<Track>>(
  (ref) => ref.watch(localLibraryServiceProvider).fetchTracks(),
);
