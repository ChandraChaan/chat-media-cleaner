import 'package:chat_media_cleaner/features/backend/domain/feedback.dart';
import 'package:chat_media_cleaner/features/backend/domain/remote_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RemoteConfig', () {
    test('decides between no update, a newer version and a forced one', () {
      const config = RemoteConfig(minBuild: 3, latestBuild: 5);
      expect(config.updateFor(2), UpdateState.required);
      expect(config.updateFor(3), UpdateState.available);
      expect(config.updateFor(4), UpdateState.available);
      expect(config.updateFor(5), UpdateState.none);
      expect(config.updateFor(9), UpdateState.none);
      expect(RemoteConfig.none.updateFor(1), UpdateState.none);
    });

    test('survives a round trip through a map', () {
      final config = RemoteConfig(
        minBuild: 2,
        latestBuild: 4,
        notice: Announcement(
          id: 'n1',
          title: 'Hello',
          body: 'A new version is out.',
          link: Uri.parse('https://example.com/news'),
        ),
      );
      expect(RemoteConfig.fromMap(config.toMap()), config);
      expect(
        RemoteConfig.fromMap(RemoteConfig.none.toMap()),
        RemoteConfig.none,
      );
    });

    test('a damaged document restricts nothing', () {
      final config = RemoteConfig.fromMap({
        'minBuild': '99',
        'latestBuild': -4,
        'notice': 'not a map',
      });
      expect(config, RemoteConfig.none);
      expect(config.updateFor(1), UpdateState.none);
    });

    test('copyWith can remove the announcement', () {
      const config = RemoteConfig(
        latestBuild: 4,
        notice: Announcement(id: 'n', title: 'T', body: ''),
      );
      expect(config.copyWith(notice: () => null).notice, isNull);
      expect(config.copyWith(minBuild: 2).notice, config.notice);
    });
  });

  group('Announcement', () {
    test('needs an id and a title', () {
      expect(Announcement.fromMap({'id': '', 'title': 'T', 'body': ''}), null);
      expect(Announcement.fromMap({'id': '1', 'title': ' ', 'body': ''}), null);
      expect(Announcement.fromMap({'id': '1', 'title': 'T'}), null);
      expect(
        Announcement.fromMap({'id': '1', 'title': ' T ', 'body': ' B '}),
        const Announcement(id: '1', title: 'T', body: 'B'),
      );
    });

    test('keeps only https links', () {
      expect(
        Announcement.parseLink('https://example.com/a?b=1'),
        Uri.parse('https://example.com/a?b=1'),
      );
      for (final bad in [
        'http://example.com',
        'intent://scan/#Intent;scheme=zxing;end',
        'file:///sdcard/secret.txt',
        'javascript:alert(1)',
        'https://',
        'example.com',
        '',
        42,
        null,
        'https://example.com/${'a' * 300}',
      ]) {
        expect(Announcement.parseLink(bad), isNull, reason: '$bad');
      }
    });

    test('clips a title and body that are too long', () {
      final notice = Announcement.fromMap({
        'id': '1',
        'title': 'T' * 200,
        'body': 'B' * 2000,
      })!;
      expect(notice.title.length, Announcement.maxTitle);
      expect(notice.body.length, Announcement.maxBody);
    });
  });

  group('FeedbackDraft', () {
    test('is sent trimmed, and never longer than the limit', () {
      const draft = FeedbackDraft(kind: FeedbackKind.idea, text: '  hi  ');
      expect(draft.canSend, isTrue);
      expect(draft.cleanText, 'hi');
      final long = FeedbackDraft(kind: FeedbackKind.problem, text: 'x' * 5000);
      expect(long.cleanText.length, FeedbackDraft.maxLength);
      expect(
        const FeedbackDraft(kind: FeedbackKind.idea, text: ' \n ').canSend,
        isFalse,
      );
    });

    test('an unknown kind reads as an idea', () {
      expect(FeedbackKind.parse('problem'), FeedbackKind.problem);
      expect(FeedbackKind.parse('nonsense'), FeedbackKind.idea);
      expect(FeedbackKind.parse(null), FeedbackKind.idea);
    });
  });
}
