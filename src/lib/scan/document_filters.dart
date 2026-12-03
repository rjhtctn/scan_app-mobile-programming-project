import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:opencv_dart/opencv_dart.dart' as cv;

/// Belge önizlemesinde kullanılabilen yerel görüntü düzenleme modları.
enum ScanFilter { original, grayscale, blackWhite, contrast }

extension ScanFilterLabel on ScanFilter {
  String get title => switch (this) {
    ScanFilter.original => 'Orijinal',
    ScanFilter.grayscale => 'Gri tonlama',
    ScanFilter.blackWhite => 'Siyah-beyaz',
    ScanFilter.contrast => 'Kontrast',
  };
}

/// Perspektifi düzeltilmiş PNG'ye OpenCV filtreleri uygular.
/// İşlem cihazda gerçekleşir; kaynak dosya değiştirilmez.
class DocumentFilters {
  DocumentFilters._();

  static Future<Uint8List> processFile(
    String imagePath, {
    ScanFilter filter = ScanFilter.original,
    bool reduceShadows = false,
  }) async {
    final bytes = await File(imagePath).readAsBytes();
    return processBytes(bytes, filter: filter, reduceShadows: reduceShadows);
  }

  static Uint8List processBytes(
    Uint8List bytes, {
    ScanFilter filter = ScanFilter.original,
    bool reduceShadows = false,
  }) {
    if (bytes.isEmpty) throw const FormatException('Görüntü verisi boş.');
    final allocated = <cv.Mat>[];
    cv.Mat remember(cv.Mat mat) {
      allocated.add(mat);
      return mat;
    }

    try {
      final source = remember(cv.imdecode(bytes, cv.IMREAD_COLOR));
      if (source.isEmpty || source.cols < 5 || source.rows < 5) {
        throw const FormatException('Geçerli bir belge görüntüsü okunamadı.');
      }

      cv.Mat current = source;
      var isGray = false;

      if (reduceShadows) {
        // Kâğıt üzerindeki yavaş değişen aydınlatmayı geniş Gaussian
        // bulanıklaştırmayla tahmin edip piksel değerlerini normalize eder.
        // Bu işlem gri çıktı üretir; renk koruyan bir restorasyon değildir.
        final gray = remember(cv.cvtColor(source, cv.COLOR_BGR2GRAY));
        final shortEdge = math.min(source.cols, source.rows);
        var kernel = math.min(121, (shortEdge * 0.30).round());
        if (kernel.isEven) kernel++;
        kernel = math.max(5, kernel);
        final background = remember(cv.gaussianBlur(gray, (kernel, kernel), 0));
        current = remember(cv.divide(gray, background, scale: 235));
        isGray = true;
      }

      switch (filter) {
        case ScanFilter.original:
          break;
        case ScanFilter.grayscale:
          if (!isGray) {
            current = remember(cv.cvtColor(current, cv.COLOR_BGR2GRAY));
            isGray = true;
          }
        case ScanFilter.blackWhite:
          final gray = isGray
              ? current
              : remember(cv.cvtColor(current, cv.COLOR_BGR2GRAY));
          final minEdge = math.min(source.cols, source.rows);
          var blockSize = math.min(31, minEdge);
          if (blockSize.isEven) blockSize--;
          blockSize = math.max(3, blockSize);
          current = remember(cv.adaptiveThreshold(
            gray, 255, cv.ADAPTIVE_THRESH_GAUSSIAN_C,
            cv.THRESH_BINARY, blockSize, 10,
          ));
        case ScanFilter.contrast:
          current = remember(cv.convertScaleAbs(current, alpha: 1.32, beta: -22));
      }

      final (ok, png) = cv.imencode('.png', current);
      if (!ok || png.isEmpty) throw StateError('Filtre çıktısı kaydedilemedi.');
      return png;
    } finally {
      for (final mat in allocated.reversed) {
        mat.dispose();
      }
    }
  }
}
