import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../pdf/pdf_builder.dart';

/// Yerel PDF arşivi; uygulama belgeleri klasörü altında saklanır.
class PdfStore {
  PdfStore._();

  static Future<Directory> _folder() async {
    final appDocuments = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(appDocuments.path, 'scan_pdfs'));
    await folder.create(recursive: true);
    return folder;
  }

  static bool isPdf(Uint8List bytes) {
    const signature = <int>[37, 80, 68, 70, 45]; // %PDF-
    if (bytes.length < signature.length) return false;
    for (var i = 0; i < signature.length; i++) {
      if (bytes[i] != signature[i]) return false;
    }
    return true;
  }

  static Future<String> saveImageAsPdf(
    Uint8List png, {
    bool watermark = false,
  }) async {
    final pdf = await ScanPdfBuilder.fromPng(png, addWatermark: watermark);
    return savePdf(pdf);
  }

  static Future<String> savePdf(Uint8List bytes) async {
    if (!isPdf(bytes)) throw const FormatException('PDF verisi geçersiz.');
    final directory = await _folder();
    final filename = 'scan_${DateTime.now().microsecondsSinceEpoch}.pdf';
    final destination = File(p.join(directory.path, filename));
    final writingFile = File('${destination.path}.writing');
    try {
      await writingFile.writeAsBytes(bytes, flush: true);
      await writingFile.rename(destination.path);
      return destination.path;
    } finally {
      if (await writingFile.exists()) await writingFile.delete();
    }
  }

  static Future<List<File>> listDocuments() async {
    final folder = await _folder();
    final documents = <File>[];
    await for (final entry in folder.list()) {
      if (entry is! File) continue;
      if (p.extension(entry.path).toLowerCase() != '.pdf') continue;
      if (!p.basename(entry.path).startsWith('scan_')) continue;
      if (await entry.length() < 5) continue;
      final raf = await entry.open();
      try {
        if (!isPdf(await raf.read(5))) continue;
      } finally {
        await raf.close();
      }
      documents.add(entry);
    }
    documents.sort((a, b) => b.path.compareTo(a.path));
    return documents;
  }
}
