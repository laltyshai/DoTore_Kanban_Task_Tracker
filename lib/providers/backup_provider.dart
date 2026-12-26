import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/backup_data.dart';
import '../data/repositories/settings_repository.dart';
import '../data/services/backup_codec.dart';
import '../data/services/backup_io.dart';
import '../data/services/backup_merge.dart';
import 'repository_providers.dart';
import 'settings_provider.dart';
import 'tasks_provider.dart';

// Platform services; overridden with fakes in tests.
final backupFileStoreProvider = Provider<BackupFileStore>(
  (ref) => const SystemBackupFileStore(),
);
final backupSharerProvider = Provider<BackupSharer>(
  (ref) => const SystemBackupSharer(),
);
final backupFilePickerProvider = Provider<BackupFilePicker>(
  (ref) => const SystemBackupFilePicker(),
);

/// Counts shown on the backup screen: board tasks and Messy Can ideas.
final backupSummaryProvider = Provider<({int tasks, int ideas})>((ref) {
  final all = ref.watch(tasksProvider);
  final ideas = all.where((t) => t.isMessyCan).length;
  return (tasks: all.length - ideas, ideas: ideas);
});

/// Export: saves or shares a backup file. Loading while that is running.
final exportProvider = NotifierProvider<ExportNotifier, AsyncValue<void>>(
  ExportNotifier.new,
);

class ExportNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Lets the user save a backup file. Returns its suggested name, or `null`
  /// when they cancelled.
  Future<String?> save(BackupFormat format) => _run(format, (name, text) async {
    final saved = await ref
        .read(backupFileStoreProvider)
        .save(name, text, mimeType: format.mimeType);
    return saved ? name : null;
  });

  /// Opens the share sheet with a backup file.
  Future<void> share(BackupFormat format) => _run(
    format,
    (name, text) => ref
        .read(backupSharerProvider)
        .share(
          name,
          text,
          mimeType: format.mimeType,
          subject: 'Task Tracker backup (${format.label})',
        ),
  );

  /// Encodes the current data and hands it to [action], tracking progress.
  Future<T> _run<T>(
    BackupFormat format,
    Future<T> Function(String fileName, String text) action,
  ) async {
    state = const AsyncLoading();
    try {
      final now = ref.read(clockProvider)();
      final data = BackupData(
        schemaVersion: SettingsRepository.currentSchemaVersion,
        exportedAt: now,
        settings: ref.read(settingsProvider),
        tasks: ref.read(tasksProvider),
      );
      final result = await action(
        format.fileName(now),
        format.codec.encode(data),
      );
      state = const AsyncData(null);
      return result;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

/// Import flow state: parsed backup + preview, or an error message.
@immutable
class ImportState {
  const ImportState({
    this.data,
    this.preview,
    this.error,
    this.busy = false,
    this.applied,
  });

  final BackupData? data;
  final ImportPreview? preview;

  /// User-readable reason the last load/apply failed.
  final String? error;
  final bool busy;

  /// Set once the import was written.
  final ImportMode? applied;

  bool get canApply => data != null && !busy && applied == null;
}

final importProvider =
    NotifierProvider.autoDispose<ImportNotifier, ImportState>(
      ImportNotifier.new,
    );

class ImportNotifier extends Notifier<ImportState> {
  @override
  ImportState build() => const ImportState();

  /// Forgets a loaded backup or error (e.g. when the pasted text changes).
  void clear() {
    if (state.data != null || state.error != null) {
      state = const ImportState();
    }
  }

  /// Parses and validates [text]; nothing is written yet.
  void load(String text) {
    if (text.trim().isEmpty) {
      state = const ImportState(error: 'Paste a backup or pick a file first.');
      return;
    }
    try {
      final data = BackupFormat.detect(text).codec.decode(text);
      state = ImportState(
        data: data,
        preview: ImportPreview.of(
          current: ref.read(tasksProvider),
          incoming: data.tasks,
        ),
      );
    } on FormatException catch (e) {
      state = ImportState(error: 'Could not read the backup: ${e.message}');
    }
  }

  /// Picks a file and loads it. Returns its text (or `null` if cancelled).
  Future<String?> pickFile() async {
    state = const ImportState(busy: true);
    try {
      final text = await ref.read(backupFilePickerProvider).pickText();
      if (!ref.mounted) return text;
      if (text == null) {
        state = const ImportState();
      } else {
        load(text);
      }
      return text;
    } catch (e) {
      if (ref.mounted) {
        state = ImportState(error: 'Could not open the file: $e');
      }
      return null;
    }
  }

  /// Writes the loaded backup. Restore replaces everything (and settings, if
  /// the backup has them); merge adds new and newer tasks.
  Future<void> apply(ImportMode mode) async {
    final data = state.data;
    if (data == null || !state.canApply) return;
    final preview = state.preview;
    state = ImportState(data: data, preview: preview, busy: true);

    final tasks = ref.read(tasksProvider.notifier);
    final settings = ref.read(settingsProvider.notifier);
    try {
      switch (mode) {
        case ImportMode.restore:
          await tasks.replaceAll(data.tasks);
          if (data.settings case final s?) await settings.replace(s);
        case ImportMode.merge:
          await tasks.upsertAll(
            tasksToMerge(
              current: ref.read(tasksProvider),
              incoming: data.tasks,
            ),
          );
          await settings.replace(
            mergeSettings(ref.read(settingsProvider), data.settings),
          );
      }
      if (ref.mounted) {
        state = ImportState(data: data, preview: preview, applied: mode);
      }
    } catch (e) {
      debugPrint('Import failed: $e');
      if (ref.mounted) {
        state = ImportState(
          data: data,
          preview: preview,
          error: 'Import failed: $e',
        );
      }
    }
  }
}
