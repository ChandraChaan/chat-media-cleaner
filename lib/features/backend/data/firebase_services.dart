import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../core/backend_config.dart';
import '../domain/app_backend.dart';

/// Starts Firebase once, from the values compiled into this build, and
/// turns every failure into a [BackendException]. Nothing here runs in a
/// build without those values.
final class FirebaseServices {
  FirebaseServices(this.config);

  /// How long any single call may take.
  static const timeout = Duration(seconds: 15);

  /// The computer running the emulators, as an Android emulator sees it.
  static const _emulatorHost = '10.0.2.2';

  final BackendConfig config;
  Future<void>? _started;

  /// Debug builds may talk to the local emulators; release builds never do.
  bool get onEmulators => kDebugMode && config.useEmulators;

  FirebaseAuth get auth => FirebaseAuth.instance;

  FirebaseFirestore get db => FirebaseFirestore.instance;

  /// Runs [call] once Firebase is up, with a timeout and typed errors.
  Future<T> run<T>(Future<T> Function() call) async {
    try {
      await _ready().timeout(timeout);
      return await call().timeout(timeout);
    } on BackendException {
      rethrow;
    } on TimeoutException {
      throw const BackendOffline();
    } on FirebaseException catch (e, stack) {
      // The code only: messages can carry document paths and account ids.
      developer.log('Backend call failed: ${e.code}', stackTrace: stack);
      throw switch (e.code) {
        'unavailable' ||
        'deadline-exceeded' ||
        'network-request-failed' => const BackendOffline(),
        'permission-denied' || 'unauthenticated' => const BackendDenied(),
        _ => const BackendFailed(),
      };
    } on Exception catch (e, stack) {
      developer.log('Backend call failed', error: e, stackTrace: stack);
      throw const BackendFailed();
    }
  }

  Future<void> _ready() {
    if (!config.isConfigured) throw const BackendUnavailable();
    return _started ??= _start().onError<Object>((error, stack) {
      // Try again on the next call instead of failing for good.
      _started = null;
      Error.throwWithStackTrace(error, stack);
    });
  }

  Future<void> _start() async {
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: config.apiKey,
        appId: config.appId,
        projectId: config.projectId,
        messagingSenderId: config.messagingSenderId,
      ),
    );
    // Nothing is kept on disk: the app's own cache of the remote settings
    // is enough, and writes are small enough to simply retry next time.
    db.settings = const Settings(persistenceEnabled: false);
    if (onEmulators) {
      db.useFirestoreEmulator(_emulatorHost, config.firestoreEmulatorPort);
      await auth.useAuthEmulator(_emulatorHost, config.authEmulatorPort);
    }
  }
}

/// Firestore keeps times as `Timestamp`; the app works in UTC `DateTime`s.
DateTime timeOf(Object? value) => value is Timestamp
    ? value.toDate().toUtc()
    : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

String textOf(Object? value) => value is String ? value : '';

int intOf(Object? value) => value is int ? value : 0;
