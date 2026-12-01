import 'package:chat_media_cleaner/app/providers.dart';
import 'package:chat_media_cleaner/features/admin/domain/admin_backend.dart';
import 'package:chat_media_cleaner/features/admin/presentation/admin_controller.dart';
import 'package:chat_media_cleaner/features/backend/domain/app_backend.dart';
import 'package:chat_media_cleaner/features/backend/domain/feedback.dart';
import 'package:chat_media_cleaner/features/backend/domain/install_record.dart';
import 'package:chat_media_cleaner/features/backend/domain/remote_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_backend.dart';

const _owner = AdminSession(
  uid: 'owner-uid',
  email: 'o@example.test',
  isAdmin: true,
);
const _guest = AdminSession(
  uid: 'guest-uid',
  email: 'g@example.test',
  isAdmin: false,
);
final _now = DateTime.utc(2026, 12, 1, 9);

FeedbackItem _note(String id, {bool done = false}) => FeedbackItem(
  id: id,
  installId: 'install-$id',
  at: _now,
  kind: FeedbackKind.idea,
  text: 'Note $id',
  lang: 'en',
  version: '1.3.0',
  build: 4,
  done: done,
);

ProviderContainer _container(FakeAdminBackend backend) {
  final container = ProviderContainer.test(
    overrides: [
      adminBackendProvider.overrideWithValue(backend),
      clockProvider.overrideWithValue(() => _now),
    ],
  );
  // The controllers are auto-dispose; keep them while the test runs.
  container
    ..listen(adminGateControllerProvider, (_, _) {})
    ..listen(adminOverviewControllerProvider, (_, _) {})
    ..listen(adminFeedbackControllerProvider, (_, _) {})
    ..listen(adminConfigControllerProvider, (_, _) {});
  return container;
}

