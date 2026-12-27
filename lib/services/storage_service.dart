import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/app_data.dart';

/// Persists the whole library as a single JSON file.
/// Also handles export (shareable backup file) and import parsing,
/// including legacy v1 backups.
class StorageService {
  static const _fileName = 'flow_data_v2.json';

  Future<File> get _dataFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<UserData?> load() async {
    try {
      final file = await _dataFile;
      if (!await file.exists()) return null;
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return UserData.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(UserData data) async {
    final file = await _dataFile;
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode(data.toJson()), flush: true);
    await tmp.rename(file.path);
  }

  Future<void> clear() async {
    try {
      final file = await _dataFile;
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  /// Writes a dated backup file and returns its path (for sharing).
  Future<String> exportBackupFile(UserData data) async {
    Directory base;
    try {
      base = (await getExternalStorageDirectory()) ??
          await getApplicationDocumentsDirectory();
    } catch (_) {
      base = await getApplicationDocumentsDirectory();
    }
    final stamp = DateTime.now().toIso8601String().split('.').first.replaceAll(':', '-');
    final file = File('${base.path}/flow_backup_$stamp.json');
    await file.writeAsString(jsonEncode(data.toJson()), flush: true);
    return file.path;
  }

  /// Parses a picked backup file. Supports v2 and legacy v1 formats.
  Future<UserData> parseImportFile(String path) async {
    final raw = await File(path).readAsString();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    if (json['version'] == 2 || json.containsKey('chapterDone')) {
      return UserData.fromJson(json);
    }
    if (json.containsKey('profile') && json.containsKey('sessions')) {
      return UserData.fromLegacyV1(json);
    }
    throw const FormatException('This is not a Flow backup file.');
  }
}
