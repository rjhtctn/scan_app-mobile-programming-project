# Paperless — Flutter uygulaması

Final kaynak sürümü, ekip tarafından sağlanan Paperless v1.1.2 tasarımı ve mevcut Scan App kaynakları üzerine kuruludur. Android uygulama kimliği `com.paperless.paperless` korunmuştur. Uygulama sürümü 1.1.2+12.

## Kurulum

Flutter 3.50 (Dart 3.14), Android SDK/JDK 17 ve Android 7.0+ cihaz gerekli. İlk çözümleme ve OpenCV derlemesi internet bağlantısı gerektirir.

```powershell
cd src
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

APK (arm64 cihazlar):

```powershell
flutter build apk --release --target-platform android-arm64
```

APK yolu: `build/app/outputs/flutter-apk/app-release.apk`. Release imzası için yerel `android/key.properties` kullanılabilir; aksi halde derleme debug anahtarına döner. Özel anahtar veya parola depoya eklenmemelidir. Paketin sürüm ve bağımlılıkları yerel çözümleme ile doğrulanmalıdır.

## Mimari

- `lib/ui/`: Paperless arayüzü, kamera, kırpma, önizleme, sayfa yönetimi, arşiv, ayarlar.
- `lib/scan/`: canlı algılama, çekim sonrası belge algılama, perspektif, filtreler, çizim ve imza, oturum.
- `lib/data/`: SQLite, modeller, dosya nesilleri, PDF üretimi ve kayıt tutarlılığı.
- `lib/ocr/`: Latin yazı tanıma ve metin blokları.
- Önceki görüntü işleme modülleri ve regresyon testleri korunmuştur.

Önceki sürümde kaydedilen PNG/PDF dosyaları yeni SQLite arşivine otomatik yazılmaz. Aynı uygulama kurulumunda **Ayarlar → Eski kayıtları aktar** ile yerel dosyalar kopyalanabilir; kaynaklar silinmez. İmza anahtarı farklıysa Android güncellemeye izin vermeyebilir: mevcut kayıtları korumak için uygulamayı kaldırmadan önce dosyaların yedeklenmesi gerekir.

Uçak modu, kamera, OCR ve PDF için [final kontrol listesi](../docs/test-senaryolari/Hafta_12.md) izlenmelidir. Flutter SDK bu kaynak paketinin hazırlandığı ortamda bulunmadığından analiz, Dart testleri ve APK derlemesi henüz doğrulanmamıştır.
