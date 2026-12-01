import '../../backend/domain/feedback.dart';
import '../../backend/domain/install_record.dart';
import '../../backend/domain/remote_config.dart';

/// The Google account signed in on the admin screen, and whether the
/// backend says it is an admin.
final class AdminSession {
  const AdminSession({required this.uid, required this.isAdmin, this.email});

  /// The account id to grant access to (docs/ADMIN.md).
  final String uid;
  final String? email;

  /// True when the account carries the `admin` claim or has a record in
  /// `admins/`. Only a hint for the screen: the security rules decide what
  /// the account can actually read and write.
  final bool isAdmin;

  @override
  bool operator ==(Object other) =>
      other is AdminSession &&
      other.uid == uid &&
      other.email == email &&
      other.isAdmin == isAdmin;

  @override
  int get hashCode => Object.hash(uid, email, isAdmin);
}

/// What the owner's console does online. Every method throws a
/// `BackendException` on failure; the reads and writes only succeed for an
/// account the security rules accept as an admin.
abstract interface class AdminBackend {
  /// False in a build without a backend; nothing else may be called then.
  bool get isAvailable;

  /// True when a test account can sign in with an email and password
  /// (debug builds talking to the local emulators only).
  bool get offersTestSignIn;

  /// The signed-in Google account with a freshly fetched token, or null.
  Future<AdminSession?> current();

  /// Asks for a Google account. Null when the user backed out.
  Future<AdminSession?> signIn();

  /// Signs in an emulator test account; see [offersTestSignIn].
  Future<AdminSession?> signInForTesting(String email, String password);

  Future<void> signOut();

  /// Every install record, most recently seen first.
  Future<List<InstallRecord>> installs();

  /// The latest feedback, newest first.
  Future<List<FeedbackItem>> feedback();

  Future<void> updateFeedback(
    String id, {
    required bool done,
    required String note,
  });

  Future<void> deleteFeedback(String id);

  Future<RemoteConfig> config();

  Future<void> saveConfig(RemoteConfig config);
}
