import 'dart:io';

import 'package:flutter/material.dart';

import '../data/draft_store.dart';

class CropResultScreen extends StatelessWidget {
  const CropResultScreen({
    super.key,
    required this.imagePath,
    this.method,
  });

  final String imagePath;
  final ScanMethod? method;

  String get _resultLabel {
    final savedMethod = method ?? DraftStore.methodForPath(imagePath);
    return switch (savedMethod) {
      ScanMethod.automatic => 'Belge otomatik bulunup perspektifi düzeltildi.',
      ScanMethod.manual => 'Seçtiğiniz köşelere göre perspektif düzeltildi.',
      ScanMethod.legacy => 'Manuel kırpılmış PNG taslağı.',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Belge sonucu')),
      body: Column(children: [
        Expanded(child: Center(child: Image.file(
          File(imagePath),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Padding(
            padding: EdgeInsets.all(20),
            child: Text('Belge görüntüsü açılamadı.'),
          ),
        ))),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(_resultLabel, textAlign: TextAlign.center),
        ),
        SafeArea(child: Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(width: double.infinity, child: FilledButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('Ana ekrana dön'),
          )),
        )),
      ]),
    );
  }
}
