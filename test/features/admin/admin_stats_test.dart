import 'package:chat_media_cleaner/features/admin/domain/admin_stats.dart';
import 'package:chat_media_cleaner/features/backend/domain/install_record.dart';
import 'package:flutter_test/flutter_test.dart';

/// Noon on 1 December 2026, India time (UTC+5:30).
final _now = DateTime.utc(2026, 12, 1, 6, 30);
const _india = Duration(hours: 5, minutes: 30);

InstallRecord _install(
  String id, {
  required DateTime first,
  DateTime? last,
  String version = '1.3.0',
  int build = 4,
  String lang = 'en',
}) => InstallRecord(
  id: id,
  firstSeen: first,
  lastSeen: last ?? first,
  version: version,
  build: build,
  lang: lang,
);

AdminStats _stats(List<InstallRecord> installs) =>
    AdminStats.compute(installs, now: _now, offset: _india);

void main() {
  test('no installs gives zeroes and an empty chart', () {
    final stats = _stats(const []);
    expect(stats.total, 0);
    expect(stats.activeToday, 0);
    expect(stats.newByDay, hasLength(AdminStats.chartDays));
    expect(stats.newByDay.every((d) => d.count == 0), isTrue);
    expect(stats.newByDay.last.day, DateTime.utc(2026, 12, 1));
    expect(stats.newByDay.first.day, DateTime.utc(2026, 11, 18));
    expect(stats.versions, isEmpty);
    expect(stats.languages, isEmpty);
  });

  test('counts new and active installs by day, week and month', () {
    final stats = _stats([
      // New today, seen today.
      _install('a', first: DateTime.utc(2026, 12, 1, 2)),
      // New 3 days ago, back today.
      _install(
        'b',
        first: DateTime.utc(2026, 11, 28, 10),
        last: DateTime.utc(2026, 12, 1, 5),
      ),
      // New 6 days ago, never back.
      _install('c', first: DateTime.utc(2026, 11, 25, 10)),
      // New 7 days ago: outside "7 days" (today counts as the first).
      _install('d', first: DateTime.utc(2026, 11, 24, 10)),
      // New 29 days ago, last seen 10 days ago.
      _install(
        'e',
        first: DateTime.utc(2026, 11, 2, 10),
        last: DateTime.utc(2026, 11, 21, 10),
      ),
      // Old and gone.
      _install(
        'f',
        first: DateTime.utc(2026, 9, 1),
        last: DateTime.utc(2026, 9, 3),
      ),
    ]);
    expect(stats.total, 6);
    expect(stats.newToday, 1);
    expect(stats.new7, 3);
    expect(stats.new30, 5);
    expect(stats.activeToday, 2);
    expect(stats.active7, 3);
    expect(stats.active30, 5);
    expect(stats.away30, 1);
    expect(stats.openedOnce, 3);
  });

  test('a day starts at midnight in the admin\'s time zone', () {
    // 19:00 UTC on 30 November is 00:30 on 1 December in India.
    final late = _install('a', first: DateTime.utc(2026, 11, 30, 19));
    // 18:00 UTC is still 23:30 on 30 November there.
    final early = _install('b', first: DateTime.utc(2026, 11, 30, 18));
    expect(_stats([late]).newToday, 1);
    expect(_stats([early]).newToday, 0);
    // The same records for an admin on UTC: both were yesterday.
    final utc = AdminStats.compute(
      [late, early],
      now: _now,
      offset: Duration.zero,
    );
    expect(utc.newToday, 0);
    expect(utc.newByDay[AdminStats.chartDays - 2].count, 2);
  });

  test('charts new installs for the last 14 days, oldest first', () {
    final stats = _stats([
      _install('a', first: DateTime.utc(2026, 12, 1, 3)),
      _install('b', first: DateTime.utc(2026, 12, 1, 4)),
      _install('c', first: DateTime.utc(2026, 11, 29, 8)),
      _install('d', first: DateTime.utc(2026, 11, 18, 8)),
      // 14 days ago: just off the chart.
      _install('e', first: DateTime.utc(2026, 11, 17, 8)),
    ]);
    expect(stats.newByDay.last, DayCount(DateTime.utc(2026, 12, 1), 2));
    expect(stats.newByDay[11], DayCount(DateTime.utc(2026, 11, 29), 1));
    expect(stats.newByDay.first, DayCount(DateTime.utc(2026, 11, 18), 1));
    expect(stats.newByDay.fold(0, (sum, d) => sum + d.count), 4);
  });

  test('splits by version and language, most common first', () {
    final day = DateTime.utc(2026, 12, 1, 3);
    final stats = _stats([
      _install('a', first: day, lang: 'hi'),
      _install('b', first: day, lang: 'en'),
      _install('c', first: day, lang: 'en', version: '1.2.0', build: 3),
      _install('d', first: day, lang: ''),
    ]);
    expect(stats.versions, const [
      Share('1.3.0 (4)', 3),
      Share('1.2.0 (3)', 1),
    ]);
    expect(stats.languages, const [
      Share('en', 2),
      Share('?', 1),
      Share('hi', 1),
    ]);
  });

  test('a clock that is ahead of the phone does not break the counts', () {
    // An install "from tomorrow" (clock skew) still counts as new today.
    final stats = _stats([_install('a', first: DateTime.utc(2026, 12, 2, 9))]);
    expect(stats.newToday, 1);
    expect(stats.activeToday, 1);
    expect(stats.newByDay.fold(0, (sum, d) => sum + d.count), 0);
  });
}
