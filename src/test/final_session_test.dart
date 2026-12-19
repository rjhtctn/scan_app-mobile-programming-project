import 'package:flutter_test/flutter_test.dart';
import 'package:paperless/data/models.dart';
import 'package:paperless/scan/session.dart';

void main() {
  test('each page keeps its own edit state when reordered or removed', () {
    final session = ScanSession.instance;
    session.pages.clear();
    addTearDown(session.pages.clear);
    session.addPage('one.jpg');
    session.addPage('two.jpg');
    session.addPage('three.jpg');
    final first = session.pages.first;
    first.edit.filter = EditFilter.gray;
    first.edit.watermark = 'TEST';
    first.editedPath = 'one-edited.jpg';
    session.move(0, 2);
    expect(session.pages.map((p) => p.rawPath), ['two.jpg', 'three.jpg', 'one.jpg']);
    expect(session.pages.last.finalPath, 'one-edited.jpg');
    expect(session.pages.last.edit.watermark, 'TEST');
    expect(session.pages.first.edit.filter, EditFilter.original);
    session.removeAt(1);
    expect(session.pages.length, 2);
    expect(session.pages.last.id, first.id);
  });

  test('SQLite scan row round-trips mode, count and generation PDF path', () {
    const record = ScanRec(id: 'a', title: 'Ders notu', format: 'PDF',
        mode: ScanMode.receipt, folderId: 'f', pageCount: 2,
        coverPath: '/local/1.jpg', exportPath: '/local/document.pdf',
        createdAt: 100, updatedAt: 101);
    final restored = ScanRec.fromMap(record.toMap());
    expect(restored.id, record.id);
    expect(restored.mode, ScanMode.receipt);
    expect(restored.pageCount, 2);
    expect(restored.exportPath, record.exportPath);
    final oldMap = record.toMap()..remove('exportPath');
    expect(ScanRec.fromMap(oldMap).exportPath, isNull);
  });
}
