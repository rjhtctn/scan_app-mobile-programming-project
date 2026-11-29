import 'dart:math' as math;
import 'dart:ui';

import 'manual_crop.dart';

/// Dört köşeli belge seçimlerinin ortak koordinat sistemi.
/// Noktalar sol üst, sağ üst, sağ alt, sol alt sırasındadır.
class DocumentGeometry {
  DocumentGeometry._();

  static List<Offset>? orderNormalized(List<Offset> points) {
    if (points.length != 4) return null;
    if (points.any((p) => !p.dx.isFinite || !p.dy.isFinite)) return null;

    final center = Offset(
      points.map((p) => p.dx).reduce((a, b) => a + b) / 4,
      points.map((p) => p.dy).reduce((a, b) => a + b) / 4,
    );
    final ordered = List<Offset>.of(points)..sort((a, b) {
      final aa = math.atan2(a.dy - center.dy, a.dx - center.dx);
      final bb = math.atan2(b.dy - center.dy, b.dx - center.dx);
      return aa.compareTo(bb);
    });

    var topLeft = 0;
    var smallestSum = double.infinity;
    for (var i = 0; i < 4; i++) {
      final sum = ordered[i].dx + ordered[i].dy;
      if (sum < smallestSum) {
        smallestSum = sum;
        topLeft = i;
      }
    }
    final result = List.generate(4, (i) => ordered[(topLeft + i) % 4]);
    return CropGeometry.isValidNormalized(result) ? result : null;
  }

  static double distance(Offset a, Offset b) => (a - b).distance;

  /// Hedef boyut, karşılıklı kenarların en uzununa göre bulunur.
  /// Gerçek görüntü boyutuna göre pikselleştirilir ve aşırı büyüme engellenir.
  static (int, int) outputSize(
    List<Offset> corners,
    int imageWidth,
    int imageHeight, {
    int maxSide = 3200,
  }) {
    if (!CropGeometry.isValidNormalized(corners)) {
      throw ArgumentError('Perspektif dönüşümü için geçerli dörtgen seçin.');
    }
    if (imageWidth <= 0 || imageHeight <= 0 || maxSide < 16) {
      throw ArgumentError('Geçersiz görüntü boyutları.');
    }
    Offset pixels(Offset p) => Offset(
      p.dx * (imageWidth - 1),
      p.dy * (imageHeight - 1),
    );
    final tl = pixels(corners[0]);
    final tr = pixels(corners[1]);
    final br = pixels(corners[2]);
    final bl = pixels(corners[3]);
    final width = math.max(distance(tl, tr), distance(bl, br)) + 1;
    final height = math.max(distance(tl, bl), distance(tr, br)) + 1;
    if (width < 16 || height < 16) {
      throw StateError('Seçilen alan çok küçük.');
    }
    final scale = math.min(1.0, maxSide / math.max(width, height));
    return (
      (width * scale).round().clamp(16, maxSide).toInt(),
      (height * scale).round().clamp(16, maxSide).toInt(),
    );
  }
}
