import 'package:chat_media_cleaner/core/app_info.dart';
import 'package:chat_media_cleaner/features/backend/domain/app_backend.dart';
import 'package:chat_media_cleaner/features/backend/domain/feedback.dart';
import 'package:chat_media_cleaner/features/backend/domain/remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_backend.dart';
import '../support/test_app.dart';

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('a build without a backend', () {
    testWidgets('promises no internet permission and offers nothing online', (
      tester,
    ) async {
      final app = TestApp();
      await app.pump(tester);
      expect(find.text('Help improve the app?'), findsNothing);

      await _openSettings(tester);
      await _show(tester, find.byKey(const Key('version')));
      expect(find.textContaining('No internet permission'), findsOneWidget);
      expect(find.byKey(const Key('share-usage')), findsNothing);
      expect(find.byKey(const Key('send-feedback')), findsNothing);
      expect(find.byKey(const Key('delete-my-data')), findsNothing);
      expect(find.text('Version $appVersion ($appBuild)'), findsOneWidget);
      expect(app.backend.fetches, 0);
    });
  });

  group('a build with a backend', () {
    testWidgets('no longer claims to have no internet permission', (
      tester,
    ) async {
      final app = TestApp(sources: const [], backend: FakeAppBackend());
      await app.pump(tester);
      await tester.scrollUntilVisible(
        find.textContaining('never leave your phone'),
        200,
      );
      expect(find.textContaining('No internet permission'), findsNothing);
    });

    testWidgets('asks once about statistics; yes reports the install', (
      tester,
    ) async {
      final app = TestApp(backend: FakeAppBackend(), language: 'te');
      await app.pump(tester);
      expect(find.text('Help improve the app?'), findsOneWidget);
      expect(app.backend.reports, isEmpty);

      await tester.tap(find.byKey(const Key('usage-yes')));
      await tester.pumpAndSettle();
      expect(find.text('Help improve the app?'), findsNothing);
      expect(app.backend.reports.single.lang, 'te');
      expect(app.backend.reports.single.build, appBuild);
      expect(app.backendPrefs.prefs.shareUsage, isTrue);
    });

    testWidgets('no thanks reports nothing and can be changed in Settings', (
      tester,
    ) async {
      final app = TestApp(backend: FakeAppBackend());
      await app.pump(tester);
      await tester.tap(find.byKey(const Key('usage-no')));
      await tester.pumpAndSettle();
      expect(find.text('Help improve the app?'), findsNothing);
      expect(app.backend.reports, isEmpty);

      await _openSettings(tester);
      final toggle = find.byKey(const Key('share-usage'));
      await _show(tester, toggle);
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      expect(find.textContaining('No internet permission'), findsNothing);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
      expect(app.backend.reports, hasLength(1));

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(app.backendPrefs.prefs.shareUsage, isFalse);
      expect(app.backend.reports, hasLength(1));
    });

    testWidgets('sends feedback with nothing but the typed text', (
      tester,
    ) async {
      final app = TestApp(backend: FakeAppBackend());
      await app.pump(tester);
      await _openSettings(tester);
      await _show(tester, find.byKey(const Key('send-feedback')));
      await tester.tap(find.byKey(const Key('send-feedback')));
      await tester.pumpAndSettle();

      final send = find.byKey(const Key('feedback-send'));
      expect(tester.widget<FilledButton>(send).onPressed, isNull);

      await tester.tap(find.byKey(const Key('feedback-problem')));
      await tester.enterText(
        find.byKey(const Key('feedback-text')),
        'The scan never ends',
      );
      await tester.pump();
      await tester.tap(send);
      await tester.pumpAndSettle();

      final (draft, from) = app.backend.feedback.single;
      expect(draft.kind, FeedbackKind.problem);
      expect(draft.text, 'The scan never ends');
      expect(from.version, appVersion);
      expect(find.text('Thank you. Your feedback was sent.'), findsOneWidget);
      expect(find.byKey(const Key('feedback-text')), findsNothing);
    });

    testWidgets('keeps the feedback on screen when it could not be sent', (
      tester,
    ) async {
      final app = TestApp(backend: FakeAppBackend());
      await app.pump(tester);
      await _openSettings(tester);
      await _show(tester, find.byKey(const Key('send-feedback')));
      await tester.tap(find.byKey(const Key('send-feedback')));
      await tester.pumpAndSettle();

      app.backend.failure = const BackendOffline();
      await tester.enterText(find.byKey(const Key('feedback-text')), 'Hello');
      await tester.pump();
      await tester.tap(find.byKey(const Key('feedback-send')));
      await tester.pumpAndSettle();

      expect(find.textContaining('No connection'), findsOneWidget);
      expect(find.text('Hello'), findsOneWidget);
      expect(app.backend.feedback, isEmpty);
    });

    testWidgets('deletes my statistics after asking, and turns sharing off', (
      tester,
    ) async {
      final app = TestApp(
        backend: FakeAppBackend(),
        backendPrefs: MemoryBackendPrefsStore(
          const BackendPrefs(shareUsage: true, lastReportDay: '2026-10-27'),
        ),
      );
      await app.pump(tester);
      await _openSettings(tester);
      await _show(tester, find.byKey(const Key('delete-my-data')));
      await tester.tap(find.byKey(const Key('delete-my-data')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-my-data-confirm')));
      await tester.pumpAndSettle();

      expect(app.backend.deletes, 1);
      expect(app.backendPrefs.prefs.shareUsage, isFalse);
      expect(find.text('Deleted. Sharing is now off.'), findsOneWidget);
    });

    testWidgets('a retired build only offers the update', (tester) async {
      final app = TestApp(
        backend: FakeAppBackend(
          config: const RemoteConfig(
            minBuild: appBuild + 1,
            latestBuild: appBuild + 1,
          ),
        ),
      );
      await app.pump(tester);
      expect(find.text('Update needed'), findsOneWidget);
      expect(find.byKey(const Key('scan')), findsNothing);
      expect(find.byTooltip('Settings'), findsNothing);

      await tester.tap(find.byKey(const Key('update-required')));
      await tester.pumpAndSettle();
      expect(app.openedLinks.single, playStoreUri);
    });

    testWidgets('a forced update still holds without a connection', (
      tester,
    ) async {
      final app = TestApp(
        backend: FakeAppBackend()..failure = const BackendOffline(),
        backendPrefs: MemoryBackendPrefsStore(
          const BackendPrefs(
            config: RemoteConfig(
              minBuild: appBuild + 1,
              latestBuild: appBuild + 1,
            ),
          ),
        ),
      );
      await app.pump(tester);
      expect(find.text('Update needed'), findsOneWidget);
    });

    testWidgets('suggests a newer version without getting in the way', (
      tester,
    ) async {
      final app = TestApp(
        backend: FakeAppBackend(
          config: const RemoteConfig(latestBuild: appBuild + 1),
        ),
        backendPrefs: MemoryBackendPrefsStore(
          const BackendPrefs(shareUsage: false),
        ),
      );
      await app.pump(tester);
      expect(find.text('A newer version is available'), findsOneWidget);
      expect(find.byKey(const Key('scan')), findsOneWidget);
      await tester.tap(find.byKey(const Key('update-available')));
      await tester.pumpAndSettle();
      expect(app.openedLinks.single, playStoreUri);
    });

    testWidgets('shows the announcement until it is closed', (tester) async {
      final link = Uri.parse('https://example.com/news');
      final app = TestApp(
        backend: FakeAppBackend(
          config: RemoteConfig(
            notice: Announcement(
              id: 'n1',
              title: 'Telugu is here',
              body: 'Change the language in Settings.',
              link: link,
            ),
          ),
        ),
        backendPrefs: MemoryBackendPrefsStore(
          const BackendPrefs(shareUsage: false),
        ),
      );
      await app.pump(tester);
      expect(find.text('Telugu is here'), findsOneWidget);
      expect(find.text('Change the language in Settings.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('notice-open')));
      await tester.pumpAndSettle();
      expect(app.openedLinks.single, link);

      await tester.tap(find.byTooltip('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.text('Telugu is here'), findsNothing);
      expect(app.backendPrefs.prefs.dismissedNotice, 'n1');
    });

    testWidgets('the notices fit a narrow phone with large text', (
      tester,
    ) async {
      final app = TestApp(
        backend: FakeAppBackend(
          config: const RemoteConfig(
            latestBuild: appBuild + 1,
            notice: Announcement(
              id: 'n1',
              title: 'A fairly long announcement title that wraps',
              body: 'Body text that also needs a few lines to be read.',
            ),
          ),
        ),
      );
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();
      expect(find.text('Help improve the app?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
