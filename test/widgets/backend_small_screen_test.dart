import 'package:chat_media_cleaner/core/app_info.dart';
import 'package:chat_media_cleaner/features/admin/domain/admin_backend.dart';
import 'package:chat_media_cleaner/features/admin/presentation/admin_screen.dart';
import 'package:chat_media_cleaner/features/backend/domain/feedback.dart';
import 'package:chat_media_cleaner/features/backend/domain/install_record.dart';
import 'package:chat_media_cleaner/features/backend/domain/remote_config.dart';
import 'package:chat_media_cleaner/features/backend/presentation/feedback_screen.dart';
import 'package:chat_media_cleaner/features/backend/presentation/update_required_screen.dart';
import 'package:chat_media_cleaner/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_backend.dart';
import '../support/test_app.dart';

final _now = DateTime.utc(2026, 10, 27, 12);

/// Pumps [screen] alone on a 320 dp wide phone with the system text at
/// 200%, the smallest layout the app supports.
Future<void> _pumpSmall(WidgetTester tester, TestApp app, Widget screen) async {
  tester.view
    ..physicalSize = const Size(320, 640)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    app.wrap(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the feedback form fits', (tester) async {
    final app = TestApp(backend: FakeAppBackend());
    await _pumpSmall(tester, app, const FeedbackScreen());
    expect(find.byKey(const Key('feedback-text')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('feedback-send')),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the forced-update screen fits', (tester) async {
    final app = TestApp(
      backend: FakeAppBackend(
        config: const RemoteConfig(
          minBuild: appBuild + 1,
          latestBuild: appBuild + 1,
        ),
      ),
    );
    await _pumpSmall(tester, app, const UpdateRequiredScreen());
    expect(find.text('Update needed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the console fits: sign-in, refusal and all three tabs', (
    tester,
  ) async {
    final admin = FakeAdminBackend(
      offersTestSignIn: true,
      account: const AdminSession(
        uid: 'Bi8VGy8DNyJnk8rdbAmB1re153rL',
        email: 'a-rather-long-address@example.test',
        isAdmin: false,
      ),
      installs: [
        for (var i = 0; i < 12; i++)
          InstallRecord(
            id: 'i$i',
            firstSeen: _now.subtract(Duration(days: i * 3)),
            lastSeen: _now.subtract(Duration(days: i)),
            version: '1.${i % 3}.0',
            build: 3 + i % 3,
            lang: const ['en', 'hi', 'te', 'ta'][i % 4],
          ),
      ],
      feedback: [
        FeedbackItem(
          id: '1',
          installId: 'i1',
          at: _now,
          kind: FeedbackKind.problem,
          text: 'The scan stops at 80% and never finishes on my phone.',
          lang: 'hi',
          version: '1.3.0',
          build: 4,
          note: 'Looking into it',
        ),
      ],
    );
    final app = TestApp(backend: FakeAppBackend(), admin: admin);
    await _pumpSmall(tester, app, const AdminScreen());
    expect(find.byKey(const Key('admin-test-sign-in')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tap(tester, const Key('admin-sign-in'));
    expect(find.text('Not an admin'), findsOneWidget);
    expect(tester.takeException(), isNull);

    admin.session = const AdminSession(uid: 'owner', isAdmin: true);
    await _tap(tester, const Key('admin-check-again'));
    expect(find.byKey(const Key('admin-overview')), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('admin-overview')),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('admin-tab-feedback')));
    await tester.pumpAndSettle();
    expect(find.textContaining('The scan stops'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('admin-tab-app')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('admin-config')),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('admin-save')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
