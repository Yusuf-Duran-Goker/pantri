import 'dart:convert';

import 'package:file_picker/file_picker.dart';

/// Saves and opens backup files where the user wants them, such as the
/// Downloads folder or Google Drive. The phone's own file screen does the
/// choosing, so the app needs no storage permission.
abstract interface class BackupFiles {
  /// False when the user closed the file screen.
  Future<bool> save(String name, String text);

  /// Null when the user closed the file screen. Throws a [FormatException]
  /// for a file that cannot be a backup.
  Future<String?> open();
}

class PhoneBackupFiles implements BackupFiles {
  /// Far more than any list needs; keeps a picked video out of memory.
  static const _maxBytes = 5 * 1024 * 1024;

  @override
  Future<bool> save(String name, String text) async =>
      await FilePicker.saveFile(
        fileName: name,
        bytes: utf8.encode(text),
        mimeType: 'application/json',
      ) !=
      null;

  @override
  Future<String?> open() async {
    // Some file apps do not know .json, so every file can be picked.
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    if ((await file.length() ?? 0) > _maxBytes) {
      throw const FormatException('Too big for a backup');
    }
    return utf8.decode(await file.readAsBytes());
  }
}
