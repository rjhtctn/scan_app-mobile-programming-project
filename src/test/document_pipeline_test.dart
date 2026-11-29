import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperless/scan/document_detector.dart';
import 'package:paperless/scan/perspective_rectifier.dart';
import 'package:paperless/data/draft_store.dart';

void main() {
  test('Sabit test görüntüsünde belge köşeleri bulunur', () {
    final source = File('test/fixtures/perspective_page.png').readAsBytesSync();
    final corners = DocumentDetector.detectBytes(Uint8List.fromList(source));
    expect(corners, isNotNull);
    expect(corners, hasLength(4));
    expect(corners![0].dx, lessThan(corners[1].dx));
    expect(corners[0].dy, lessThan(corners[3].dy));
  });

  test('Belge bulunamayan görselde manuel moda geçilebilir', () {
    final source = File('test/fixtures/no_document.png').readAsBytesSync();
    expect(DocumentDetector.detectBytes(Uint8List.fromList(source)), isNull);
  });

  test('Açılı dörtgenden PNG perspektif sonucu üretilir', () {
    final source = File('test/fixtures/perspective_page.png').readAsBytesSync();
    final result = PerspectiveRectifier.rectifyBytes(
      Uint8List.fromList(source),
      [
        const Offset(0.17, 0.12),
        const Offset(0.81, 0.20),
        const Offset(0.91, 0.84),
        const Offset(0.10, 0.89),
      ],
    );
    expect(DraftStore.hasPngSignature(result), isTrue);
    expect(result.length, greaterThan(1000));
  });

  test('Geçersiz köşelerle perspektif dönüşümü başlatılmaz', () {
    final source = Uint8List.fromList([1, 2, 3]);
    expect(
      () => PerspectiveRectifier.rectifyBytes(source, [Offset.zero]),
      throwsArgumentError,
    );
  });
}
