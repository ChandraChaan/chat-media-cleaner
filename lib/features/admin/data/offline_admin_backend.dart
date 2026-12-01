import '../../backend/domain/app_backend.dart';
import '../../backend/domain/feedback.dart';
import '../../backend/domain/install_record.dart';
import '../../backend/domain/remote_config.dart';
import '../domain/admin_backend.dart';

/// The admin backend of a build without Firebase values: there is none.
final class OfflineAdminBackend implements AdminBackend {
  const OfflineAdminBackend();

  @override
  bool get isAvailable => false;

  @override
  bool get offersTestSignIn => false;

  @override
  Future<AdminSession?> current() => throw const BackendUnavailable();

  @override
  Future<AdminSession?> signIn() => throw const BackendUnavailable();

  @override
  Future<AdminSession?> signInForTesting(String email, String password) =>
      throw const BackendUnavailable();

  @override
  Future<void> signOut() => throw const BackendUnavailable();

  @override
  Future<List<InstallRecord>> installs() => throw const BackendUnavailable();

  @override
  Future<List<FeedbackItem>> feedback() => throw const BackendUnavailable();

  @override
  Future<void> updateFeedback(
    String id, {
    required bool done,
    required String note,
  }) => throw const BackendUnavailable();

  @override
  Future<void> deleteFeedback(String id) => throw const BackendUnavailable();

  @override
  Future<RemoteConfig> config() => throw const BackendUnavailable();

  @override
  Future<void> saveConfig(RemoteConfig config) =>
      throw const BackendUnavailable();
}
