import 'package:chat_media_cleaner/app/providers.dart';
import 'package:chat_media_cleaner/core/app_info.dart';
import 'package:chat_media_cleaner/features/backend/domain/app_backend.dart';
import 'package:chat_media_cleaner/features/backend/domain/feedback.dart';
import 'package:chat_media_cleaner/features/backend/domain/install_record.dart';
import 'package:chat_media_cleaner/features/backend/domain/remote_config.dart';
import 'package:chat_media_cleaner/features/backend/presentation/backend_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_backend.dart';

const _report = InstallReport(version: appVersion, build: appBuild, lang: 'hi');

final class _Harness {
  _Harness({FakeAppBackend? backend, BackendPrefs prefs = const BackendPrefs()})
    : backend = backend ?? FakeAppBackend(),
      store = MemoryBackendPrefsStore(prefs);

  final FakeAppBackend backend;
  final MemoryBackendPrefsStore store;
  DateTime now = DateTime.utc(2026, 12, 1, 9);

  late final container = ProviderContainer.test(
    overrides: [
      appBackendProvider.overrideWithValue(backend),
      backendPrefsStoreProvider.overrideWithValue(store),
      clockProvider.overrideWithValue(() => now),
      deviceLanguageProvider.overrideWithValue(() => 'hi'),
    ],
  );

  BackendController get controller =>
      container.read(backendControllerProvider.notifier);

