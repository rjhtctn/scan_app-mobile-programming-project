import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../scan/filter_validation.dart';

/// Tek sayfalı belge PDF'sini doğrudan bellek üzerinde oluşturur.
class ScanPdfBuilder {
  ScanPdfBuilder._();

  static Future<Uint8List> fromPng(
    Uint8List png, {
    bool addWatermark = false,
  }) async {
    if (!ScanImageValidation.isPng(png)) {
      throw const FormatException('PDF için geçerli PNG gerekli.');
    }

    final document = pw.Document(compress: true);
    final photo = pw.MemoryImage(png);
    document.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(20),
      build: (_) => pw.Stack(children: [
        pw.Positioned.fill(
          child: pw.Center(
            child: pw.Image(photo, fit: pw.BoxFit.contain),
          ),
        ),
        if (addWatermark)
          pw.Align(
            alignment: pw.Alignment.bottomRight,
            child: pw.Container(
              padding: const pw.EdgeInsets.all(8),
              color: PdfColors.white,
              child: pw.Text(
                'SCAN APP',
                style: pw.TextStyle(fontSize: 11, color: PdfColors.grey600),
              ),
            ),
          ),
      ]),
    ));
    return document.save();
  }
}
