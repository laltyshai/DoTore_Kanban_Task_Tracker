import 'package:flutter_application_3_11/data/services/backup_io.dart';

/// Keeps "saved" files in memory, by name. With [cancel] set, acts as if the
/// user closed the save window.
class FakeBackupFileStore implements BackupFileStore {
  final files = <String, String>{};
  bool cancel = false;

  @override
  Future<bool> save(
    String fileName,
    String content, {
    required String mimeType,
  }) async {
    if (!cancel) files[fileName] = content;
    return !cancel;
  }
}

/// Records share requests instead of opening the share sheet.
class FakeBackupSharer implements BackupSharer {
  final shared = <({String fileName, String content, String mimeType})>[];

  @override
  Future<void> share(
    String fileName,
    String content, {
    required String mimeType,
    required String subject,
  }) async =>
      shared.add((fileName: fileName, content: content, mimeType: mimeType));
}

/// Returns [text] as if the user picked a file (null = cancelled).
class FakeBackupFilePicker implements BackupFilePicker {
  FakeBackupFilePicker(this.text);

  String? text;

  @override
  Future<String?> pickText() async => text;
}
