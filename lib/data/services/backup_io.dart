import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Platform side of backups (files, share sheet, file picker), behind small
/// interfaces so tests can pass fakes.

abstract interface class BackupFileStore {
  /// Lets the user save [content] as a normal file they can open later,
  /// suggesting [fileName]. Returns `false` when cancelled.
  Future<bool> save(
    String fileName,
    String content, {
    required String mimeType,
  });
}

abstract interface class BackupSharer {
  /// Opens the system share sheet for a file named [fileName].
  Future<void> share(
    String fileName,
    String content, {
    required String mimeType,
    required String subject,
  });
}

abstract interface class BackupFilePicker {
  /// Lets the user pick a `.json`/`.csv` file; returns its text, or `null`
  /// when cancelled.
  Future<String?> pickText();
}

/// System "Save as" window via `file_picker`, opened in Downloads. The file
/// belongs to the user: file managers show it, and it stays when the app is
/// removed (unlike the app's own folder). Needs no storage permission.
class SystemBackupFileStore implements BackupFileStore {
  const SystemBackupFileStore();

  static const _androidDownloads =
      'content://com.android.externalstorage.documents/document/'
      'primary%3ADownload';

  @override
  Future<bool> save(
    String fileName,
    String content, {
    required String mimeType,
  }) async {
    final saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: utf8.encode(content),
      mimeType: mimeType,
      initialDirectory: Platform.isAndroid ? _androidDownloads : null,
    );
    return saved != null;
  }
}

/// Android share intent via `share_plus`. The other app reads the file from
/// a temporary copy, which the system may clean up later.
class SystemBackupSharer implements BackupSharer {
  const SystemBackupSharer();

  @override
  Future<void> share(
    String fileName,
    String content, {
    required String mimeType,
    required String subject,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(content, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        subject: subject,
      ),
    );
  }
}

/// System file picker via `file_picker`.
class SystemBackupFilePicker implements BackupFilePicker {
  const SystemBackupFilePicker();

  @override
  Future<String?> pickText() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json', 'csv'],
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    try {
      return utf8.decode(bytes);
    } on FormatException {
      throw const FormatException('The file is not UTF-8 text');
    }
  }
}
