import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/sources/source_registry.dart';
import '../services/storage_service.dart';

final storageProvider = Provider<StorageService>(
  (ref) => StorageService.instance,
);

final sourceRegistryProvider = Provider<SourceRegistry>(
  (ref) => SourceRegistry(),
);
