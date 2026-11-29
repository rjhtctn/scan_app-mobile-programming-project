import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:opencv_dart/opencv_dart.dart' as cv;

import 'document_geometry.dart';
import 'manual_crop.dart';

/// Kullanıcının onayladığı dört köşeyi dikdörtgene dönüştürür.
/// Otomatik ve manuel köşe seçimleri aynı perspektif işleminden geçer.
class PerspectiveRectifier {
  PerspectiveRectifier._();

  static Future<Uint8List> rectify(
    String imagePath,
    List<Offset> normalizedCorners,
  ) async {
    return rectifyBytes(
      await File(imagePath).readAsBytes(),
      normalizedCorners,
    );
  }

  static Uint8List rectifyBytes(
    Uint8List sourceBytes,
    List<Offset> normalizedCorners,
  ) {
    if (!CropGeometry.isValidNormalized(normalizedCorners)) {
      throw ArgumentError('Geçerli dörtgen seçilmedi.');
    }
    final source = cv.imdecode(sourceBytes, cv.IMREAD_COLOR);
    cv.VecPoint? from;
    cv.VecPoint? to;
    cv.Mat? transform;
    cv.Mat? corrected;
    try {
      if (source.isEmpty) throw const FormatException('Fotoğraf okunamadı.');
      final (targetWidth, targetHeight) = DocumentGeometry.outputSize(
        normalizedCorners,
        source.cols,
        source.rows,
      );
      from = cv.VecPoint.fromList([
        for (final corner in normalizedCorners)
          cv.Point(
            (corner.dx * (source.cols - 1)).round(),
            (corner.dy * (source.rows - 1)).round(),
          ),
      ]);
      to = cv.VecPoint.fromList([
        cv.Point(0, 0),
        cv.Point(targetWidth - 1, 0),
        cv.Point(targetWidth - 1, targetHeight - 1),
        cv.Point(0, targetHeight - 1),
      ]);
      transform = cv.getPerspectiveTransform(from, to);
      corrected = cv.warpPerspective(
        source,
        transform,
        (targetWidth, targetHeight),
        flags: cv.INTER_LINEAR,
      );
      final (success, png) = cv.imencode('.png', corrected);
      if (!success || png.isEmpty) {
        throw StateError('Perspektif düzeltme çıktısı kaydedilemedi.');
      }
      return png;
    } finally {
      corrected?.dispose();
      transform?.dispose();
      to?.dispose();
      from?.dispose();
      source.dispose();
    }
  }
}
