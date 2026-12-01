import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/app_info.dart';
import '../domain/app_backend.dart';
import '../domain/feedback.dart';
import '../domain/install_record.dart';
import '../domain/remote_config.dart';

/// What the screens need to know about the backend.
final class BackendState {
  const BackendState({
    required this.available,
    this.shareUsage,
    this.config = RemoteConfig.none,
    this.dismissedNotice,
  });

  /// A build without a backend: nothing online is ever offered.
  static const offline = BackendState(available: false);

  final bool available;

  /// The user's answer about anonymous statistics; null until given.
  final bool? shareUsage;
  final RemoteConfig config;
  final String? dismissedNotice;

  /// True until the user has said yes or no to anonymous statistics.
  bool get asksAboutUsage => available && shareUsage == null;

  UpdateState get update =>
      available ? config.updateFor(appBuild) : UpdateState.none;

  /// The announcement to show, unless the user closed it.
  Announcement? get notice {
    final notice = config.notice;
    if (!available || notice == null) return null;
    return notice.id == dismissedNotice ? null : notice;
  }

  @override
  bool operator ==(Object other) =>
      other is BackendState &&
      other.available == available &&
      other.shareUsage == shareUsage &&
      other.config == config &&
      other.dismissedNotice == dismissedNotice;

  @override
  int get hashCode =>
      Object.hash(available, shareUsage, config, dismissedNotice);
}

final backendControllerProvider =
    AsyncNotifierProvider<BackendController, BackendState>(
      BackendController.new,
    );

/// The app's whole conversation with the backend: fetch the remote
/// settings when the app opens, report the install at most once a day if
/// the user agreed, and send feedback when asked.
final class BackendController extends AsyncNotifier<BackendState> {
  BackendPrefs _prefs = const BackendPrefs();

  @override
  Future<BackendState> build() async {
    final backend = ref.read(appBackendProvider);
    if (!backend.isAvailable) return BackendState.offline;
    _prefs = await ref.read(backendPrefsStoreProvider).load();
    // After this build has finished: the cached settings show at once, the
    // fresh ones replace them when they arrive.
    unawaited(Future(_sync));
    return _state();
  }

  /// The user's answer to sharing anonymous statistics. Saying yes reports
  /// the install right away; saying no stops all reports.
  Future<void> setShareUsage(bool share) async {
    await future;
    await _save(_prefs.copyWith(shareUsage: () => share));
    if (share) await _reportIfDue();
  }

  /// Hides the current announcement for good.
  Future<void> dismissNotice() async {
    final notice = (await future).notice;
    if (notice == null) return;
    await _save(_prefs.copyWith(dismissedNotice: notice.id));
  }

  /// Sends a note to the developer. Throws a [BackendException].
  Future<void> sendFeedback(FeedbackDraft draft) async {
    await future;
    await ref.read(appBackendProvider).sendFeedback(draft, _report());
  }

  /// Deletes what the backend holds about this install and stops sharing.
  /// Throws a [BackendException]; nothing changes on the phone then.
  Future<void> deleteMyData() async {
    await future;
    await ref.read(appBackendProvider).deleteMyData();
    await _save(
      _prefs.copyWith(shareUsage: () => false, lastReportDay: () => null),
    );
  }

  Future<void> _sync() async {
    if (!ref.mounted) return;
    try {
      final config = await ref.read(appBackendProvider).fetchConfig();
      if (!ref.mounted) return;
      await _save(_prefs.copyWith(config: config));
    } on BackendException catch (e, stack) {
      // Offline is normal for this app; the cached settings stay in force.
      developer.log('Remote settings not fetched', error: e, stackTrace: stack);
    }
    await _reportIfDue();
  }

  Future<void> _reportIfDue() async {
    if (!ref.mounted || _prefs.shareUsage != true) return;
    final today = _dayKey(ref.read(clockProvider)());
    if (_prefs.lastReportDay == today) return;
    try {
      await ref.read(appBackendProvider).reportInstall(_report());
      if (!ref.mounted) return;
      await _save(_prefs.copyWith(lastReportDay: () => today));
    } on BackendException catch (e, stack) {
      // Tried again the next time the app opens.
      developer.log('Install not reported', error: e, stackTrace: stack);
    }
  }

  InstallReport _report() => InstallReport(
    version: appVersion,
    build: appBuild,
    lang: ref.read(deviceLanguageProvider)(),
  );

  Future<void> _save(BackendPrefs prefs) async {
    _prefs = prefs;
    await ref.read(backendPrefsStoreProvider).save(prefs);
    if (!ref.mounted) return;
    state = AsyncData(_state());
  }

  BackendState _state() => BackendState(
    available: true,
    shareUsage: _prefs.shareUsage,
    config: _prefs.config,
    dismissedNotice: _prefs.dismissedNotice,
  );

  /// The UTC calendar day, for example `2026-12-01`.
  static String _dayKey(DateTime now) =>
      now.toUtc().toIso8601String().substring(0, 10);
}

/// Whether this build has a backend at all. Screens use it to choose
/// between the "never online" wording and the "your files stay here" one.
final backendAvailableProvider = Provider<bool>(
  (ref) => ref.watch(appBackendProvider).isAvailable,
);