void main() {
  group('gate', () {
    test('a build without a backend has no console', () async {
      final c = _container(FakeAdminBackend(isAvailable: false));
      expect(
        await c.read(adminGateControllerProvider.future),
        isA<AdminUnavailable>(),
      );
    });

    test('starts signed out, and stays so when sign-in is cancelled', () async {
      final backend = FakeAdminBackend(account: null);
      final c = _container(backend);
      expect(
        await c.read(adminGateControllerProvider.future),
        isA<AdminSignedOut>(),
      );
      await c.read(adminGateControllerProvider.notifier).signIn();
      expect(c.read(adminGateControllerProvider).value, isA<AdminSignedOut>());
    });

    test(
      'an account without access is told its id, then let in once granted',
      () async {
        final backend = FakeAdminBackend(account: _guest);
        final c = _container(backend);
        await c.read(adminGateControllerProvider.future);
        final gate = c.read(adminGateControllerProvider.notifier);

        await gate.signIn();
        final refused = c.read(adminGateControllerProvider).value;
        expect(refused, isA<AdminNotAllowed>());
        expect((refused! as AdminNotAllowed).session.uid, 'guest-uid');

        // The owner runs the grant script; "Check again" fetches a new token.
        backend.session = const AdminSession(uid: 'guest-uid', isAdmin: true);
        await gate.checkAgain();
        expect(c.read(adminGateControllerProvider).value, isA<AdminAllowed>());
      },
    );

    test(
      'an admin already signed in goes straight through, and can sign out',
      () async {
        final backend = FakeAdminBackend(session: _owner);
        final c = _container(backend);
        expect(
          await c.read(adminGateControllerProvider.future),
          isA<AdminAllowed>(),
        );
        await c.read(adminGateControllerProvider.notifier).signOut();
        expect(
          c.read(adminGateControllerProvider).value,
          isA<AdminSignedOut>(),
        );
        expect(backend.session, isNull);
      },
    );

    test('a failed sign-in is an error state, not a crash', () async {
      final backend = FakeAdminBackend();
      final c = _container(backend);
      await c.read(adminGateControllerProvider.future);
      backend.failure = const BackendOffline();
      await c.read(adminGateControllerProvider.notifier).signIn();
      expect(c.read(adminGateControllerProvider).error, isA<BackendOffline>());
    });
  });

  group('overview', () {
    test('turns install records into numbers', () async {
      final backend = FakeAdminBackend(
        session: _owner,
        installs: [
          InstallRecord(
            id: 'a',
            firstSeen: _now,
            lastSeen: _now,
            version: '1.3.0',
            build: 4,
            lang: 'en',
          ),
        ],
      );
      final stats = await _container(
        backend,
      ).read(adminOverviewControllerProvider.future);
      expect(stats.total, 1);
      expect(stats.activeToday, 1);
    });

    test(
      'an account that is not an admin gets an error, as the rules would give',
      () async {
        final c = _container(FakeAdminBackend(session: _guest));
        await expectLater(
          c.read(adminOverviewControllerProvider.future),
          throwsA(isA<BackendDenied>()),
        );
      },
    );
  });

  group('feedback', () {
    test('marks done with a trimmed note, and deletes', () async {
      final backend = FakeAdminBackend(
        session: _owner,
        feedback: [_note('1'), _note('2')],
      );
      final c = _container(backend);
      final items = await c.read(adminFeedbackControllerProvider.future);
      final controller = c.read(adminFeedbackControllerProvider.notifier);

      await controller.mark(items.first, done: true, note: '  fixed  ');
      expect(backend.feedbackItems.first.done, isTrue);
      expect(backend.feedbackItems.first.note, 'fixed');
      expect(c.read(adminFeedbackControllerProvider).value!.first.done, isTrue);

      await controller.delete(items.last);
      expect(backend.feedbackItems.map((f) => f.id), ['1']);
      expect(c.read(adminFeedbackControllerProvider).value!.map((f) => f.id), [
        '1',
      ]);
    });

    test('a refused change leaves the list as it was', () async {
      final backend = FakeAdminBackend(session: _owner, feedback: [_note('1')]);
      final c = _container(backend);
      final items = await c.read(adminFeedbackControllerProvider.future);
      backend.failure = const BackendDenied();
      await expectLater(
        c
            .read(adminFeedbackControllerProvider.notifier)
            .mark(items.single, done: true, note: ''),
        throwsA(isA<BackendDenied>()),
      );
      expect(
        c.read(adminFeedbackControllerProvider).value!.single.done,
        isFalse,
      );
    });
  });

  group('remote settings', () {
    test('a draft is checked before it is stored', () {
      expect(
        const ConfigDraft(minBuild: 5, latestBuild: 4).problem,
        ConfigProblem.minAboveLatest,
      );
      expect(
        const ConfigDraft(minBuild: 0, latestBuild: 4, body: 'text').problem,
        ConfigProblem.noticeWithoutTitle,
      );
      expect(
        const ConfigDraft(
          minBuild: 0,
          latestBuild: 4,
          title: 'T',
          link: 'http://example.com',
        ).problem,
        ConfigProblem.badLink,
      );
      expect(
        const ConfigDraft(
          minBuild: 4,
          latestBuild: 4,
          title: 'T',
          link: ' https://example.com ',
        ).problem,
        isNull,
      );
    });

    test('raising the oldest build allowed asks first', () {
      const stored = RemoteConfig(minBuild: 3, latestBuild: 4);
      expect(
        const ConfigDraft(minBuild: 4, latestBuild: 4).blocksMoreThan(stored),
        isTrue,
      );
      expect(
        const ConfigDraft(minBuild: 3, latestBuild: 5).blocksMoreThan(stored),
        isFalse,
      );
    });

    test('saves builds and a new announcement with a fresh id', () async {
      final backend = FakeAdminBackend(session: _owner);
      final c = _container(backend);
      await c.read(adminConfigControllerProvider.future);
      final problem = await c
          .read(adminConfigControllerProvider.notifier)
          .save(
            const ConfigDraft(
              minBuild: 3,
              latestBuild: 4,
              title: ' Hello ',
              body: ' New version ',
              link: 'https://example.com/news',
            ),
          );
      expect(problem, isNull);
      expect(
        backend.storedConfig,
        RemoteConfig(
          minBuild: 3,
          latestBuild: 4,
          notice: Announcement(
            id: '${_now.millisecondsSinceEpoch}',
            title: 'Hello',
            body: 'New version',
            link: Uri.parse('https://example.com/news'),
          ),
        ),
      );
      expect(c.read(adminConfigControllerProvider).value, backend.storedConfig);
    });

    test(
      'an unchanged announcement keeps its id; an empty title removes it',
      () async {
        const notice = Announcement(id: 'old', title: 'Hello', body: 'World');
        final backend = FakeAdminBackend(
          session: _owner,
          storedConfig: const RemoteConfig(latestBuild: 4, notice: notice),
        );
        final c = _container(backend);
        await c.read(adminConfigControllerProvider.future);
        final controller = c.read(adminConfigControllerProvider.notifier);

        await controller.save(
          const ConfigDraft(
            minBuild: 0,
            latestBuild: 5,
            title: 'Hello',
            body: 'World',
          ),
        );
        expect(backend.storedConfig.notice, notice);
        expect(backend.storedConfig.latestBuild, 5);

        await controller.save(const ConfigDraft(minBuild: 0, latestBuild: 5));
        expect(backend.storedConfig.notice, isNull);
      },
    );

    test('a bad draft is not sent to the backend', () async {
      const stored = RemoteConfig(latestBuild: 4);
      final backend = FakeAdminBackend(session: _owner, storedConfig: stored);
      final c = _container(backend);
      await c.read(adminConfigControllerProvider.future);
      final problem = await c
          .read(adminConfigControllerProvider.notifier)
          .save(const ConfigDraft(minBuild: 9, latestBuild: 4));
      expect(problem, ConfigProblem.minAboveLatest);
      expect(backend.storedConfig, stored);
    });
  });
}
