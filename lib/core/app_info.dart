/// The app's version name and build number. Keep both in step with the
/// `version:` line of pubspec.yaml; test/core/app_info_test.dart fails when
/// they drift, because a forced update is decided from [appBuild].
const appVersion = '1.2.0';
const appBuild = 3;

/// The Android package name, and where an update comes from.
const appPackage = 'dev.chandra.chat_media_cleaner';
final playStoreUri = Uri.https('play.google.com', '/store/apps/details', {
  'id': appPackage,
});
