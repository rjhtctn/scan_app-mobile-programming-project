import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:paperless/scan/document_filters.dart';
import 'package:paperless/scan/filter_validation.dart';

Future<Uint8List> createShadowExample() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final paint = ui.Paint();
  paint.color = const ui.Color(0xFF999999);
  canvas.drawRect(const ui.Rect.fromLTWH(0, 0, 80, 100), paint);
  paint.color = const ui.Color(0xFFF5F5F5);
  canvas.drawRect(const ui.Rect.fromLTWH(80, 0, 80, 100), paint);
  paint.color = const ui.Color(0xFF191919);
  canvas.drawRect(const ui.Rect.fromLTWH(15, 40, 125, 4), paint);
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(160, 100);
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

  test('Filtreler PNG üretir ve görüntünün boyutunu korur', () async {
    final source = await createShadowExample();
    for (final mode in ScanFilter.values) {
      final output = DocumentFilters.processBytes(source, filter: mode);
      expect(ScanImageValidation.isPng(output), isTrue);
      final codec = await ui.instantiateImageCodec(output);
      try {
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 160);
        expect(frame.image.height, 100);
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
    }
  });

  test('Gölge azaltma önizlemesi ayrı PNG üretir', () async {
    final source = await createShadowExample();
    final output = DocumentFilters.processBytes(
      source, reduceShadows: true,
    );
    expect(ScanImageValidation.isPng(output), isTrue);
    expect(output, isNot(orderedEquals(source)));
  });

  test('Gölge azaltma siyah-beyaz filtreyle birlikte kullanılabilir', () async {
    final source = await createShadowExample();
    final output = DocumentFilters.processBytes(
      source, reduceShadows: true, filter: ScanFilter.blackWhite,
    );
    expect(ScanImageValidation.isPng(output), isTrue);
  });

  test('Boş veya bozuk görüntü reddedilir', () {
    expect(
      () => DocumentFilters.processBytes(Uint8List(0)),
      throwsFormatException,
    );
  });
}
