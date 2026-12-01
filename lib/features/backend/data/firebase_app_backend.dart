import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/app_backend.dart';
import '../domain/feedback.dart';
import '../domain/install_record.dart';
import '../domain/remote_config.dart';
import 'firebase_services.dart';

/// [AppBackend] on Firebase: an anonymous account per install, and three
/// Firestore collections guarded by firestore.rules.
///
///  * `config/app`: the remote settings, readable without an account;
///  * `installs/{uid}`: version, build, language, first and last seen;
///  * `feedback/{auto}`: what the user typed, plus version and language.
final class FirebaseAppBackend implements AppBackend {
  FirebaseAppBackend(this._services);

  final FirebaseServices _services;

  @override
  bool get isAvailable => _services.config.isConfigured;

  @override
  Future<RemoteConfig> fetchConfig() => _services.run(() async {
    final doc = await _services.db
        .collection('config')
        .doc('app')
        .get(const GetOptions(source: Source.server));
    final data = doc.data();
    return data == null ? RemoteConfig.none : RemoteConfig.fromMap(data);
  });

  @override
  Future<void> reportInstall(InstallReport report) => _services.run(() async {
    final user = await _user();
    // The owner signed in on the admin screen is not an install.
    if (!user.isAnonymous) return;
    final doc = _services.db.collection('installs').doc(user.uid);
    final fields = <String, Object?>{
      'lastSeen': FieldValue.serverTimestamp(),
      'v': report.version,
      'build': report.build,
      'lang': report.lang,
    };
    // `firstSeen` is written once; the rules refuse to change it later.
    final existing = await doc.get(const GetOptions(source: Source.server));
    if (existing.exists) {
      await doc.update(fields);
    } else {
      await doc.set({...fields, 'firstSeen': FieldValue.serverTimestamp()});
    }
  });

  @override
  Future<void> sendFeedback(FeedbackDraft draft, InstallReport from) =>
      _services.run(() async {
        final user = await _user();
        await _services.db.collection('feedback').add({
          'uid': user.uid,
          'at': FieldValue.serverTimestamp(),
          'kind': draft.kind.name,
          'text': draft.cleanText,
          'lang': from.lang,
          'v': from.version,
          'build': from.build,
          'done': false,
        });
      });

  @override
  Future<void> deleteMyData() => _services.run(() async {
    final user = _services.auth.currentUser;
    // Never reported and never sent feedback: there is nothing to delete.
    if (user == null) return;
    await _services.db.collection('installs').doc(user.uid).delete();
    final mine = await _services.db
        .collection('feedback')
        .where('uid', isEqualTo: user.uid)
        .get(const GetOptions(source: Source.server));
    for (final doc in mine.docs) {
      await doc.reference.delete();
    }
    if (user.isAnonymous) await user.delete();
  });

  /// This install's account, made on first use. It has no name, e-mail or
  /// phone number: only a random id.
  Future<User> _user() async {
    final current = _services.auth.currentUser;
    if (current != null) return current;
    final created = await _services.auth.signInAnonymously();
    final user = created.user;
    if (user == null) throw const BackendFailed();
    return user;
  }
}
