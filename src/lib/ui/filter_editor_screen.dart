import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/pdf_store.dart';
import '../scan/document_filters.dart';
import 'pdf_preview_screen.dart';

/// Kırpılmış belge üzerinden görüntü filtresi ve PDF kaydetme akışı.
class FilterEditorScreen extends StatefulWidget {
  const FilterEditorScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  State<FilterEditorScreen> createState() => _FilterEditorScreenState();
}

class _FilterEditorScreenState extends State<FilterEditorScreen> {
  ScanFilter _filter = ScanFilter.original;
  bool _reduceShadows = false;
  bool _watermark = false;
  bool _processing = true;
  bool _saving = false;
  Uint8List? _preview;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _refreshPreview();
  }

  Future<void> _refreshPreview() async {
    final request = ++_request;
    final filter = _filter;
    final shadows = _reduceShadows;
    setState(() { _processing = true; _error = null; });
    try {
      // Fotoğraf dosyası değişmeden kalır; her seçim orijinalden hesaplanır.
      final bytes = await File(widget.imagePath).readAsBytes();
      // Spinner'ın çizilebilmesi için işlem öncesi bir frame bırakılır.
      await Future<void>.delayed(const Duration(milliseconds: 1));
      final result = DocumentFilters.processBytes(
        bytes, filter: filter, reduceShadows: shadows,
      );
      if (!mounted || request != _request) return;
      setState(() { _preview = result; _processing = false; });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = 'Görüntü düzenlenemedi: $error';
        _preview = null;
        _processing = false;
      });
    }
  }

  Future<void> _createPdf() async {
    final preview = _preview;
    if (_processing || _saving || preview == null) return;
    setState(() => _saving = true);
    try {
      final pdfPath = await PdfStore.saveImageAsPdf(
        preview, watermark: _watermark,
      );
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ScanPdfPreviewScreen(pdfPath: pdfPath),
      ));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF oluşturulamadı: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _processing || _saving;
    return Scaffold(
      appBar: AppBar(title: const Text('Belgeyi iyileştir')),
      body: Column(children: [
        Expanded(child: Center(
          child: _processing
              ? const CircularProgressIndicator()
              : _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_error!, textAlign: TextAlign.center),
                    )
                  : _preview == null
                      ? const Text('Önizleme hazırlanamadı.')
                      : Padding(
                          padding: const EdgeInsets.all(12),
                          child: Image.memory(_preview!, fit: BoxFit.contain),
                        ),
        )),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Görüntü filtresi',
                style: Theme.of(context).textTheme.titleMedium),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            for (final filter in ScanFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(filter.title),
                  selected: _filter == filter,
                  onSelected: disabled ? null : (_) {
                    setState(() => _filter = filter);
                    _refreshPreview();
                  },
                ),
              ),
          ]),
        ),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          title: const Text('Gölge azaltma'),
          subtitle: const Text('Aydınlatmayı dengeler; sonuç gri tonlamalıdır.'),
          value: _reduceShadows,
          onChanged: disabled ? null : (value) {
            setState(() => _reduceShadows = value);
            _refreshPreview();
          },
        ),
        CheckboxListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          title: const Text('PDF üzerine Scan App filigranı ekle'),
          value: _watermark,
          onChanged: disabled ? null : (value) {
            setState(() => _watermark = value ?? false);
          },
          controlAffinity: ListTileControlAffinity.leading,
        ),
        SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: disabled || _preview == null ? null : _createPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(_saving ? 'PDF oluşturuluyor...' : 'PDF oluştur ve görüntüle'),
            ),
          ),
        )),
      ]),
    );
  }
}
