import 'dart:convert';
import 'dart:io';

/// Safe local JSON persistence helper with atomic writes and corruption recovery.
class LocalJsonStore {
  LocalJsonStore(this.fileName);

  final String fileName;

  File get _file =>
      File('${Directory.systemTemp.path}${Platform.pathSeparator}$fileName');

  File get _tempFile =>
      File('${Directory.systemTemp.path}${Platform.pathSeparator}$fileName.tmp');

  File get _corruptBackup => File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}$fileName.corrupt');

  /// Reads and decodes JSON safely. If corrupted, backs up the file and returns [fallback].
  Future<T> readOrFallback<T>(T fallback) async {
    try {
      if (!await _file.exists()) return fallback;
      final raw = await _file.readAsString();
      if (raw.trim().isEmpty) return fallback;
      final decoded = jsonDecode(raw);
      if (decoded is T) return decoded;
      return fallback;
    } catch (_) {
      try {
        if (await _file.exists()) {
          await _file.copy(_corruptBackup.path);
          await _file.delete();
        }
      } catch (_) {
        // Ignore backup errors.
      }
      return fallback;
    }
  }

  /// Writes JSON safely using a temporary file before replacing the target file.
  Future<bool> writeJson(Object data) async {
    try {
      final encoded = jsonEncode(data);
      await _tempFile.writeAsString(encoded, flush: true);
      if (await _file.exists()) {
        await _file.delete();
      }
      await _tempFile.rename(_file.path);
      return true;
    } catch (_) {
      try {
        if (await _tempFile.exists()) await _tempFile.delete();
      } catch (_) {
        // Ignore cleanup errors.
      }
      return false;
    }
  }
}
