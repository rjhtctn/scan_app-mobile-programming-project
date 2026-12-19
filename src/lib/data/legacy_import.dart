import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:printing/printing.dart';

import '../scan/cv_service.dart';
import '../scan/session.dart';
import '../services.dart';
import 'document_store.dart';
import 'draft_store.dart';
import 'models.dart';
import 'pdf_store.dart';

/// Dokuzuncu hafta kayıtlarını kullanıcı isterse yeni arşive kopyalar.
/// Kaynak dosyaları silmez; tamamlanan dosyaları tekrar içe aktarmaz.
class LegacyImport {
  static Future<(int, int)> run() async {
    var imported = 0;
    var failed = 0;
    final entries = [
      for (final f in await DraftStore.listCrops()) (f, 'JPG'),
      for (final f in await PdfStore.listDocuments()) (f, 'PDF'),
    ];
    final dir = await Services.files.sessionDir();
    final temp = await dir.createTemp('legacy_');
    try {
      for (final (file, format) in entries) {
        final key = 'legacy_${format}_${p.basename(file.path)}';
        try {
          if (await Services.settings.get(key, 'false') == 'true') continue;
          if (await Services.repo.getScan(key) == null) {
            final sources = <String>[];
            if (format == 'PDF') {
              final bytes = await file.readAsBytes();
              var index = 0;
              await for (final page in Printing.raster(bytes, dpi: 180)) {
                final png = File(p.join(temp.path, 'page_${index++}.png'));
                await png.writeAsBytes(await page.toPng());
                sources.add(await _jpeg(png, temp));
              }
            } else {
              sources.add(await _jpeg(file, temp));
            }
            await DocumentStore.create(
              id: key,
              title: p.basenameWithoutExtension(file.path),
              format: format,
              mode: ScanMode.document,
              sources: sources,
              runOcr: false,
              existingPdf: format == 'PDF' ? file.path : null,
            );
            imported++;
          }
          await Services.settings.set(key, 'true');
        } catch (_) {
          failed++;
        }
      }
    } finally {
      try { await temp.delete(recursive: true); } on FileSystemException { /* later cleanup */ }
    }
    return (imported, failed);
  }

  static Future<String> _jpeg(File source, Directory dir) async {
    final bytes = await CvService.applyFilter(source.path, EditFilter.original, 1.0);
    final out = File(p.join(dir.path, '${DateTime.now().microsecondsSinceEpoch}.jpg'));
    await out.writeAsBytes(bytes, flush: true);
    return out.path;
  }
}
