import 'package:chat_media_cleaner/features/settings/presentation/settings_screen.dart';
import 'package:chat_media_cleaner/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// Pumps the settings screen alone at [width] dp with the system text
/// scaled by [textScale].
Future<void> _pumpSettings(
  WidgetTester tester,
  TestApp app, {
  required double width,
  required double textScale,
}) async {
  tester.view
    ..physicalSize = Size(width, 640)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    app.wrap(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the choice rows fit a narrow phone with large text', (
    tester,
  ) async {
    final app = TestApp();
    await _pumpSettings(tester, app, width: 320, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Keep deleted files for'), findsOneWidget);
    expect(find.text('7 days'), findsOneWidget);

    // The whole screen scrolls without a layout error.
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a choice can still be changed there', (tester) async {
    final app = TestApp();
    await _pumpSettings(tester, app, width: 320, textScale: 2);
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 days').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(app.settings.settings.trashDays, 30);
  });

  testWidgets('with room to spare the choice sits beside its title', (
    tester,
  ) async {
    final app = TestApp();
    // The test font is about twice as wide as a real one, so this stands
    // for an ordinary phone.
    await _pumpSettings(tester, app, width: 720, textScale: 1);
    final title = tester.getRect(find.text('Keep deleted files for'));
    final choice = tester.getRect(find.text('7 days'));
    expect(choice.left, greaterThan(title.right));
    expect(choice.center.dy, closeTo(title.center.dy, 4));
  });
}
