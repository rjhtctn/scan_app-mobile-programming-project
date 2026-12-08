import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:opencv_dart/opencv_dart.dart' as cv;

import 'document_geometry.dart';

/// Belge sınırlarını farklı ışık ve arka plan koşullarında arar.
/// Geçerli bir aday bulunamazsa null döner; manuel seçim kullanılabilir.
class DocumentDetector {
  DocumentDetector._();

  static Future<List<Offset>?> detect(String imagePath) async {
    return detectBytes(await File(imagePath).readAsBytes());
  }

  static List<Offset>? detectBytes(Uint8List bytes) {
    final matrices = <cv.Mat>[];
    try {
      final original = cv.imdecode(bytes, cv.IMREAD_COLOR);
      matrices.add(original);
      if (original.isEmpty || original.cols < 40 || original.rows < 40) {
        return null;
      }

      // İşlem maliyetini sınırlamak için algılamayı küçük kopyada yaparız.
      final longest = math.max(original.cols, original.rows);
      final scale = math.min(1.0, 960 / longest);
      final width = math.max(1, (original.cols * scale).round());
      final height = math.max(1, (original.rows * scale).round());
      final small = scale < 1
          ? cv.resize(original, (width, height))
          : cv.Mat.fromMat(original, copy: true);
      matrices.add(small);

      final gray = cv.cvtColor(small, cv.COLOR_BGR2GRAY);
      matrices.add(gray);
      final blurred = cv.gaussianBlur(gray, (5, 5), 1.2);
      matrices.add(blurred);
      final softBlur = cv.gaussianBlur(gray, (9, 9), 1.2);
      matrices.add(softBlur);

      final imageArea = width * height;
      _DocumentCandidate? best;

      List<Offset>? normalizePoints(Iterable<(double, double)> points) {
        final normalized = [
          for (final (x, y) in points)
            Offset(
              (x / (width - 1)).clamp(0.0, 1.0).toDouble(),
              (y / (height - 1)).clamp(0.0, 1.0).toDouble(),
            ),
        ];
        return DocumentGeometry.orderNormalized(normalized);
      }

      // Çok küçük, neredeyse tüm görüntüyü kaplayan ya da aşırı dar
      // dörtgenler otomatik kırpma için güvenilir kabul edilmez.
      void evaluate(List<Offset>? points, double contourArea, double penalty) {
        if (points == null) return;
        var twiceArea = 0.0;
        var shortestSide = double.infinity;
        for (var i = 0; i < 4; i++) {
          final a = points[i];
          final b = points[(i + 1) % 4];
          twiceArea += a.dx * b.dy - b.dx * a.dy;
          shortestSide = math.min(shortestSide, (a - b).distance);
        }
        final polygonArea = twiceArea.abs() / 2;
        if (polygonArea < 0.09 || polygonArea > 0.93 || shortestSide < 0.14) {
          return;
        }
        final fill = (contourArea / (imageArea * polygonArea))
            .clamp(0.0, 1.0)
            .toDouble();
        if (fill < 0.42) return;
        final score = polygonArea * (0.65 + 0.35 * fill) * penalty;
        if (best == null || score > best!.score) {
          best = _DocumentCandidate(points, score);
        }
      }

      void inspectEdges(cv.Mat edges, int closingSize) {
        final kernel = cv.getStructuringElement(
          cv.MORPH_RECT,
          (closingSize, closingSize),
        );
        cv.Mat? closed;
        cv.Contours? contours;
        cv.VecVec4i? hierarchy;
        try {
          // Kapama, özellikle kıvrılmış fişlerdeki kopuk dış kenarları birleştirir.
          closed = cv.morphologyEx(edges, cv.MORPH_CLOSE, kernel);
          final (found, related) = cv.findContours(
            closed,
            cv.RETR_LIST,
            cv.CHAIN_APPROX_SIMPLE,
          );
          contours = found;
          hierarchy = related;

          // İçerideki metin ve küçük QR konturları elenir.
          for (var i = 0; i < contours.length; i++) {
            final contour = contours[i];
            final area = cv.contourArea(contour).abs();
            if (area < imageArea * 0.08 || area > imageArea * 0.94) {
              continue;
            }
            final perimeter = cv.arcLength(contour, true);
            if (perimeter < 50) continue;

            var foundQuadrilateral = false;
            for (final epsilon in [0.018, 0.028, 0.045, 0.065, 0.09]) {
              final quad = cv.approxPolyDP(contour, perimeter * epsilon, true);
              try {
                if (quad.length != 4 || !cv.isContourConvex(quad)) {
                  continue;
                }
                final points = normalizePoints([
                  for (final p in quad) (p.x.toDouble(), p.y.toDouble()),
                ]);
                if (points == null) continue;
                evaluate(points, area, 1.0);
                foundQuadrilateral = true;
                break;
              } finally {
                quad.dispose();
              }
            }
            if (foundQuadrilateral) continue;

            // Üst kenarı kıvrımlı belgelerde konturun dışbükey zarfından
            // dört köşe çıkabilir; bu adaylar doğrudan konturdan biraz
            // daha düşük öncelikle değerlendirilir.
            var foundHull = false;
            final hullMat = cv.convexHull(contour);
            try {
              final hull = cv.VecPoint.fromMat(hullMat);
              try {
                final hullPerimeter = cv.arcLength(hull, true);
                if (hullPerimeter > 50) {
                  for (final epsilon in [0.025, 0.04, 0.06, 0.085]) {
                    final quad = cv.approxPolyDP(
                      hull,
                      hullPerimeter * epsilon,
                      true,
                    );
                    try {
                      if (quad.length != 4 || !cv.isContourConvex(quad)) {
                        continue;
                      }
                      final points = normalizePoints([
                        for (final p in quad) (p.x.toDouble(), p.y.toDouble()),
                      ]);
                      if (points == null) continue;
                      evaluate(points, area, 0.93);
                      foundHull = true;
                      break;
                    } finally {
                      quad.dispose();
                    }
                  }
                }
              } finally {
                hull.dispose();
              }
            } finally {
              hullMat.dispose();
            }
            if (foundHull) continue;

            // Dört köşe bulunamayan ancak dolu, büyük konturlar için
            // döndürülmüş en küçük kapsayıcı dikdörtgeni yedek olarak dener.
            final rect = cv.minAreaRect(contour);
            try {
              final box = rect.points;
              try {
                final points = normalizePoints([
                  for (final p in box) (p.x, p.y),
                ]);
                if (points == null) continue;
                var boxArea = 0.0;
                for (var j = 0; j < 4; j++) {
                  final p = points[j];
                  final n = points[(j + 1) % 4];
                  boxArea += p.dx * n.dy - n.dx * p.dy;
                }
                boxArea = boxArea.abs() * imageArea / 2;
                // Sadece parçalı kenarlardan oluşan büyük dikdörtgenler
                // yanlış pozitif üretebilir; doluluk şartı uygularız.
                if (boxArea > 0 && area / boxArea >= 0.68) {
                  evaluate(points, area, 0.85);
                }
              } finally {
                box.dispose();
              }
            } finally {
              rect.dispose();
            }
          }
        } finally {
          hierarchy?.dispose();
          contours?.dispose();
          closed?.dispose();
          kernel.dispose();
        }
      }

      void inspectCanny(cv.Mat source, double low, double high, int close) {
        final edges = cv.canny(source, low, high);
        try {
          inspectEdges(edges, close);
        } finally {
          edges.dispose();
        }
      }

      // Normal görüntü, düşük kontrast ve kopuk kenarlar için kademeli arama.
      inspectCanny(blurred, 65, 170, 3);
      inspectCanny(blurred, 30, 95, 9);
      inspectCanny(softBlur, 20, 60, 21);

      // Yerel aydınlatma değişimlerinde alternatif kenar haritası.
      final adaptive = cv.adaptiveThreshold(
        blurred,
        255,
        cv.ADAPTIVE_THRESH_GAUSSIAN_C,
        cv.THRESH_BINARY,
        31,
        8,
      );
      try {
        inspectCanny(adaptive, 40, 120, 9);
      } finally {
        adaptive.dispose();
      }

      return best?.corners;
    } finally {
      for (final mat in matrices.reversed) {
        mat.dispose();
      }
    }
  }
}

class _DocumentCandidate {
  const _DocumentCandidate(this.corners, this.score);

  final List<Offset> corners;
  final double score;
}
