import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperless/data/draft_store.dart';

void main() {
  test('PNG imzası doğru olan içerik tanınır', () {
    final bytes = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 0]);
    expect(DraftStore.hasPngSignature(bytes), isTrue);
  });

  test('Boş ve geçersiz görüntü içerikleri reddedilir', () {
    expect(DraftStore.hasPngSignature(Uint8List(0)), isFalse);
    expect(DraftStore.hasPngSignature(Uint8List.fromList([1, 2, 3])), isFalse);
  });

  test('Otomatik ve manuel tarama dosya isimleri ayrılır', () {
    expect(DraftStore.filePrefix(ScanMethod.automatic), 'scan_auto_');
    expect(DraftStore.filePrefix(ScanMethod.manual), 'scan_manual_');
    expect(DraftStore.filePrefix(ScanMethod.legacy), 'crop_');
    expect(DraftStore.methodForPath('/x/scan_auto_123.png'), ScanMethod.automatic);
    expect(DraftStore.methodForPath('/x/scan_manual_123.png'), ScanMethod.manual);
    expect(DraftStore.methodForPath('/x/crop_123.png'), ScanMethod.legacy);
  });
}
