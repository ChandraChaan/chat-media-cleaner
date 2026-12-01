import 'package:chat_media_cleaner/core/app_info.dart';
import 'package:chat_media_cleaner/features/admin/domain/admin_backend.dart';
import 'package:chat_media_cleaner/features/backend/domain/app_backend.dart';
import 'package:chat_media_cleaner/features/backend/domain/feedback.dart';
import 'package:chat_media_cleaner/features/backend/domain/install_record.dart';
import 'package:chat_media_cleaner/features/backend/domain/remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_backend.dart';
import '../support/test_app.dart';

const _owner = AdminSession(
  uid: 'owner-uid',
  email: 'owner@example.test',
  isAdmin: true,
);
const _guest = AdminSession(
  uid: 'guest-uid',
  email: 'guest@example.test',
  isAdmin: false,
);

/// The time TestApp pins the clock to.
final _now = DateTime.utc(2026, 10, 27, 12);

InstallRecord _install(
  String id, {
  int firstDaysAgo = 0,
  int lastDaysAgo = 0,
  String version = '1.3.0',
  int build = 4,
  String lang = 'en',
}) => InstallRecord(
  id: id,
  firstSeen: _now.subtract(Duration(days: firstDaysAgo)),
  lastSeen: _now.subtract(Duration(days: lastDaysAgo)),
  version: version,
  build: build,
  lang: lang,
);

FeedbackItem _note(String id, String text, {bool done = false}) => FeedbackItem(
  id: id,
  installId: 'install-$id',
  at: _now,
  kind: FeedbackKind.problem,
  text: text,
  lang: 'hi',
  version: '1.3.0',
  build: 4,
  done: done,
);

