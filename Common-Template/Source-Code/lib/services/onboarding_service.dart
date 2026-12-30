import 'dart:io';

/// Persists onboarding completion locally without extra package dependencies.
class OnboardingService {
  const OnboardingService();

  File get _flagFile =>
      File('${Directory.systemTemp.path}${Platform.pathSeparator}pawcover_onboarded.flag');

  Future<bool> isCompleted() async {
    try {
      return await _flagFile.exists();
    } catch (_) {
      return false;
    }
  }

  Future<void> markCompleted() async {
    try {
      await _flagFile.writeAsString('completed');
    } catch (_) {
      // Ignore storage errors so navigation is never blocked.
    }
  }
}
