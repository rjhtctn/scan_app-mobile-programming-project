import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../scan/cv_service.dart';
import '../scan/session.dart';

class FileStore {
  /// Tarama oturumunun geçici dosyaları (ham/kırpılmış/düzenlenmiş görüntüler).
  Future<Directory> sessionDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'session'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Kayıtlı imzaların PNG klasörü: `signatures`. Oturum klasörü değildir;
  /// açılışta ve "Önbelleği temizle"de silinmez.
  Future<Directory> signaturesDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'signatures'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Kaydedilmiş bir taramanın klasörü: `scans/{scanId}`.
  Future<Directory> scanDir(String scanId) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'scans', scanId));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Her kayıt/düzenleme için benzersiz bir nesil: eski dosyalar yeni
  /// SQLite işlemi başarıyla tamamlanana kadar yerinde kalır.
  Future<Directory> newGeneration(String scanId) async {
    final root = await scanDir(scanId);
    final dir = Directory(p.join(root.path, const Uuid().v4()));
    await dir.create();
    return dir;
  }

  Future<List<String>> copyPages(Directory dir, List<String> sources) async {
    if (sources.isEmpty) throw ArgumentError('Sayfa listesi boş.');
    final result = <String>[];
    for (var i = 0; i < sources.length; i++) {
      final dest = p.join(dir.path, 'page_${i + 1}.jpg');
      final source = File(sources[i]);
      final input = await source.open();
      final header = await input.read(2);
      await input.close();
      if (header.length == 2 && header[0] == 255 && header[1] == 216) {
        await source.copy(dest);
      } else {
        final bytes = await CvService.applyFilter(source.path, EditFilter.original, 1.0);
        await File(dest).writeAsBytes(bytes, flush: true);
      }
      result.add(dest);
    }
    return result;
  }

  Future<void> deleteScanDir(String scanId) async {
    final dir = await scanDir(scanId);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }
}
