import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperless/data/pdf_exporter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('multi-page PDF has one page per input and rejects empty lists', () async {
    final temp = await Directory.systemTemp.createTemp('paperless_pdf_');
    addTearDown(() => temp.delete(recursive: true));
    final out = File('${temp.path}/document.pdf');
    await PdfExporter.create([
      'test/fixtures/perspective_page.png',
      'test/fixtures/uneven_lighting_receipt.png',
    ], out);
    final bytes = await out.readAsBytes();
    expect(latin1.decode(bytes.take(5).toList()), '%PDF-');
    final contents = latin1.decode(bytes);
    expect(RegExp(r'/Type\s*/Page\b').allMatches(contents).length, 2);
    expect(await File('${out.path}.writing').exists(), isFalse);
    await expectLater(PdfExporter.create([], out), throwsArgumentError);
    expect(await out.exists(), isTrue);
  });
}
