import '../domain/app_backend.dart';
import '../domain/feedback.dart';
import '../domain/install_record.dart';
import '../domain/remote_config.dart';

/// The backend of a build without Firebase values: there is none.
final class OfflineAppBackend implements AppBackend {
  const OfflineAppBackend();

  @override
  bool get isAvailable => false;

  @override
  Future<RemoteConfig> fetchConfig() => throw const BackendUnavailable();

  @override
  Future<void> reportInstall(InstallReport report) =>
      throw const BackendUnavailable();

  @override
  Future<void> sendFeedback(FeedbackDraft draft, InstallReport from) =>
      throw const BackendUnavailable();

  @override
  Future<void> deleteMyData() => throw const BackendUnavailable();
}
