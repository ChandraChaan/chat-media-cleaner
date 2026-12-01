/// A short message from the developer, shown on the home screen until the
/// user dismisses it.
final class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    this.link,
  });

  static const maxTitle = 80;
  static const maxBody = 500;
  static const maxLink = 300;

  /// Changes with every new announcement, so a dismissed one stays gone
  /// and a new one shows.
  final String id;
  final String title;
  final String body;

  /// An https page to open, or null.
  final Uri? link;

  /// Reads an announcement, or null when it is missing or malformed. Only
  /// https links are kept: the app never opens anything else on the say-so
  /// of a remote document.
  static Announcement? fromMap(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final title = value['title'];
    final body = value['body'];
    if (id is! String || id.isEmpty) return null;
    if (title is! String || title.trim().isEmpty) return null;
    if (body is! String) return null;
    return Announcement(
      id: id,
      title: _clip(title.trim(), maxTitle),
      body: _clip(body.trim(), maxBody),
      link: parseLink(value['link']),
    );
  }

  /// An https link with a host, or null.
  static Uri? parseLink(Object? value) {
    if (value is! String || value.length > maxLink) return null;
    final uri = Uri.tryParse(value.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri;
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'body': body,
    if (link != null) 'link': link.toString(),
  };

  @override
  bool operator ==(Object other) =>
      other is Announcement &&
      other.id == id &&
      other.title == title &&
      other.body == body &&
      other.link == link;

  @override
  int get hashCode => Object.hash(id, title, body, link);

  static String _clip(String text, int max) =>
      text.length <= max ? text : text.substring(0, max);
}

/// What the app should do about its own version.
enum UpdateState {
  /// Nothing to do.
  none,

  /// A newer version is on Google Play; the app says so once per screen.
  available,

  /// This build must not be used any more; the app only offers the update.
  required,
}

/// The settings the developer can change without a release: the oldest
/// build still allowed, the newest build on Google Play, and one
/// announcement.
final class RemoteConfig {
  const RemoteConfig({this.minBuild = 0, this.latestBuild = 0, this.notice});

  /// What a build uses before it has ever reached the backend.
  static const none = RemoteConfig();

  /// Builds below this one are blocked until updated. 0 blocks nothing.
  final int minBuild;

  /// The build currently on Google Play. Older builds are told about it.
  final int latestBuild;

  final Announcement? notice;

  /// Reads the `config/app` document. Anything missing or of the wrong
  /// type falls back to "no restriction", so a bad edit can't lock users out
  /// by accident.
  factory RemoteConfig.fromMap(Map<String, Object?> map) => RemoteConfig(
    minBuild: _build(map['minBuild']),
    latestBuild: _build(map['latestBuild']),
    notice: Announcement.fromMap(map['notice']),
  );

  Map<String, Object?> toMap() => {
    'minBuild': minBuild,
    'latestBuild': latestBuild,
    if (notice != null) 'notice': notice!.toMap(),
  };

  UpdateState updateFor(int build) {
    if (build < minBuild) return UpdateState.required;
    if (build < latestBuild) return UpdateState.available;
    return UpdateState.none;
  }

  RemoteConfig copyWith({
    int? minBuild,
    int? latestBuild,
    Announcement? Function()? notice,
  }) => RemoteConfig(
    minBuild: minBuild ?? this.minBuild,
    latestBuild: latestBuild ?? this.latestBuild,
    notice: notice == null ? this.notice : notice(),
  );

  @override
  bool operator ==(Object other) =>
      other is RemoteConfig &&
      other.minBuild == minBuild &&
      other.latestBuild == latestBuild &&
      other.notice == notice;

  @override
  int get hashCode => Object.hash(minBuild, latestBuild, notice);

  static int _build(Object? value) => value is int && value > 0 ? value : 0;
}
