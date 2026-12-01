import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_backend.dart';
import '../domain/remote_config.dart';

/// Keeps [BackendPrefs] in SharedPreferences.
final class PrefsBackendStore implements BackendPrefsStore {
  PrefsBackendStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const _shareUsage = 'backend_share_usage';
  static const _lastReportDay = 'backend_last_report_day';
  static const _config = 'backend_config';
  static const _dismissedNotice = 'backend_dismissed_notice';

  final SharedPreferencesAsync _prefs;

  @override
  Future<BackendPrefs> load() async => BackendPrefs(
    shareUsage: await _prefs.getBool(_shareUsage),
    lastReportDay: await _prefs.getString(_lastReportDay),
    config: _decode(await _prefs.getString(_config)),
    dismissedNotice: await _prefs.getString(_dismissedNotice),
  );

  @override
  Future<void> save(BackendPrefs prefs) async {
    await _put(_shareUsage, prefs.shareUsage, _prefs.setBool);
    await _put(_lastReportDay, prefs.lastReportDay, _prefs.setString);
    await _prefs.setString(_config, jsonEncode(prefs.config.toMap()));
    await _put(_dismissedNotice, prefs.dismissedNotice, _prefs.setString);
  }

  Future<void> _put<T>(
    String key,
    T? value,
    Future<void> Function(String key, T value) set,
  ) => value == null ? _prefs.remove(key) : set(key, value);

  static RemoteConfig _decode(String? json) {
    if (json == null) return RemoteConfig.none;
    try {
      final map = jsonDecode(json);
      return map is Map<String, Object?>
          ? RemoteConfig.fromMap(map)
          : RemoteConfig.none;
    } on FormatException {
      // A damaged cache is the same as none; the next fetch replaces it.
      return RemoteConfig.none;
    }
  }
}
