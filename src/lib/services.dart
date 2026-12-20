import 'dart:io';

import 'package:path/path.dart' as p;

import 'data/db.dart';
import 'data/file_store.dart';
import 'data/scan_repo.dart';
import 'data/settings_repo.dart';
import 'ocr/ocr_service.dart';

class Services {
  static late SettingsRepo settings;
  static late ScanRepo repo;
  static final FileStore files = FileStore();
  static final OcrService ocr = OcrService();

  static Future<void> init() async {
    final db = await AppDb.instance.database;
    try {
      final d = await files.sessionDir();
      if (await d.exists()) await d.delete(recursive: true);
    } catch (_) {}
    settings = SettingsRepo();
    repo = ScanRepo();
    // The preceding project release stored PDFs in generation directories.
    // Keep schema v3 and copy them to the current canonical location on upgrade.
    final legacyPdfs = await db.query(
      'scans',
      columns: ['id', 'exportPath'],
      where: 'format = ? AND exportPath IS NOT NULL AND deletedAt IS NULL',
      whereArgs: ['PDF'],
    );
    for (final row in legacyPdfs) {
      try {
        final scanId = row['id'] as String;
        final source = File(row['exportPath'] as String);
        final dir = await files.scanDir(scanId);
        final target = File(p.join(dir.path, 'document.pdf'));
        if (!await target.exists() && await source.exists()) {
          final staged = await source.copy('${target.path}.migration');
          await staged.rename(target.path);
        }
        if (await target.exists()) {
          await db.update('scans', {'exportPath': null},
              where: 'id = ?', whereArgs: [scanId]);
        }
      } catch (_) {
        // Preserve the original PDF and retry on the next launch.
      }
    }
    try {
      await repo.purgeDeleted();
    } catch (_) {}
  }
}
