import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:paperless/data/pdf_store.dart';
import 'package:paperless/pdf/pdf_builder.dart';

Future<Uint8List> makePng() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(const ui.Color(0xFFFFFFFF), ui.BlendMode.src);
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(128, 180);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return Uint8List.fromList(data!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PNG tek sayfalı PDF dosyasına dönüştürülür', () async {
    final pdf = await ScanPdfBuilder.fromPng(await makePng());
    expect(PdfStore.isPdf(pdf), isTrue);
    expect(pdf.length, greaterThan(300));
  });

  test('Filigran seçeneğiyle de PDF üretilir', () async {
    final pdf = await ScanPdfBuilder.fromPng(
      await makePng(), addWatermark: true,
    );
    expect(PdfStore.isPdf(pdf), isTrue);
  });

  test('Geçersiz PNG girdisi PDF olarak işlenmez', () async {
    await expectLater(
      ScanPdfBuilder.fromPng(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
  });
}
