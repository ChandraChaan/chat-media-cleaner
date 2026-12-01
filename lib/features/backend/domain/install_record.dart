/// Everything the app ever says about an install: which version it runs
/// and the phone's language. Nothing about files, folders or chats.
final class InstallReport {
  const InstallReport({
    required this.version,
    required this.build,
    required this.lang,
  });

  final String version;
  final int build;

  /// The phone's language code, for example `en` or `hi`.
  final String lang;

  @override
  bool operator ==(Object other) =>
      other is InstallReport &&
      other.version == version &&
      other.build == build &&
      other.lang == lang;

  @override
  int get hashCode => Object.hash(version, build, lang);
}

/// One install as the admin console reads it: an [InstallReport] plus the
/// server's time of the first and the latest report.
final class InstallRecord {
  const InstallRecord({
    required this.id,
    required this.firstSeen,
    required this.lastSeen,
    required this.version,
    required this.build,
    required this.lang,
  });

  /// A random id made by the backend for this install. Not tied to a
  /// person, a phone number or a Google account.
  final String id;

  /// In UTC.
  final DateTime firstSeen;

  /// In UTC.
  final DateTime lastSeen;
  final String version;
  final int build;
  final String lang;
}
