import 'dart:convert';
import 'dart:io';
import '../models/user_profile_model.dart';

/// Persists PawCover user profile and settings locally on the device.
class UserSettingsService {
  const UserSettingsService();

  File get _settingsFile => File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}pawcover_user_settings.json');

  Future<UserProfileModel> load() async {
    try {
      if (!await _settingsFile.exists()) return UserProfileModel.initial;
      final raw = await _settingsFile.readAsString();
      return UserProfileModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return UserProfileModel.initial;
    }
  }

  Future<void> save(UserProfileModel profile) async {
    try {
      await _settingsFile.writeAsString(jsonEncode(profile.toJson()));
    } catch (_) {
      // Ignore storage errors so UI remains responsive.
    }
  }
}
