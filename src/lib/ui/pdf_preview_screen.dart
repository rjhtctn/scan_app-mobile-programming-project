import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:printing/printing.dart';

/// Cihazda kaydedilmiş PDF'i görüntüler; paylaşım/çıktı sistem seçenekleridir.
class ScanPdfPreviewScreen extends StatelessWidget {
  const ScanPdfPreviewScreen({super.key, required this.pdfPath});
  final String pdfPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF önizleme')),
      body: PdfPreview(
        build: (_) => File(pdfPath).readAsBytes(),
        pdfFileName: p.basename(pdfPath),
        allowPrinting: true,
        allowSharing: true,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
      ),
    );
  }
}
