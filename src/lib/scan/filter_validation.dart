import 'dart:typed_data';

/// Görüntü işlemeden önce hafif biçim doğrulaması yapılmasını sağlar.
class ScanImageValidation {
  ScanImageValidation._();

  static const pngSignature = <int>[137, 80, 78, 71, 13, 10, 26, 10];

  static bool isPng(Uint8List data) {
    if (data.length < pngSignature.length) return false;
    for (var i = 0; i < pngSignature.length; i++) {
      if (data[i] != pngSignature[i]) return false;
    }
    return true;
  }
}
