import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperless/scan/document_detector.dart';

void main() {
  test('Düşük kontrastlı ve gölgeli fişte belge sınırları bulunur', () {
    final bytes = File('test/fixtures/uneven_lighting_receipt.png')
        .readAsBytesSync();
    final corners = DocumentDetector.detectBytes(Uint8List.fromList(bytes));

    expect(corners, isNotNull);
    expect(corners, hasLength(4));
    final points = corners!;
    expect(points[0].dx, inInclusiveRange(0.12, 0.35));
    expect(points[0].dy, inInclusiveRange(0.08, 0.30));
    expect(points[2].dx, inInclusiveRange(0.60, 0.85));
    expect(points[2].dy, inInclusiveRange(0.85, 1.0));
  });

  test('Boş arka plan yanlışlıkla belge olarak seçilmez', () {
    final bytes = File('test/fixtures/no_document.png').readAsBytesSync();
    expect(DocumentDetector.detectBytes(Uint8List.fromList(bytes)), isNull);
  });
}
