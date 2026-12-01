/// What a note to the developer is about.
enum FeedbackKind {
  idea,
  problem,
  praise;

  static FeedbackKind parse(Object? name) =>
      values.firstWhere((k) => k.name == name, orElse: () => FeedbackKind.idea);
}

/// A note the user is about to send.
final class FeedbackDraft {
  const FeedbackDraft({required this.kind, required this.text});

  static const maxLength = 2000;

  final FeedbackKind kind;
  final String text;

  /// The text as it is sent: trimmed and no longer than [maxLength].
  String get cleanText {
    final trimmed = text.trim();
    return trimmed.length <= maxLength
        ? trimmed
        : trimmed.substring(0, maxLength);
  }

  bool get canSend => text.trim().isNotEmpty;
}

/// A note as the developer reads it in the admin console.
final class FeedbackItem {
  const FeedbackItem({
    required this.id,
    required this.installId,
    required this.at,
    required this.kind,
    required this.text,
    required this.lang,
    required this.version,
    required this.build,
    this.done = false,
    this.note = '',
  });

  static const maxNote = 500;

  final String id;
  final String installId;

  /// When it was sent, in UTC.
  final DateTime at;
  final FeedbackKind kind;
  final String text;
  final String lang;
  final String version;
  final int build;

  /// The developer dealt with it.
  final bool done;

  /// The developer's own note about it.
  final String note;

  FeedbackItem copyWith({bool? done, String? note}) => FeedbackItem(
    id: id,
    installId: installId,
    at: at,
    kind: kind,
    text: text,
    lang: lang,
    version: version,
    build: build,
    done: done ?? this.done,
    note: note ?? this.note,
  );

  @override
  bool operator ==(Object other) =>
      other is FeedbackItem &&
      other.id == id &&
      other.installId == installId &&
      other.at == at &&
      other.kind == kind &&
      other.text == text &&
      other.lang == lang &&
      other.version == version &&
      other.build == build &&
      other.done == done &&
      other.note == note;

  @override
  int get hashCode => Object.hash(
    id,
    installId,
    at,
    kind,
    text,
    lang,
    version,
    build,
    done,
    note,
  );
}