  /// Starts the controller and lets its first sync finish.
  Future<BackendState> start() async {
    // Keeps the provider alive, as the app's root widget does.
    container.listen(backendControllerProvider, (_, _) {});
    await container.read(backendControllerProvider.future);
    await settle();
    return state;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  BackendState get state =>
      container.read(backendControllerProvider).requireValue;
}

void main() {
  test('a build without a backend does nothing at all', () async {
    final h = _Harness(
      backend: FakeAppBackend.offline(),
      // Even an old answer on the phone changes nothing.
      prefs: const BackendPrefs(
        shareUsage: true,
        config: RemoteConfig(minBuild: 999, latestBuild: 999),
      ),
    );
    final state = await h.start();
    expect(state, BackendState.offline);
    expect(state.update, UpdateState.none);
    expect(state.asksAboutUsage, isFalse);
    expect(h.backend.fetches, 0);
    expect(h.backend.reports, isEmpty);
  });

  test('nothing is reported until the user has answered', () async {
    final h = _Harness();
    final state = await h.start();
    expect(state.asksAboutUsage, isTrue);
    expect(h.backend.fetches, 1);
    expect(h.backend.reports, isEmpty);
  });

  test(
    'saying yes reports the install once, with version and language only',
    () async {
      final h = _Harness();
      await h.start();
      await h.controller.setShareUsage(true);
      expect(h.backend.reports, [_report]);
      expect(h.state.shareUsage, isTrue);
      expect(h.state.asksAboutUsage, isFalse);
      expect(h.store.prefs.lastReportDay, '2026-12-01');
    },
  );

  test('saying no reports nothing, now or later', () async {
    final h = _Harness();
    await h.start();
    await h.controller.setShareUsage(false);
    expect(h.backend.reports, isEmpty);
    expect(h.store.prefs.shareUsage, isFalse);

    final again = _Harness(backend: h.backend, prefs: h.store.prefs);
    final state = await again.start();
    expect(state.asksAboutUsage, isFalse);
    expect(h.backend.reports, isEmpty);
  });

  test('reports at most once a day', () async {
    final backend = FakeAppBackend();
    final first = _Harness(
      backend: backend,
      prefs: const BackendPrefs(shareUsage: true),
    );
    await first.start();
    expect(backend.reports, hasLength(1));

    // Opened again the same day (UTC).
    final sameDay = _Harness(backend: backend, prefs: first.store.prefs)
      ..now = DateTime.utc(2026, 12, 1, 23, 59);
    await sameDay.start();
    expect(backend.reports, hasLength(1));

    final nextDay = _Harness(backend: backend, prefs: first.store.prefs)
      ..now = DateTime.utc(2026, 12, 2, 0, 1);
    await nextDay.start();
    expect(backend.reports, hasLength(2));
    expect(nextDay.store.prefs.lastReportDay, '2026-12-02');
  });

  test('a failed report is tried again the next time', () async {
    final backend = FakeAppBackend()..failure = const BackendOffline();
    final h = _Harness(
      backend: backend,
      prefs: const BackendPrefs(shareUsage: true),
    );
    await h.start();
    expect(backend.reports, isEmpty);
    expect(h.store.prefs.lastReportDay, isNull);

    backend.failure = null;
    final again = _Harness(backend: backend, prefs: h.store.prefs);
    await again.start();
    expect(backend.reports, hasLength(1));
  });

  test(
    'fetches the remote settings and keeps them for offline starts',
    () async {
      const config = RemoteConfig(
        minBuild: appBuild + 1,
        latestBuild: appBuild + 1,
      );
      final backend = FakeAppBackend(config: config);
      final h = _Harness(backend: backend);
      final state = await h.start();
      expect(state.update, UpdateState.required);
      expect(h.store.prefs.config, config);

      // The next start has no connection: the forced update still holds.
      backend.failure = const BackendOffline();
      final offline = _Harness(backend: backend, prefs: h.store.prefs);
      expect((await offline.start()).update, UpdateState.required);
    },
  );

  test('fresh settings replace the cached ones', () async {
    final h = _Harness(
      backend: FakeAppBackend(),
      prefs: const BackendPrefs(
        config: RemoteConfig(minBuild: appBuild + 1, latestBuild: appBuild + 1),
      ),
    );
    final state = await h.start();
    expect(state.update, UpdateState.none);
    expect(h.store.prefs.config, RemoteConfig.none);
  });

  test('a newer build on Google Play is only a suggestion', () async {
    final h = _Harness(
      backend: FakeAppBackend(
        config: const RemoteConfig(latestBuild: appBuild + 2),
      ),
    );
    expect((await h.start()).update, UpdateState.available);
  });

  test('a dismissed announcement stays gone until a new one comes', () async {
    const first = Announcement(id: 'n1', title: 'Hello', body: 'World');
    final backend = FakeAppBackend(config: const RemoteConfig(notice: first));
    final h = _Harness(backend: backend);
    expect((await h.start()).notice, first);

    await h.controller.dismissNotice();
    expect(h.state.notice, isNull);
    expect(h.store.prefs.dismissedNotice, 'n1');

    const second = Announcement(id: 'n2', title: 'Again', body: '');
    backend.config = const RemoteConfig(notice: second);
    final later = _Harness(backend: backend, prefs: h.store.prefs);
    expect((await later.start()).notice, second);
  });

  test(
    'feedback carries what was typed, the version and the language',
    () async {
      final h = _Harness();
      await h.start();
      const draft = FeedbackDraft(kind: FeedbackKind.problem, text: 'It froze');
      await h.controller.sendFeedback(draft);
      final (sent, from) = h.backend.feedback.single;
      expect(sent, same(draft));
      expect(from, _report);
    },
  );

  test('feedback failures reach the screen as typed errors', () async {
    final h = _Harness();
    await h.start();
    h.backend.failure = const BackendOffline();
    await expectLater(
      h.controller.sendFeedback(
        const FeedbackDraft(kind: FeedbackKind.idea, text: 'x'),
      ),
      throwsA(isA<BackendOffline>()),
    );
  });

  test('deleting my data also turns sharing off', () async {
    final h = _Harness(prefs: const BackendPrefs(shareUsage: true));
    await h.start();
    await h.controller.deleteMyData();
    expect(h.backend.deletes, 1);
    expect(h.state.shareUsage, isFalse);
    expect(h.store.prefs.lastReportDay, isNull);
  });

  test('when deleting fails, sharing stays as it was', () async {
    final h = _Harness(prefs: const BackendPrefs(shareUsage: true));
    await h.start();
    h.backend.failure = const BackendOffline();
    await expectLater(
      h.controller.deleteMyData(),
      throwsA(isA<BackendOffline>()),
    );
    expect(h.state.shareUsage, isTrue);
  });
}
