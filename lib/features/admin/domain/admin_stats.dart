import '../../backend/domain/install_record.dart';

/// How many installs fall on one calendar day.
final class DayCount {
  const DayCount(this.day, this.count);

  /// Midnight of that day, as a plain date (year, month, day).
  final DateTime day;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is DayCount && other.day == day && other.count == count;

  @override
  int get hashCode => Object.hash(day, count);
}

/// One slice of a split, for example "1.2.0 (3)": 41 installs.
final class Share {
  const Share(this.label, this.count);

  final String label;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is Share && other.label == label && other.count == count;

  @override
  int get hashCode => Object.hash(label, count);
}

/// The overview of the admin console, worked out from the install records
/// alone.
final class AdminStats {
  const AdminStats({
    required this.total,
    required this.newToday,
    required this.new7,
    required this.new30,
    required this.activeToday,
    required this.active7,
    required this.active30,
    required this.away30,
    required this.openedOnce,
    required this.newByDay,
    required this.versions,
    required this.languages,
  });

  /// How many days [newByDay] covers.
  static const chartDays = 14;

  final int total;

  /// Installs first seen today, in the last 7 days and the last 30 days
  /// (today included).
  final int newToday;
  final int new7;
  final int new30;

  /// Installs last seen today, in the last 7 days and the last 30 days.
  final int activeToday;
  final int active7;
  final int active30;

  /// Installs not seen for more than 30 days: uninstalled, or forgotten.
  final int away30;

  /// Installs never seen again after their first day.
  final int openedOnce;

  /// New installs for each of the last [chartDays] days, oldest first.
  final List<DayCount> newByDay;

  /// Installs by app version, most common first.
  final List<Share> versions;

  /// Installs by phone language, most common first.
  final List<Share> languages;

  /// [now] is the moment the console is opened. Days are calendar days in
  /// the admin's own time zone, [offset] east of UTC.
  factory AdminStats.compute(
    List<InstallRecord> installs, {
    required DateTime now,
    Duration? offset,
  }) {
    final shift = offset ?? now.timeZoneOffset;
    final today = _dayOf(now, shift);

    // Whole days between a moment and today; 0 is today.
    int age(DateTime at) => today.difference(_dayOf(at, shift)).inDays;

    var newToday = 0, new7 = 0, new30 = 0;
    var activeToday = 0, active7 = 0, active30 = 0;
    var away30 = 0, openedOnce = 0;
    final perDay = List<int>.filled(chartDays, 0);
    final versions = <String, int>{};
    final languages = <String, int>{};

    for (final install in installs) {
      final firstAge = age(install.firstSeen);
      final lastAge = age(install.lastSeen);
      if (firstAge <= 0) newToday++;
      if (firstAge < 7) new7++;
      if (firstAge < 30) new30++;
      if (lastAge <= 0) activeToday++;
      if (lastAge < 7) active7++;
      if (lastAge < 30) {
        active30++;
      } else {
        away30++;
      }
      if (_dayOf(install.firstSeen, shift) == _dayOf(install.lastSeen, shift)) {
        openedOnce++;
      }
      if (firstAge >= 0 && firstAge < chartDays) {
        perDay[chartDays - 1 - firstAge]++;
      }
      final version = '${install.version} (${install.build})';
      versions[version] = (versions[version] ?? 0) + 1;
      final lang = install.lang.isEmpty ? '?' : install.lang;
      languages[lang] = (languages[lang] ?? 0) + 1;
    }

    return AdminStats(
      total: installs.length,
      newToday: newToday,
      new7: new7,
      new30: new30,
      activeToday: activeToday,
      active7: active7,
      active30: active30,
      away30: away30,
      openedOnce: openedOnce,
      newByDay: [
        for (var i = 0; i < chartDays; i++)
          DayCount(
            DateTime.utc(
              today.year,
              today.month,
              today.day - (chartDays - 1 - i),
            ),
            perDay[i],
          ),
      ],
      versions: _shares(versions),
      languages: _shares(languages),
    );
  }

  /// The calendar day of [at] for someone [shift] east of UTC, as a UTC
  /// midnight so days can be compared and subtracted safely.
  static DateTime _dayOf(DateTime at, Duration shift) {
    final local = at.toUtc().add(shift);
    return DateTime.utc(local.year, local.month, local.day);
  }

  static List<Share> _shares(Map<String, int> counts) =>
      [for (final e in counts.entries) Share(e.key, e.value)]..sort((a, b) {
        final byCount = b.count.compareTo(a.count);
        return byCount != 0 ? byCount : a.label.compareTo(b.label);
      });
}
