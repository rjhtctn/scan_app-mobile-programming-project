import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperless/scan/document_geometry.dart';

void main() {
  test('Düzensiz köşe sırası sol üstten başlayarak sıralanır', () {
    final ordered = DocumentGeometry.orderNormalized([
      const Offset(0.86, 0.87),
      const Offset(0.12, 0.12),
      const Offset(0.10, 0.91),
      const Offset(0.88, 0.14),
    ]);
    expect(ordered, isNotNull);
    expect(ordered![0], const Offset(0.12, 0.12));
    expect(ordered[1], const Offset(0.88, 0.14));
    expect(ordered[2], const Offset(0.86, 0.87));
    expect(ordered[3], const Offset(0.10, 0.91));
  });

  test('Büyük görsellerde çıktı boyutu üst sınırla kısıtlanır', () {
    final corners = [
      const Offset(0.1, 0.1),
      const Offset(0.9, 0.1),
      const Offset(0.9, 0.9),
      const Offset(0.1, 0.9),
    ];
    final (width, height) = DocumentGeometry.outputSize(
      corners,
      6000,
      8000,
      maxSide: 2800,
    );
    expect(width, inInclusiveRange(16, 2800));
    expect(height, 2800);
  });

  test('İçbükey ve çakışan seçimlerde çıktı üretilmez', () {
    expect(DocumentGeometry.orderNormalized([
      const Offset(0.1, 0.1),
      const Offset(0.9, 0.1),
      const Offset(0.4, 0.3),
      const Offset(0.1, 0.9),
    ]), isNull);
    expect(() => DocumentGeometry.outputSize([
      const Offset(0.1, 0.1),
    ], 1200, 1600), throwsArgumentError);
  });
}
