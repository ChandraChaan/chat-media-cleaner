import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../backend/domain/feedback.dart';
import '../../backend/domain/remote_config.dart';
import '../domain/admin_backend.dart';
import '../domain/admin_stats.dart';

/// Where the person on the admin screen stands.
sealed class AdminGate {
  const AdminGate();
}

/// This build has no backend, so there is nothing to administer.
final class AdminUnavailable extends AdminGate {
  const AdminUnavailable();
}

final class AdminSignedOut extends AdminGate {
  const AdminSignedOut();
}

/// Signed in, but the backend does not list this account as an admin.
final class AdminNotAllowed extends AdminGate {
  const AdminNotAllowed(this.session);

  final AdminSession session;
}

final class AdminAllowed extends AdminGate {
  const AdminAllowed(this.session);

  final AdminSession session;
}

/// The console never retries by itself: a refusal by the security rules
/// would only be refused again, and every screen has its own retry button.
Duration? _noRetry(int retryCount, Object error) => null;

final adminGateControllerProvider =
    AsyncNotifierProvider.autoDispose<AdminGateController, AdminGate>(
      AdminGateController.new,
      retry: _noRetry,
    );

/// Sign-in and the admin check. Passing this gate only decides which
/// screen is drawn: every read and write behind it is checked again by the
/// security rules.
final class AdminGateController extends AsyncNotifier<AdminGate> {
  @override
  Future<AdminGate> build() async {
    final backend = ref.read(adminBackendProvider);
    if (!backend.isAvailable) return const AdminUnavailable();
    return _gate(await backend.current());
  }

  Future<void> signIn() => _run((backend) => backend.signIn());

  Future<void> signInForTesting(String email, String password) =>
      _run((backend) => backend.signInForTesting(email, password));

  /// Asks the backend again, with a fresh token, after access was granted.
  Future<void> checkAgain() => _run((backend) => backend.current());

  Future<void> signOut() => _run((backend) async {
    await backend.signOut();
    return null;
  });

  Future<void> _run(
    Future<AdminSession?> Function(AdminBackend backend) action,
  ) async {
    state = const AsyncLoading();
    final next = await AsyncValue.guard(
      () async => _gate(await action(ref.read(adminBackendProvider))),
    );
    if (!ref.mounted) return;
    state = next;
  }

  static AdminGate _gate(AdminSession? session) => switch (session) {
    null => const AdminSignedOut(),
    AdminSession(isAdmin: true) => AdminAllowed(session),
    _ => AdminNotAllowed(session),
  };
}

final adminOverviewControllerProvider =
    AsyncNotifierProvider.autoDispose<AdminOverviewController, AdminStats>(
      AdminOverviewController.new,
      retry: _noRetry,
    );

/// The numbers on the Overview tab.
final class AdminOverviewController extends AsyncNotifier<AdminStats> {
  @override
  Future<AdminStats> build() async {
    final installs = await ref.read(adminBackendProvider).installs();
    return AdminStats.compute(installs, now: ref.read(clockProvider)());
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final adminFeedbackControllerProvider =
    AsyncNotifierProvider.autoDispose<
      AdminFeedbackController,
      List<FeedbackItem>
    >(AdminFeedbackController.new, retry: _noRetry);

/// The feedback inbox. The changes throw a `BackendException` and leave
/// the list as it was when the backend refuses them.
final class AdminFeedbackController extends AsyncNotifier<List<FeedbackItem>> {
  @override
  Future<List<FeedbackItem>> build() =>
      ref.read(adminBackendProvider).feedback();

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> mark(
    FeedbackItem item, {
    required bool done,
    required String note,
  }) async {
    final clean = note.trim();
    final kept = clean.length <= FeedbackItem.maxNote
        ? clean
        : clean.substring(0, FeedbackItem.maxNote);
    await ref
        .read(adminBackendProvider)
        .updateFeedback(item.id, done: done, note: kept);
    if (!ref.mounted) return;
    state = AsyncData([
      for (final other in state.value ?? const <FeedbackItem>[])
        other.id == item.id ? other.copyWith(done: done, note: kept) : other,
    ]);
  }

  Future<void> delete(FeedbackItem item) async {
    await ref.read(adminBackendProvider).deleteFeedback(item.id);
    if (!ref.mounted) return;
    state = AsyncData([
      for (final other in state.value ?? const <FeedbackItem>[])
        if (other.id != item.id) other,
    ]);
  }
}

/// Why the remote settings were not saved.
enum ConfigProblem {
  /// The forced-update build is above the build said to be on Google Play:
  /// everyone would be told to update to a version that isn't there.
  minAboveLatest,

  /// The announcement has a body or a link but no title.
  noticeWithoutTitle,

  /// The link is not an https address.
  badLink,
}

/// The remote settings as typed on the App tab.
final class ConfigDraft {
  const ConfigDraft({
    required this.minBuild,
    required this.latestBuild,
    this.title = '',
    this.body = '',
    this.link = '',
  });

  final int minBuild;
  final int latestBuild;
  final String title;
  final String body;
  final String link;

  /// Raising the oldest build allowed locks people out until they update,
  /// so the screen asks first.
  bool blocksMoreThan(RemoteConfig previous) => minBuild > previous.minBuild;

  /// What is wrong with the draft, or null when it can be saved.
  ConfigProblem? get problem {
    if (minBuild > latestBuild) return ConfigProblem.minAboveLatest;
    final hasLink = link.trim().isNotEmpty;
    if (title.trim().isEmpty && (body.trim().isNotEmpty || hasLink)) {
      return ConfigProblem.noticeWithoutTitle;
    }
    if (hasLink && Announcement.parseLink(link) == null) {
      return ConfigProblem.badLink;
    }
    return null;
  }

  /// The settings to store. [previous] keeps the announcement's id when
  /// its words did not change, so people who closed it don't see it again;
  /// [now] makes the id of a new one.
  RemoteConfig toConfig({
    required RemoteConfig previous,
    required DateTime now,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      return RemoteConfig(minBuild: minBuild, latestBuild: latestBuild);
    }
    final link = Announcement.parseLink(this.link);
    final old = previous.notice;
    final unchanged =
        old != null &&
        old.title == cleanTitle &&
        old.body == body.trim() &&
        old.link == link;
    return RemoteConfig(
      minBuild: minBuild,
      latestBuild: latestBuild,
      notice: Announcement(
        id: unchanged ? old.id : '${now.toUtc().millisecondsSinceEpoch}',
        title: cleanTitle,
        body: body.trim(),
        link: link,
      ),
    );
  }
}

final adminConfigControllerProvider =
    AsyncNotifierProvider.autoDispose<AdminConfigController, RemoteConfig>(
      AdminConfigController.new,
      retry: _noRetry,
    );

/// The remote settings on the App tab.
final class AdminConfigController extends AsyncNotifier<RemoteConfig> {
  @override
  Future<RemoteConfig> build() => ref.read(adminBackendProvider).config();

  /// Stores [draft]. Returns what is wrong with it instead, if anything;
  /// throws a `BackendException` when the backend refuses.
  Future<ConfigProblem?> save(ConfigDraft draft) async {
    final problem = draft.problem;
    if (problem != null) return problem;
    final config = draft.toConfig(
      previous: await future,
      now: ref.read(clockProvider)(),
    );
    await ref.read(adminBackendProvider).saveConfig(config);
    if (!ref.mounted) return null;
    state = AsyncData(config);
    return null;
  }
}
