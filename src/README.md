# Scan App — Flutter mobil uygulaması

Akıllı Belge Tarayıcı'nın 8. hafta prototipi. Uygulama kamera ile fotoğraf çekme, otomatik belge köşesi algılama, elle köşe düzeltme, perspektif dönüşümü ve cihaz içindeki PNG taslaklarını listeleme adımlarını içerir.

## Kurulum

Flutter SDK'nın Dart 3.14 uyumlu bir sürümü gerekir. OpenCV görüntü işleme modülü `opencv_dart` üzerinden bağlanır ve yerel derleme sırasında Native Assets gerektirir.

```powershell
cd src
flutter pub get
flutter analyze
flutter test
flutter run
```

Android hedefinde minimum SDK düzeyi 24 olarak ayarlanmıştır. OpenCV paketinin ilk native derlemesi diğer Flutter bağımlılıklarından daha uzun sürebilir.

## Fotoğraf düzenleme akışı

1. Ana ekrandaki **Yeni tarama** ile kamera açılır.
2. Fotoğraf çekildikten sonra **Fotoğrafı kullan** seçilir.
3. Açılan düzenleme ekranında OpenCV sınırları otomatik arar.
4. Belge bulunduysa dört köşe gösterilir. Köşeleri sürüklemek manuel düzenleme moduna geçirir.
5. Otomatik algılama başarısızsa manuel dörtgen seçimi kullanılabilir.
6. **Uygula** seçilen dörtgenin perspektifini düzeltir ve PNG çıktısını cihazda saklar.
7. Ana ekrandaki taslaklar otomatik, manuel ve önceki sürüm kayıtlarını beraber gösterir.

## Kaynak kod haritası

- `lib/scan/document_detector.dart`: gri tonlama, Gaussian blur, Canny, kontur analizi ve dörtgen seçimi.
- `lib/scan/document_geometry.dart`: köşe sıralama, dörtgen doğrulama ve çıktı boyutları.
- `lib/scan/perspective_rectifier.dart`: perspektif dönüşümü ve PNG çıktı.
- `lib/scan/manual_crop.dart`: önceki sürümün dörtgen maskesi ve geometri kontrolü.
- `lib/ui/crop_screen.dart`: otomatik/manüel mod, köşe tutamaçları ve işlem eylemleri.
- `lib/data/draft_store.dart`: PNG taslakları; eski `crop_` kayıtlarıyla uyumluluk.
- `test/`: geometri, görüntü işleme ve depolama doğrulama senaryoları.

## Geliştirme sırası

8. hafta belge tespiti ve perspektif düzeltmeye odaklanır. Görüntü filtreleri, PDF çıktısı ve SQLite arşivi sonraki haftaların kapsamındadır.
