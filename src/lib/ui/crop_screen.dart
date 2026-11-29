import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/draft_store.dart';
import '../scan/document_detector.dart';
import '../scan/manual_crop.dart';
import '../scan/perspective_rectifier.dart';
import 'crop_result_screen.dart';

class CropScreen extends StatefulWidget {
  const CropScreen({super.key, required this.imagePath});
  final String imagePath;

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  static const _handleSize = 30.0;
  static const _initial = [
    Offset(0.05, 0.05),
    Offset(0.95, 0.05),
    Offset(0.95, 0.95),
    Offset(0.05, 0.95),
  ];

  List<Offset> _corners = List.of(_initial);
  List<Offset>? _detectedCorners;
  Size? _imageSize;
  String? _imageError;
  String? _detectionError;
  bool _detecting = true;
  bool _processing = false;
  bool _editedByUser = false;
  ScanMethod _method = ScanMethod.manual;

  @override
  void initState() {
    super.initState();
    _prepareImage();
  }

  Future<void> _prepareImage() async {
    try {
      final data = await File(widget.imagePath).readAsBytes();
      final codec = await ui.instantiateImageCodec(data);
      late final Size size;
      try {
        final frame = await codec.getNextFrame();
        size = Size(
          frame.image.width.toDouble(),
          frame.image.height.toDouble(),
        );
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
      if (!mounted) return;
      setState(() => _imageSize = size);

      try {
        final detected = DocumentDetector.detectBytes(data);
        if (!mounted) return;
        setState(() {
          _detectedCorners = detected;
          if (detected != null && !_editedByUser) {
            _corners = List.of(detected);
            _method = ScanMethod.automatic;
          }
          _detecting = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _detecting = false;
          _detectionError = 'Otomatik algılama kullanılamıyor; manuel seçim yapabilirsiniz.';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _imageError = 'Fotoğraf açılamadı. Lütfen yeniden çekin.';
        _detecting = false;
      });
    }
  }

  void _chooseMethod(ScanMethod method) {
    if (_processing || _imageSize == null) return;
    if (method == ScanMethod.automatic && _detectedCorners == null) return;
    setState(() {
      _editedByUser = true;
      _method = method;
      _corners = List.of(
        method == ScanMethod.automatic ? _detectedCorners! : _initial,
      );
    });
  }

  void _moveCorner(int index, Offset delta, Rect imageRect) {
    if (_processing || imageRect.width <= 0 || imageRect.height <= 0) return;
    final point = _corners[index];
    final updated = List<Offset>.of(_corners);
    updated[index] = Offset(
      (point.dx + delta.dx / imageRect.width).clamp(0.0, 1.0).toDouble(),
      (point.dy + delta.dy / imageRect.height).clamp(0.0, 1.0).toDouble(),
    );
    if (!CropGeometry.isValidNormalized(updated)) return;
    setState(() {
      _corners = updated;
      _method = ScanMethod.manual;
      _editedByUser = true;
    });
  }

  void _resetCorners() {
    if (_processing) return;
    setState(() => _corners = List.of(
      _method == ScanMethod.automatic && _detectedCorners != null
          ? _detectedCorners!
          : _initial,
    ));
  }

  Future<void> _applyCrop() async {
    if (_processing || _imageSize == null) return;
    setState(() => _processing = true);
    try {
      final processed = await PerspectiveRectifier.rectify(
        widget.imagePath,
        _corners,
      );
      final outputMethod = _method;
      final destination = await DraftStore.saveScan(
        processed,
        method: outputMethod,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CropResultScreen(
            imagePath: destination,
            method: outputMethod,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Belge düzenlenemedi: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasDetection = _detectedCorners != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Belgeyi düzenle')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  children: [
                    ChoiceChip(
                      label: const Text('Otomatik'),
                      selected: _method == ScanMethod.automatic,
                      onSelected: hasDetection && !_processing
                          ? (_) => _chooseMethod(ScanMethod.automatic)
                          : null,
                    ),
                    ChoiceChip(
                      label: const Text('Manuel'),
                      selected: _method == ScanMethod.manual,
                      onSelected: _processing
                          ? null
                          : (_) => _chooseMethod(ScanMethod.manual),
                    ),
                  ],
                ),
                if (_detecting)
                  const Text('Belge sınırları aranıyor...'),
                if (!_detecting && _imageError == null)
                  Text(
                    _detectionError ?? (hasDetection
                        ? 'Köşeler bulundu. İsterseniz köşeleri elle düzenleyin.'
                        : 'Belge otomatik bulunamadı. Köşeleri elle seçin.'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(builder: (context, constraints) {
              final imageSize = _imageSize;
              if (_imageError != null) {
                return Center(child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(_imageError!, textAlign: TextAlign.center),
                ));
              }
              if (imageSize == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final scale = (constraints.maxWidth / imageSize.width) <
                      (constraints.maxHeight / imageSize.height)
                  ? constraints.maxWidth / imageSize.width
                  : constraints.maxHeight / imageSize.height;
              final shown = imageSize * scale;
              final rect = Rect.fromLTWH(
                (constraints.maxWidth - shown.width) / 2,
                (constraints.maxHeight - shown.height) / 2,
                shown.width,
                shown.height,
              );
              return Stack(children: [
                Positioned.fromRect(
                  rect: rect,
                  child: Image.file(
                    File(widget.imagePath),
                    fit: BoxFit.fill,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Text('Görsel gösterilemiyor.'),
                    ),
                  ),
                ),
                Positioned.fill(child: IgnorePointer(child: CustomPaint(
                  painter: CropOverlayPainter(imageRect: rect, corners: _corners),
                ))),
                for (var i = 0; i < _corners.length; i++)
                  Positioned(
                    left: rect.left + _corners[i].dx * rect.width - _handleSize / 2,
                    top: rect.top + _corners[i].dy * rect.height - _handleSize / 2,
                    width: _handleSize,
                    height: _handleSize,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanUpdate: (d) => _moveCorner(i, d.delta, rect),
                      child: DecoratedBox(decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.teal, width: 3),
                      )),
                    ),
                  ),
              ]);
            }),
          ),
          SafeArea(child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: _processing ? null : () => Navigator.pop(context),
                child: const Text('İptal'),
              )),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton(
                onPressed: _processing ? null : _resetCorners,
                child: const Text('Sıfırla'),
              )),
              const SizedBox(width: 8),
              Expanded(child: FilledButton(
                onPressed: _processing || _imageSize == null || _imageError != null
                    ? null
                    : _applyCrop,
                child: Text(_processing ? 'İşleniyor...' : 'Uygula'),
              )),
            ]),
          )),
        ],
      ),
    );
  }
}

class CropOverlayPainter extends CustomPainter {
  const CropOverlayPainter({required this.imageRect, required this.corners});
  final Rect imageRect;
  final List<Offset> corners;

  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      for (final corner in corners)
        Offset(
          imageRect.left + corner.dx * imageRect.width,
          imageRect.top + corner.dy * imageRect.height,
        ),
    ];
    final path = Path()..addPolygon(points, true);
    canvas.drawPath(path, Paint()..color = Colors.teal.withValues(alpha: 0.20));
    canvas.drawPath(path, Paint()
      ..color = Colors.teal
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant CropOverlayPainter oldDelegate) => true;
}
