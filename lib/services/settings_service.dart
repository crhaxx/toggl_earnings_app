import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

class SettingsService {
  SettingsService({
    FlutterSecureStorage? secureStorage,
    SharedPreferences? preferences,
  })  : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _preferences = preferences;

  static const _tokenKey = 'toggl_api_token';
  static const _rateKey = 'hourly_rate';
  static const _currencyKey = 'currency_code';

  final FlutterSecureStorage _secureStorage;
  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<AppSettings> load() async {
    final prefs = await _prefs;
    final token = await _secureStorage.read(key: _tokenKey) ?? '';
    final rate = prefs.getDouble(_rateKey) ?? 0;
    final currency = prefs.getString(_currencyKey) ?? 'CZK';

    return AppSettings(
      apiToken: token,
      hourlyRate: rate,
      currencyCode: currency,
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await _prefs;
    await _secureStorage.write(
      key: _tokenKey,
      value: settings.apiToken.trim(),
    );
    await prefs.setDouble(_rateKey, settings.hourlyRate);
    await prefs.setString(_currencyKey, settings.currencyCode);
  }

  Future<void> clearToken() async {
    await _secureStorage.delete(key: _tokenKey);
  }
}
