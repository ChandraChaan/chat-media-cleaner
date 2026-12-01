import 'dart:io';

import 'package:chat_media_cleaner/core/app_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A forced update compares appBuild with the remote settings, so a stale
  // constant would block (or fail to block) the wrong builds.
  test('appVersion and appBuild match pubspec.yaml', () {
    final version = RegExp(
      r'^version:\s*(\S+)\+(\d+)\s*$',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync());
    expect(version, isNotNull, reason: 'pubspec.yaml has no version line');
    expect(appVersion, version!.group(1));
    expect(appBuild, int.parse(version.group(2)!));
  });

  test('the update link points at this app on Google Play', () {
    expect(
      playStoreUri.toString(),
      'https://play.google.com/store/apps/details?id=dev.chandra.chat_media_cleaner',
    );
  });
}
