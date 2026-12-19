# Final kabul listesi

**Durum:** 19 Aralık 2026 — kaynak teslimi hazırlanmıştır; fiziksel cihaz ve Flutter çalıştırma sonuçları henüz doğrulanmamıştır.

## Derleme
- [ ] `flutter pub get`
- [ ] `flutter analyze`
- [ ] `flutter test`
- [ ] `flutter build apk --release --target-platform android-arm64`
- [ ] APK kurulumu ve sürüm doğrulaması
- [ ] Birleştirilmiş release manifestinde INTERNET/ACCESS_NETWORK_STATE izni bulunmadığını kontrol et

## Uçtan uca
- [ ] Kamera izni reddi ve verilişi; galeri; manuel/otomatik çekim; flaş
- [ ] Düşük kontrastlı fiş, eğik belge; otomatik algılama, manuel yedek
- [ ] Filtreler, kontrast ve gölge azaltma; sıfırlama
- [ ] Filigran, çizim, imza ekleme ve konumlandırma
- [ ] Kimlik kartı ön/arka yüz
- [ ] En az üç sayfa ekleme, silme, sıralama ve PDF sayfa sayısı
- [ ] JPG/PDF kaydı, kapat/aç, arşiv, önizleme
- [ ] Klasör/arama, OCR metin seçme, kopyalama
- [ ] Yeniden adlandırma, paylaşım; belge silme
- [ ] Uçak modunda kamera, OCR, PDF, kayıt ve tekrar açma
- [ ] Önceki sürümün PNG/PDF aktarımı
- [ ] Hata durumunda eski belge dosyalarının korunması

## Teslim
- [ ] GitHub'da final kaynak kod ve GitHub Pages yazıları
- [ ] Gerçek katkı ve görev değerlendirmesi
- [ ] Cihaz ekran görüntüleriyle final sunumu
- [ ] Gerçek tanıtım videosu ve bağlantısı
- [ ] APK, rapor ve GitHub bağlantılarının son kontrolü

Sonuçları cihaz modeli, Android sürümü ve test tarihiyle kaydedin; çalıştırılmamış adımları geçti olarak işaretlemeyin.

## Hazırlık ortamında yapılan kontroller

- Yeni blog sayfaları ve ana sayfanın yerel bağlantıları: geçti (statik).
- Android kaynak XML dosyalarının sözdizimi: geçti.
- Dart proje içi import yolları: geçti (statik).
- SQLite beş tablo şeması, sayfa sırası, işlem geri alma ve v2→v3 PDF sütun geçişi: geçti (Python SQLite üzerinde; Android eklentisi testi değildir).
- Flutter paket çözümleme, analiz ve test: komutlar denendi ancak Flutter SDK mevcut değil; çalıştırılamadı.
