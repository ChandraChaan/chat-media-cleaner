import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../backend/data/firebase_services.dart';
import '../../backend/domain/app_backend.dart';
import '../../backend/domain/feedback.dart';
import '../../backend/domain/install_record.dart';
import '../../backend/domain/remote_config.dart';
import '../domain/admin_backend.dart';

/// [AdminBackend] on Firebase. Signing in proves who the owner is; what
/// they may read and write is decided by firestore.rules (`isAdmin()`),
/// never by this class.
final class FirebaseAdminBackend implements AdminBackend {
  FirebaseAdminBackend(this._services);

  /// The most install records the overview reads at once.
  static const maxInstalls = 5000;

  /// The most feedback the inbox reads at once.
  static const maxFeedback = 200;

  final FirebaseServices _services;
  Future<void>? _googleReady;

  @override
  bool get isAvailable => _services.config.isConfigured;

  @override
  bool get offersTestSignIn => _services.onEmulators;

  @override
  Future<AdminSession?> current() => _services.run(_session);

  @override
  Future<AdminSession?> signIn() => _services.run(() async {
    final String? idToken;
    try {
      await (_googleReady ??= GoogleSignIn.instance.initialize(
        serverClientId: _services.config.googleServerClientId,
      ));
      final account = await GoogleSignIn.instance.authenticate();
      idToken = account.authentication.idToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw const BackendFailed();
    }
    if (idToken == null) throw const BackendFailed();
    await _services.auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    return _session();
  });

  @override
  Future<AdminSession?> signInForTesting(String email, String password) =>
      _services.run(() async {
        if (!offersTestSignIn) throw const BackendDenied();
        await _services.auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        return _session();
      });

  @override
  Future<void> signOut() => _services.run(() async {
    if (_googleReady != null) {
      try {
        await GoogleSignIn.instance.signOut();
      } on GoogleSignInException {
        // Signing out of Firebase below is what ends the session.
      }
    }
    await _services.auth.signOut();
  });

  @override
  Future<List<InstallRecord>> installs() => _services.run(() async {
    final found = await _services.db
        .collection('installs')
        .orderBy('lastSeen', descending: true)
        .limit(maxInstalls)
        .get(const GetOptions(source: Source.server));
    return [
      for (final doc in found.docs)
        InstallRecord(
          id: doc.id,
          firstSeen: timeOf(doc.data()['firstSeen']),
          lastSeen: timeOf(doc.data()['lastSeen']),
          version: textOf(doc.data()['v']),
          build: intOf(doc.data()['build']),
          lang: textOf(doc.data()['lang']),
        ),
    ];
  });

  @override
  Future<List<FeedbackItem>> feedback() => _services.run(() async {
    final found = await _services.db
        .collection('feedback')
        .orderBy('at', descending: true)
        .limit(maxFeedback)
        .get(const GetOptions(source: Source.server));
    return [
      for (final doc in found.docs)
        FeedbackItem(
          id: doc.id,
          installId: textOf(doc.data()['uid']),
          at: timeOf(doc.data()['at']),
          kind: FeedbackKind.parse(doc.data()['kind']),
          text: textOf(doc.data()['text']),
          lang: textOf(doc.data()['lang']),
          version: textOf(doc.data()['v']),
          build: intOf(doc.data()['build']),
          done: doc.data()['done'] == true,
          note: textOf(doc.data()['note']),
        ),
    ];
  });

  @override
  Future<void> updateFeedback(
    String id, {
    required bool done,
    required String note,
  }) => _services.run(
    () => _services.db.collection('feedback').doc(id).update({
      'done': done,
      'note': note,
    }),
  );

  @override
  Future<void> deleteFeedback(String id) =>
      _services.run(() => _services.db.collection('feedback').doc(id).delete());

  @override
  Future<RemoteConfig> config() => _services.run(() async {
    final doc = await _services.db
        .collection('config')
        .doc('app')
        .get(const GetOptions(source: Source.server));
    final data = doc.data();
    return data == null ? RemoteConfig.none : RemoteConfig.fromMap(data);
  });

  @override
  Future<void> saveConfig(RemoteConfig config) => _services.run(
    () => _services.db.collection('config').doc('app').set(config.toMap()),
  );

  /// The signed-in account, with a token fetched just now so a claim
  /// granted a minute ago already counts. Install accounts (anonymous) are
  /// not sessions.
  Future<AdminSession?> _session() async {
    final user = _services.auth.currentUser;
    if (user == null || user.isAnonymous) return null;
    final token = await user.getIdTokenResult(true);
    var isAdmin = token.claims?['admin'] == true;
    if (!isAdmin) {
      // The other way in: a record nobody but the project owner can write.
      final record = await _services.db
          .collection('admins')
          .doc(user.uid)
          .get(const GetOptions(source: Source.server));
      isAdmin = record.exists;
    }
    return AdminSession(uid: user.uid, email: user.email, isAdmin: isAdmin);
  }
}
