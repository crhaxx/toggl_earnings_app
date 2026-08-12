import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings.dart';
import '../services/settings_service.dart';

final settingsServiceProvider = Provider<SettingsService>((ref) {
  return SettingsService();
});

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AsyncValue<AppSettings>>((ref) {
  return SettingsNotifier(ref.watch(settingsServiceProvider));
});

class SettingsNotifier extends StateNotifier<AsyncValue<AppSettings>> {
  SettingsNotifier(this._service) : super(const AsyncValue.loading()) {
    load();
  }

  final SettingsService _service;

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_service.load);
  }

  Future<void> save(AppSettings settings) async {
    await _service.save(settings);
    state = AsyncValue.data(settings);
  }
}
