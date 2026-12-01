import 'package:chat_media_cleaner/features/admin/domain/admin_backend.dart';
import 'package:chat_media_cleaner/features/backend/domain/app_backend.dart';
import 'package:chat_media_cleaner/features/backend/domain/feedback.dart';
import 'package:chat_media_cleaner/features/backend/domain/install_record.dart';
import 'package:chat_media_cleaner/features/backend/domain/remote_config.dart';

/// The app's side of the backend, in memory. [failure] makes every call
/// throw.
final class FakeAppBackend implements AppBackend {
  FakeAppBackend({this.isAvailable = true, this.config = RemoteConfig.none});

  /// A build without Firebase values.
  FakeAppBackend.offline() : this(isAvailable: false);

  @override
  bool isAvailable;

  RemoteConfig config;
  BackendException? failure;

  int fetches = 0;
  int deletes = 0;
  final reports = <InstallReport>[];
  final feedback = <(FeedbackDraft, InstallReport)>[];

  void _check() {
    if (!isAvailable) throw const BackendUnavailable();
    final failure = this.failure;
    if (failure != null) throw failure;
  }

  @override
  Future<RemoteConfig> fetchConfig() async {
    fetches++;
    _check();
    return config;
  }

  @override
  Future<void> reportInstall(InstallReport report) async {
    _check();
    reports.add(report);
  }

  @override
  Future<void> sendFeedback(FeedbackDraft draft, InstallReport from) async {
    _check();
    feedback.add((draft, from));
  }

  @override
  Future<void> deleteMyData() async {
    _check();
    deletes++;
  }
}

final class MemoryBackendPrefsStore implements BackendPrefsStore {
  MemoryBackendPrefsStore([this.prefs = const BackendPrefs()]);

  BackendPrefs prefs;

  @override
  Future<BackendPrefs> load() async => prefs;

  @override
  Future<void> save(BackendPrefs prefs) async => this.prefs = prefs;
}

/// The owner's side of the backend, in memory. Like the real one it
/// refuses reads and writes from an account that is not an admin.
final class FakeAdminBackend implements AdminBackend {
  FakeAdminBackend({
    this.isAvailable = true,
    this.offersTestSignIn = false,
    this.session,
    this.account = const AdminSession(
      uid: 'owner-uid',
      email: 'owner@example.test',
      isAdmin: true,
    ),
    List<InstallRecord> installs = const [],
    List<FeedbackItem> feedback = const [],
    this.storedConfig = RemoteConfig.none,
  }) : installRecords = [...installs],
       feedbackItems = [...feedback];

  @override
  bool isAvailable;

  @override
  bool offersTestSignIn;

  /// Who is signed in now.
  AdminSession? session;

  /// Who signs in when asked; null means the user backs out.
  AdminSession? account;

  List<InstallRecord> installRecords;
  List<FeedbackItem> feedbackItems;
  RemoteConfig storedConfig;
  BackendException? failure;
  final testSignIns = <(String, String)>[];

  void _check({bool admin = false}) {
    if (!isAvailable) throw const BackendUnavailable();
    final failure = this.failure;
    if (failure != null) throw failure;
    if (admin && session?.isAdmin != true) throw const BackendDenied();
  }

  @override
  Future<AdminSession?> current() async {
    _check();
    return session;
  }

  @override
  Future<AdminSession?> signIn() async {
    _check();
    return session = account;
  }

  @override
  Future<AdminSession?> signInForTesting(String email, String password) async {
    _check();
    testSignIns.add((email, password));
    return session = account;
  }

  @override
  Future<void> signOut() async {
    _check();
    session = null;
  }

  @override
  Future<List<InstallRecord>> installs() async {
    _check(admin: true);
    return [...installRecords];
  }

  @override
  Future<List<FeedbackItem>> feedback() async {
    _check(admin: true);
    return [...feedbackItems];
  }

  @override
  Future<void> updateFeedback(
    String id, {
    required bool done,
    required String note,
  }) async {
    _check(admin: true);
    feedbackItems = [
      for (final item in feedbackItems)
        item.id == id ? item.copyWith(done: done, note: note) : item,
    ];
  }

  @override
  Future<void> deleteFeedback(String id) async {
    _check(admin: true);
    feedbackItems = [
      for (final item in feedbackItems)
        if (item.id != id) item,
    ];
  }

  @override
  Future<RemoteConfig> config() async {
    _check(admin: true);
    return storedConfig;
  }

  @override
  Future<void> saveConfig(RemoteConfig config) async {
    _check(admin: true);
    storedConfig = config;
  }
}
