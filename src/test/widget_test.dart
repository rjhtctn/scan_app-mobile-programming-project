import 'package:flutter_test/flutter_test.dart';
import 'package:paperless/app.dart';
import 'package:paperless/data/settings_repo.dart';
import 'package:paperless/services.dart';

class _MemorySettings extends SettingsRepo {
  @override
  Future<String> get(String key, String def) async => def;
}

void main() {
  testWidgets('Paperless açılır ve ilk kullanım turunu gösterir', (tester) async {
    Services.settings = _MemorySettings();
    await tester.pumpWidget(const PaperlessApp());
    await tester.pumpAndSettle();
    expect(find.text('Belgeni tara'), findsOneWidget);
  });
}