/// Settings, then seven taps on the version line.
Future<void> _openConsole(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
  final version = find.byKey(const Key('version'));
  await tester.scrollUntilVisible(version, 200);
  await tester.pumpAndSettle();
  for (var i = 0; i < 7; i++) {
    await tester.tap(version);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

TestApp _app(FakeAdminBackend admin) => TestApp(
  backend: FakeAppBackend(),
  admin: admin,
  // Already answered, so the home screen is quiet.
  backendPrefs: MemoryBackendPrefsStore(const BackendPrefs(shareUsage: false)),
);

void main() {
  testWidgets(
    'six taps on the version do nothing; the seventh opens the console',
    (tester) async {
      final app = _app(FakeAdminBackend());
      await app.pump(tester);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final version = find.byKey(const Key('version'));
      await tester.scrollUntilVisible(version, 200);
      await tester.pumpAndSettle();
      for (var i = 0; i < 6; i++) {
        await tester.tap(version);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('Owner console'), findsNothing);
      await tester.tap(version);
      await tester.pumpAndSettle();
      expect(find.text('Sign in with Google'), findsOneWidget);
    },
  );

  testWidgets('a build without a backend says the console is not there', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    await _openConsole(tester);
    expect(find.textContaining('This build has no backend'), findsOneWidget);
    expect(find.byKey(const Key('admin-sign-in')), findsNothing);
  });

  testWidgets('an account without access sees its id and no data', (
    tester,
  ) async {
    final admin = FakeAdminBackend(
      account: _guest,
      installs: [_install('a')],
      feedback: [_note('1', 'Private words')],
    );
    final app = _app(admin);
    await app.pump(tester);
    await _openConsole(tester);
    await tester.tap(find.byKey(const Key('admin-sign-in')));
    await tester.pumpAndSettle();

    expect(find.text('Not an admin'), findsOneWidget);
    expect(find.text('Account id: guest-uid'), findsOneWidget);
    expect(find.text('guest@example.test'), findsOneWidget);
    expect(find.byKey(const Key('admin-overview')), findsNothing);
    expect(find.text('Private words'), findsNothing);

    // Access is granted outside the app; "Check again" then lets them in.
    admin.session = const AdminSession(uid: 'guest-uid', isAdmin: true);
    await tester.tap(find.byKey(const Key('admin-check-again')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('admin-overview')), findsOneWidget);
  });

  testWidgets('signing out returns to the sign-in page', (tester) async {
    final admin = FakeAdminBackend(session: _owner);
    final app = _app(admin);
    await app.pump(tester);
    await _openConsole(tester);
    expect(find.byKey(const Key('admin-overview')), findsOneWidget);
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('admin-sign-in')), findsOneWidget);
    expect(admin.session, isNull);
  });

  testWidgets('the emulator sign-in is offered only when the backend says so', (
    tester,
  ) async {
    final admin = FakeAdminBackend(offersTestSignIn: true);
    final app = _app(admin);
    await app.pump(tester);
    await _openConsole(tester);
    await tester.enterText(
      find.byKey(const Key('admin-test-email')),
      ' owner@example.test ',
    );
    await tester.enterText(
      find.byKey(const Key('admin-test-password')),
      'emulator-only',
    );
    final button = find.byKey(const Key('admin-test-sign-in'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(admin.testSignIns.single, ('owner@example.test', 'emulator-only'));
    expect(find.byKey(const Key('admin-overview')), findsOneWidget);
  });

  testWidgets('a sign-in that fails shows an error with a retry', (
    tester,
  ) async {
    final admin = FakeAdminBackend();
    final app = _app(admin);
    await app.pump(tester);
    await _openConsole(tester);
    admin.failure = const BackendOffline();
    await tester.tap(find.byKey(const Key('admin-sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);

    admin.failure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('admin-sign-in')), findsOneWidget);
  });

  group('overview', () {
    testWidgets('shows installs, active users, versions and languages', (
      tester,
    ) async {
      final app = _app(
        FakeAdminBackend(
          session: _owner,
          installs: [
            _install('a'),
            _install('b', firstDaysAgo: 3, lang: 'hi'),
            _install(
              'c',
              firstDaysAgo: 40,
              lastDaysAgo: 35,
              version: '1.2.0',
              build: 3,
            ),
          ],
        ),
      );
      await app.pump(tester);
      await _openConsole(tester);

      Finder tile(String label, String value) => find.descendant(
        of: find.ancestor(of: find.text(label), matching: find.byType(Card)),
        matching: find.text(value),
      );

      expect(tile('Installs', '3'), findsOneWidget);
      expect(tile('New today', '1'), findsOneWidget);
      expect(tile('New, 7 days', '2'), findsOneWidget);
      expect(tile('Active today', '2'), findsOneWidget);
      expect(tile('Not seen for 30+ days', '1'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('hi'),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('admin-overview')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Phone language'), findsOneWidget);
      expect(find.text('1.3.0 (4)'), findsOneWidget);
      expect(find.text('1.2.0 (3)'), findsOneWidget);
      expect(find.text('hi'), findsOneWidget);
    });

    testWidgets('says so when no install has reported yet', (tester) async {
      final app = _app(FakeAdminBackend(session: _owner));
      await app.pump(tester);
      await _openConsole(tester);
      expect(find.text('No install has reported yet.'), findsOneWidget);
    });

    testWidgets('shows an error with a retry when the read is refused', (
      tester,
    ) async {
      final admin = FakeAdminBackend(
        session: _owner,
        installs: [_install('a')],
      );
      final app = _app(admin);
      await app.pump(tester);
      await _openConsole(tester);
      // The gate has passed; now the rules refuse the next read.
      admin.failure = const BackendDenied();
      await tester.tap(find.byKey(const Key('admin-tab-feedback')));
      await tester.pumpAndSettle();
      expect(find.textContaining("That didn't work"), findsOneWidget);

      admin.failure = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin-feedback')), findsOneWidget);
    });
  });

  group('feedback', () {
    testWidgets('lists open notes, marks one done with a note, deletes one', (
      tester,
    ) async {
      final admin = FakeAdminBackend(
        session: _owner,
        feedback: [
          _note('1', 'Scan stops at 80%'),
          _note('2', 'Add a dark theme'),
          _note('3', 'Old and handled', done: true),
        ],
      );
      final app = _app(admin);
      await app.pump(tester);
      await _openConsole(tester);
      await tester.tap(find.byKey(const Key('admin-tab-feedback')));
      await tester.pumpAndSettle();

      expect(find.text('Open (2)'), findsOneWidget);
      expect(find.text('Done (1)'), findsOneWidget);
      expect(find.text('Scan stops at 80%'), findsOneWidget);
      expect(find.text('Old and handled'), findsNothing);
      expect(find.textContaining('1.3.0 (4) · hi'), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('admin-note-1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('admin-note-field')),
        'Fixed in 1.3.1',
      );
      await tester.tap(find.byKey(const Key('admin-note-save')));
      await tester.pumpAndSettle();
      expect(find.text('Note: Fixed in 1.3.1'), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin-done-1')));
      await tester.pumpAndSettle();
      expect(admin.feedbackItems.first.done, isTrue);
      expect(admin.feedbackItems.first.note, 'Fixed in 1.3.1');
      expect(find.text('Scan stops at 80%'), findsNothing);
      expect(find.text('Open (1)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin-delete-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('admin-delete-confirm')));
      await tester.pumpAndSettle();
      expect(admin.feedbackItems.map((f) => f.id), ['1', '3']);
      expect(find.text('Nothing here.'), findsOneWidget);

      await tester.tap(find.text('Done (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Old and handled'), findsOneWidget);
      expect(find.text('Reopen'), findsNWidgets(2));
    });

    testWidgets('says so when a change is refused', (tester) async {
      final admin = FakeAdminBackend(
        session: _owner,
        feedback: [_note('1', 'Scan stops at 80%')],
      );
      final app = _app(admin);
      await app.pump(tester);
      await _openConsole(tester);
      await tester.tap(find.byKey(const Key('admin-tab-feedback')));
      await tester.pumpAndSettle();

      admin.failure = const BackendDenied();
      await tester.tap(find.byKey(const Key('admin-done-1')));
      await tester.pumpAndSettle();
      expect(find.textContaining("That didn't work"), findsOneWidget);
      expect(find.text('Scan stops at 80%'), findsOneWidget);
    });
  });

  group('remote settings', () {
    Future<void> openAppTab(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('admin-tab-app')));
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      final button = find.byKey(const Key('admin-save'));
      await tester.scrollUntilVisible(
        button,
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('admin-config')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('saves the build on Google Play and an announcement', (
      tester,
    ) async {
      final admin = FakeAdminBackend(session: _owner);
      final app = _app(admin);
      await app.pump(tester);
      await _openConsole(tester);
      await openAppTab(tester);
      expect(find.text('This phone runs build $appBuild.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('admin-latest-build')), '5');
      await tester.enterText(
        find.byKey(const Key('admin-notice-title')),
        'Telugu is here',
      );
      await save(tester);

      expect(find.text('Saved.'), findsOneWidget);
      expect(admin.storedConfig.latestBuild, 5);
      expect(admin.storedConfig.minBuild, 0);
      expect(admin.storedConfig.notice?.title, 'Telugu is here');
    });

    testWidgets('asks before blocking older builds', (tester) async {
      final admin = FakeAdminBackend(
        session: _owner,
        storedConfig: const RemoteConfig(latestBuild: 5),
      );
      final app = _app(admin);
      await app.pump(tester);
      await _openConsole(tester);
      await openAppTab(tester);

      await tester.enterText(find.byKey(const Key('admin-min-build')), '5');
      await save(tester);
      expect(find.text('Block older builds?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(admin.storedConfig.minBuild, 0);

      await save(tester);
      await tester.tap(find.byKey(const Key('admin-block-confirm')));
      await tester.pumpAndSettle();
      expect(admin.storedConfig.minBuild, 5);
    });

    testWidgets('refuses to block builds newer than the one on Google Play', (
      tester,
    ) async {
      final admin = FakeAdminBackend(
        session: _owner,
        storedConfig: const RemoteConfig(latestBuild: 4),
      );
      final app = _app(admin);
      await app.pump(tester);
      await _openConsole(tester);
      await openAppTab(tester);

      await tester.enterText(find.byKey(const Key('admin-min-build')), '9');
      await save(tester);
      expect(find.textContaining("can't be above"), findsOneWidget);
      expect(find.text('Block older builds?'), findsNothing);
      expect(admin.storedConfig.minBuild, 0);
    });
  });
}
