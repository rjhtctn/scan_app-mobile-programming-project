import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:opencv_dart/opencv_dart.dart' as cv;

import 'document_geometry.dart';

/// OpenCV ile en geniş, düzgün dörtgen belge konturunu arar.
/// Algılama kesin değildir: sonuç yoksa kullanıcı manuel seçim yapabilir.
class DocumentDetector {
  DocumentDetector._();

  static Future<List<Offset>?> detect(String imagePath) async {
    return detectBytes(await File(imagePath).readAsBytes());
  }

  static List<Offset>? detectBytes(Uint8List bytes) {
    final matrices = <cv.Mat>[];
    cv.Contours? contours;
    cv.VecVec4i? hierarchy;
    try {
      final original = cv.imdecode(bytes, cv.IMREAD_COLOR);
      matrices.add(original);
      if (original.isEmpty || original.cols < 40 || original.rows < 40) {
        return null;
      }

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
      final edges = cv.canny(blurred, 65, 170);
      matrices.add(edges);
      final kernel = cv.getStructuringElement(cv.MORPH_RECT, (3, 3));
      matrices.add(kernel);
      final connected = cv.dilate(edges, kernel, iterations: 1);
      matrices.add(connected);

      final (foundContours, foundHierarchy) = cv.findContours(
        connected,
        cv.RETR_LIST,
        cv.CHAIN_APPROX_SIMPLE,
      );
      contours = foundContours;
      hierarchy = foundHierarchy;

      final imageArea = width * height;
      var bestArea = 0.0;
      List<Offset>? best;

      for (var i = 0; i < contours.length; i++) {
        final contour = contours[i];
        final area = cv.contourArea(contour).abs();
        if (area < imageArea * 0.10 || area > imageArea * 0.98 || area <= bestArea) {
          continue;
        }
        final perimeter = cv.arcLength(contour, true);
        if (perimeter < 50) continue;
        for (final epsilonFactor in [0.018, 0.028, 0.045]) {
          final quad = cv.approxPolyDP(contour, perimeter * epsilonFactor, true);
          try {
            if (quad.length != 4 || !cv.isContourConvex(quad)) continue;
            final points = [
              for (final p in quad)
                Offset(
                  (p.x / (width - 1)).clamp(0.0, 1.0).toDouble(),
                  (p.y / (height - 1)).clamp(0.0, 1.0).toDouble(),
                ),
            ];
            final ordered = DocumentGeometry.orderNormalized(points);
            if (ordered == null) continue;
            best = ordered;
            bestArea = area;
            break;
          } finally {
            quad.dispose();
          }
        }
      }
      return best;
    } finally {
      hierarchy?.dispose();
      contours?.dispose();
      for (final mat in matrices.reversed) {
        mat.dispose();
      }
    }
  }
}
