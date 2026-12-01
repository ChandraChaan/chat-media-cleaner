import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/backend_config.dart';
import '../features/admin/data/firebase_admin_backend.dart';
import '../features/admin/data/offline_admin_backend.dart';
import '../features/admin/domain/admin_backend.dart';
import '../features/backend/data/firebase_app_backend.dart';
import '../features/backend/data/firebase_services.dart';
import '../features/backend/data/link_opener.dart';
import '../features/backend/data/offline_app_backend.dart';
import '../features/backend/data/prefs_backend_store.dart';
import '../features/backend/domain/app_backend.dart';
import '../features/media/data/platform_media_storage.dart';
import '../features/media/domain/media_storage.dart';
import '../features/places/data/prefs_places_store.dart';
import '../features/places/domain/places.dart';
import '../features/settings/data/prefs_settings_store.dart';
import '../features/settings/domain/app_settings.dart';
import '../features/trash/data/file_trash_index_store.dart';
import '../features/trash/domain/trash_repository.dart';
import '../features/viewer/data/prefs_playback_position_store.dart';
import '../features/viewer/domain/playback_positions.dart';

/// The one place that picks implementations. Tests override these.
final platformStorageProvider = Provider<PlatformMediaStorage>(
  (ref) => PlatformMediaStorage(),
);

final mediaStorageProvider = Provider<MediaStorage>(
  (ref) => ref.watch(platformStorageProvider),
);

final mediaViewerProvider = Provider<MediaViewer>(
  (ref) => ref.watch(platformStorageProvider),
);

final folderAccessProvider = Provider<FolderAccess>(
  (ref) => ref.watch(platformStorageProvider),
);

final allFilesAccessProvider = Provider<AllFilesAccess>(
  (ref) => ref.watch(platformStorageProvider),
);

final placesStoreProvider = Provider<PlacesStore>((ref) => PrefsPlacesStore());

final screenControlProvider = Provider<ScreenControl>(
  (ref) => ref.watch(platformStorageProvider),
);

final playbackPositionStoreProvider = Provider<PlaybackPositionStore>(
  (ref) => PrefsPlaybackPositionStore(),
);

final playbackPositionsProvider = Provider<PlaybackPositions>(
  (ref) => PlaybackPositions(ref.watch(playbackPositionStoreProvider)),
);

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => PrefsSettingsStore(),
);

final trashIndexStoreProvider = Provider<TrashIndexStore>(
  (ref) => FileTrashIndexStore(),
);

/// The current time. Tests pin it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final trashRepositoryProvider = Provider<TrashRepository>(
  (ref) => TrashRepository(
    storage: ref.watch(mediaStorageProvider),
    store: ref.watch(trashIndexStoreProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// The optional backend (docs/ADMIN.md). A build without the Firebase
/// values gets the offline stand-ins and never touches the network.
final backendConfigProvider = Provider<BackendConfig>(
  (ref) => BackendConfig.fromEnvironment,
);

final firebaseServicesProvider = Provider<FirebaseServices>(
  (ref) => FirebaseServices(ref.watch(backendConfigProvider)),
);

final appBackendProvider = Provider<AppBackend>(
  (ref) => ref.watch(backendConfigProvider).isConfigured
      ? FirebaseAppBackend(ref.watch(firebaseServicesProvider))
      : const OfflineAppBackend(),
);

final adminBackendProvider = Provider<AdminBackend>(
  (ref) => ref.watch(backendConfigProvider).isConfigured
      ? FirebaseAdminBackend(ref.watch(firebaseServicesProvider))
      : const OfflineAdminBackend(),
);

final backendPrefsStoreProvider = Provider<BackendPrefsStore>(
  (ref) => PrefsBackendStore(),
);

/// The phone's language code, for example `en`.
final deviceLanguageProvider = Provider<String Function()>(
  (ref) =>
      () => PlatformDispatcher.instance.locale.languageCode,
);

/// Opens a link outside the app. False when nothing could open it.
final linkOpenerProvider = Provider<Future<bool> Function(Uri uri)>(
  (ref) => openExternally,
);
