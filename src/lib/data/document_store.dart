import 'dart:io';

import 'package:path/path.dart' as p;

import '../services.dart';
import 'models.dart';
import 'pdf_exporter.dart';

/// SQLite satırları ancak yeni belge dosyalarının tamamı hazırken değiştirilir.
/// Düzenleme başarısızsa önceki sayfalar ve PDF olduğu gibi kalır.
class DocumentStore {
  static Future<String> pdfPath(ScanRec scan) async {
    if (scan.exportPath != null) return scan.exportPath!;
    final dir = await Services.files.scanDir(scan.id);
    return p.join(dir.path, 'document.pdf'); // eski Paperless sürümleri
  }

  static Future<void> create({
    required String id,
    required String title,
    required String format,
    required ScanMode mode,
    String? folderId,
    required List<String> sources,
    required bool runOcr,
    void Function()? onOcrFailed,
    String? existingPdf,
  }) async {
    final dir = await Services.files.newGeneration(id);
    try {
      final pages = await Services.files.copyPages(dir, sources);
      final String? export;
      if (format == 'PDF' && existingPdf != null) {
        final path = p.join(dir.path, 'document.pdf');
        await File(existingPdf).copy(path);
        export = path;
      } else {
        export = await _export(dir, format, pages);
      }
      String? text;
      if (runOcr) {
        try {
          text = await Services.ocr.recognize(pages);
        } catch (_) {
          onOcrFailed?.call();
        }
      }
      await Services.repo.createScan(id: id, title: title, format: format,
          mode: mode, folderId: folderId, pagePaths: pages, ocrText: text,
          exportPath: export);
    } catch (_) {
      await _discard(dir);
      rethrow;
    }
  }

  static Future<void> replace(ScanRec scan, List<String> ordered) async {
    final oldPages = await Services.repo.getPages(scan.id);
    final oldExport = scan.format == 'PDF' ? await pdfPath(scan) : null;
    final dir = await Services.files.newGeneration(scan.id);
    try {
      final pages = await Services.files.copyPages(dir, ordered);
      final export = await _export(dir, scan.format, pages);
      await Services.repo.replacePages(scan.id, pages, exportPath: export);
    } catch (_) {
      await _discard(dir);
      rethrow;
    }
    // Yeni kayıt tamamlandı. Eski dosyaları bundan sonra temizle.
    for (final path in [
      ...oldPages.map((page) => page.imagePath),
      if (oldExport != null) oldExport,
    ]) {
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } on FileSystemException {
        // Bir temizlik hatası sağlam yeni kaydı geçersiz hale getirmemeli.
      }
    }
  }

  static Future<String?> _export(
      Directory dir, String format, List<String> pages) async {
    if (format != 'PDF') return null;
    final out = File(p.join(dir.path, 'document.pdf'));
    await PdfExporter.create(pages, out);
    return out.path;
  }

  static Future<void> _discard(Directory dir) async {
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } on FileSystemException {
      // Asıl hatayı örtme.
    }
  }
}
