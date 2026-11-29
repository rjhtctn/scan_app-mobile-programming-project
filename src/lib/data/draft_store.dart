import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Taslakların dosya adında tutulan işlem türü.
enum ScanMethod { automatic, manual, legacy }

class DraftStore {
  DraftStore._();

  static const _pngSignature = [137, 80, 78, 71, 13, 10, 26, 10];

  static Future<Directory> _folder() async {
    final root = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(root.path, 'scan_drafts'));
    await folder.create(recursive: true);
    return folder;
  }

  static bool hasPngSignature(Uint8List bytes) {
    if (bytes.length < _pngSignature.length) return false;
    for (var i = 0; i < _pngSignature.length; i++) {
      if (bytes[i] != _pngSignature[i]) return false;
    }
    return true;
  }

  static String filePrefix(ScanMethod method) => switch (method) {
    ScanMethod.automatic => 'scan_auto_',
    ScanMethod.manual => 'scan_manual_',
    ScanMethod.legacy => 'crop_',
  };

  static ScanMethod methodForPath(String path) {
    final basename = p.basename(path).toLowerCase();
    if (basename.startsWith('scan_auto_')) return ScanMethod.automatic;
    if (basename.startsWith('scan_manual_')) return ScanMethod.manual;
    return ScanMethod.legacy;
  }

  /// Otomatik ve elle düzeltilmiş sonuçlar tek scan_drafts dizininde tutulur.
  /// Eski crop_*.png dosyaları da listelemeye devam eder.
  static Future<String> saveScan(
    Uint8List png, {
    required ScanMethod method,
  }) async {
    if (!hasPngSignature(png)) {
      throw const FormatException('PNG görüntü verisi geçersiz.');
    }
    final folder = await _folder();
    final fileName = '${filePrefix(method)}${DateTime.now().microsecondsSinceEpoch}.png';
    final destination = File(p.join(folder.path, fileName));
    final staging = File('${destination.path}.writing');

    try {
      await staging.writeAsBytes(png, flush: true);
      await staging.rename(destination.path);
      return destination.path;
    } finally {
      if (await staging.exists()) await staging.delete();
    }
  }

  /// Eski çağıranlar için uyumluluk.
  static Future<String> saveCrop(Uint8List png) =>
      saveScan(png, method: ScanMethod.legacy);

  static Future<List<File>> listCrops() async {
    final folder = await _folder();
    final files = <File>[];
    await for (final entry in folder.list()) {
      if (entry is! File) continue;
      final filename = p.basename(entry.path).toLowerCase();
      if (p.extension(filename) != '.png') continue;
      if (!filename.startsWith('crop_') &&
          !filename.startsWith('scan_auto_') &&
          !filename.startsWith('scan_manual_')) {
        continue;
      }
      files.add(entry);
    }
    // Yeni ve eski taslakları dosya zamanına göre sıralar.
    files.sort((a, b) => b.path.compareTo(a.path));
    return files;
  }
}
