/// Where the optional backend lives. The values come from
/// `--dart-define-from-file=config/backend.json` at build time (see
/// docs/ADMIN.md). A build without them has no backend at all: the Android
/// release build then also drops the internet permission.
final class BackendConfig {
  const BackendConfig({
    required this.apiKey,
    required this.appId,
    required this.projectId,
    required this.messagingSenderId,
    required this.googleServerClientId,
    this.useEmulators = false,
    this.firestoreEmulatorPort = 8080,
    this.authEmulatorPort = 9099,
  });

  static const fromEnvironment = BackendConfig(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
    appId: String.fromEnvironment('FIREBASE_APP_ID'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    googleServerClientId: String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID'),
    useEmulators: bool.fromEnvironment('USE_EMULATORS'),
    firestoreEmulatorPort: int.fromEnvironment(
      'FIRESTORE_EMULATOR_PORT',
      defaultValue: 8080,
    ),
    authEmulatorPort: int.fromEnvironment(
      'AUTH_EMULATOR_PORT',
      defaultValue: 9099,
    ),
  );

  final String apiKey;
  final String appId;
  final String projectId;
  final String messagingSenderId;

  /// The "Web client" OAuth id of the Firebase project, which Google
  /// sign-in on Android needs to hand back an ID token.
  final String googleServerClientId;

  /// Talk to the local Firebase emulators instead of the real project.
  /// Only honoured in debug builds.
  final bool useEmulators;

  /// Where the emulators listen, when another project's already use the
  /// usual ports.
  final int firestoreEmulatorPort;
  final int authEmulatorPort;

  bool get isConfigured =>
      apiKey.isNotEmpty && appId.isNotEmpty && projectId.isNotEmpty;
}
