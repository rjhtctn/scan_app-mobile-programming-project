# Scan App — Flutter mobil uygulaması

Akıllı Belge Tarayıcı'nın 9. hafta sürümü. Kamera ve perspektif düzeltme akışına görüntü filtreleri, gölge azaltma, tek sayfalı PDF oluşturma ve cihazdaki PDF belgelerini listeleme adımları eklendi.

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
7. Sonuç ekranında **Filtrele ve PDF oluştur** seçilir.
8. Filtre ve isteğe bağlı **Gölge azaltma** seçilir; önizleme güncellenir.
9. Filigran seçeneği etkinleştirilip **PDF oluştur ve görüntüle** ile tek sayfalı PDF kaydedilir.
10. Ana ekrandaki taslak ve PDF listeleri yeni belgeleri gösterir.

## Kaynak kod haritası

- `lib/scan/document_detector.dart`: gri tonlama, Gaussian blur, Canny, kontur analizi ve dörtgen seçimi.
- `lib/scan/document_geometry.dart`: köşe sıralama, dörtgen doğrulama ve çıktı boyutları.
- `lib/scan/perspective_rectifier.dart`: perspektif dönüşümü ve PNG çıktı.
- `lib/scan/manual_crop.dart`: önceki sürümün dörtgen maskesi ve geometri kontrolü.
- `lib/ui/crop_screen.dart`: otomatik/manüel mod, köşe tutamaçları ve işlem eylemleri.
- `lib/data/draft_store.dart`: PNG taslakları; eski `crop_` kayıtlarıyla uyumluluk.
- `lib/scan/document_filters.dart`: gri tonlama, adaptif eşikleme, kontrast ve gölge azaltma.
- `lib/pdf/pdf_builder.dart`: tek sayfalı A4 PDF ve isteğe bağlı filigran.
- `lib/data/pdf_store.dart`: PDF kaydetme ve yerel PDF listesi.
- `lib/ui/filter_editor_screen.dart`: filtre seçimi, gölge azaltma ve PDF oluşturma.
- `lib/ui/pdf_preview_screen.dart`: kayıtlı PDF önizleme / paylaşım / yazdırma.
- `test/`: geometri, görüntü işleme ve depolama doğrulama senaryoları.

## Geliştirme sırası

9. hafta görüntü filtreleri, aydınlatma normalizasyonu ve tek sayfalı PDF oluşturma akışına odaklanır. Çok sayfalı PDF ve SQLite sonraki haftaların kapsamındadır.
