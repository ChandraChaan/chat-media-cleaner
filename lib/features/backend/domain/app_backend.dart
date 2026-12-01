import 'feedback.dart';
import 'install_record.dart';
import 'remote_config.dart';

/// Why a call to the backend failed. Never shown to users as raw text.
sealed class BackendException implements Exception {
  const BackendException();
}

/// This build has no backend (it was built without the Firebase values).
final class BackendUnavailable extends BackendException {
  const BackendUnavailable();
}

/// No connection, or the backend took too long.
final class BackendOffline extends BackendException {
  const BackendOffline();
}

/// The security rules refused the call.
final class BackendDenied extends BackendException {
  const BackendDenied();
}

/// Anything else.
final class BackendFailed extends BackendException {
  const BackendFailed();
}

/// The little the app itself does online. Every method throws a
/// [BackendException] on failure.
abstract interface class AppBackend {
  /// False in a build without a backend; nothing else may be called then.
  bool get isAvailable;

  /// The developer's remote settings. Needs no account.
  Future<RemoteConfig> fetchConfig();

  /// Creates or refreshes this install's record.
  Future<void> reportInstall(InstallReport report);

  /// Sends a note to the developer, stamped with [from].
  Future<void> sendFeedback(FeedbackDraft draft, InstallReport from);

  /// Deletes this install's record, the feedback it sent and its
  /// anonymous id.
  Future<void> deleteMyData();
}

/// What the app remembers on the phone about the backend.
final class BackendPrefs {
  const BackendPrefs({
    this.shareUsage,
    this.lastReportDay,
    this.config = RemoteConfig.none,
    this.dismissedNotice,
  });

  /// The user's answer to "share anonymous statistics?". Null until they
  /// have answered; nothing is reported before that.
  final bool? shareUsage;

  /// The UTC day (`2026-12-01`) of the latest install report: the app
  /// reports at most once a day.
  final String? lastReportDay;

  /// The remote settings as last fetched, so a forced update still holds
  /// without a connection.
  final RemoteConfig config;

  /// The id of the announcement the user closed.
  final String? dismissedNotice;

  BackendPrefs copyWith({
    bool? Function()? shareUsage,
    String? Function()? lastReportDay,
    RemoteConfig? config,
    String? dismissedNotice,
  }) => BackendPrefs(
    shareUsage: shareUsage == null ? this.shareUsage : shareUsage(),
    lastReportDay: lastReportDay == null ? this.lastReportDay : lastReportDay(),
    config: config ?? this.config,
    dismissedNotice: dismissedNotice ?? this.dismissedNotice,
  );

  @override
  bool operator ==(Object other) =>
      other is BackendPrefs &&
      other.shareUsage == shareUsage &&
      other.lastReportDay == lastReportDay &&
      other.config == config &&
      other.dismissedNotice == dismissedNotice;

  @override
  int get hashCode =>
      Object.hash(shareUsage, lastReportDay, config, dismissedNotice);
}

abstract interface class BackendPrefsStore {
  Future<BackendPrefs> load();
  Future<void> save(BackendPrefs prefs);
}
