import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Keeps the host's game so it survives the app being closed.
abstract interface class SaveStore {
  /// The saved game, or null if there is none or it can't be read.
  Future<Map<String, Object?>?> load();

  Future<void> save(Map<String, Object?> game);

  Future<void> clear();
}

/// Saves to one file. It holds every secret, so keep it in private storage.
final class FileSaveStore implements SaveStore {
  FileSaveStore(this.file);

  final File file;

  File get _draft => File('${file.path}.tmp');

  @override
  Future<Map<String, Object?>?> load() async {
    try {
      final json = jsonDecode(await file.readAsString());
      return json is Map<String, Object?> ? json : null;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> save(Map<String, Object?> game) async {
    // Replacing the file in one step means a crash can't leave half a save.
    await _draft.writeAsString(jsonEncode(game), flush: true);
    await _draft.rename(file.path);
  }

  @override
  Future<void> clear() async {
    if (await file.exists()) await file.delete();
  }
}
