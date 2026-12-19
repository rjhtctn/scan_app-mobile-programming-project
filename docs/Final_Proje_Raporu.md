# Paperless — Akıllı Belge Tarayıcı
## Final proje raporu | Mobile Programming | 2026–2027 Güz

**Ekip:** Rojhat Çetin, Yusuf Emre Gözcü, Bayram Külter
**Teslim hedefi:** 21 Aralık 2026
**Kaynak hazırlık durumu:** 19 Aralık 2026

### 1. Amaç

Telefon kamerasıyla belge tarama, görüntü düzenleme, PDF/JPG üretme ve belgeleri çevrimdışı yönetme. Esas amaç belge verisinin cihaz üzerinde işlenmesidir. Son ürünün adı Paperless'tır.

### 2. Mimari ve veri akışı

Kamera/galeri → OpenCV köşe algılama → dörtgen doğrulaması → perspektif dönüşümü → filtre/kontrast/gölge azaltma → çizim/filigran/imza → sayfa oturumu → PDF/JPG → SQLite belge kaydı → arşiv ve paylaşma.

Görüntü işleme aşamaları özgün görüntüden çalışır. OCR, isteğe bağlı olarak metni çıkarır; belge PDF'si görüntü sayfalarından oluşur ve OCR metni SQLite arama kaydına eklenir. OCR işleminin kendisi aranabilir PDF metin katmanı oluşturmaz.

### 3. Yerel veri tasarımı

| Tablo | İşlev |
|---|---|
| scans | Belge kimliği, başlık, biçim, mod, kapak, klasör, OCR, tarihler, PDF yolu |
| pages | Belge kimliği, sayfa sırası, görüntü yolu |
| folders | Arşiv klasörleri |
| settings | Varsayılan biçim, otomatik algılama, ilk açılış |
| signatures | İmza görselleri |

Her belge uygulama özel alanında bir kimlikle saklanır. Kayıt değişince yeni sayfa/PDF dosyaları hazırlanır ve SQLite işlemi tamamlandıktan sonra eski dosyalar kaldırılır. Bu yaklaşım dosya üretim hatalarında önceki kaydı korur; işlem sırasında güç kaybında artık dosyalar kalabilir.

### 4. Kullanıcı deneyimi ve kapsam

- Material 3 Türkçe arayüz, ilk kullanım tanıtımı ve ayarlar.
- Kamera, galeri, otomatik/manüel çekim, flaş ve belge modları.
- Otomatik algılama, el ile dört köşe düzeltme, perspektif, filtreler, gölge azaltma.
- Çizim, filigran ve görsel imza. İmza, elektronik imza sertifikası değildir.
- OCR, metin seçme ve kopyalama; klasör/başlık/metin araması.
- Tek/çok sayfalı PDF ve JPG, ekleme/çıkarma/sıralama, yerel kayıt ve paylaşım.
- Kimlik kartı ön/arka yüzünü A4 uyumlu sayfada birleştirme.

Final entegrasyonuna kaynak teşkil eden ekip arşivi: Paperless v1.1.2. Önceki Scan App'in 8 Aralık belge algılama iyileştirmesi korunmuştur. Önceki PNG/PDF dosyaları için Ayarlar'da içe aktarma yolu eklenmiştir.

### 5. Ekip görevleri (iş planı)

| Üye | Sorumluluk |
|---|---|
| Rojhat Çetin | Proje yönetimi, arayüz ve entegrasyon |
| Yusuf Emre Gözcü | Görüntü işleme, kamera ve ilgili testler |
| Bayram Külter | PDF, SQLite, arşiv ve proje tanıtımı |

Görev dağılımı, gerçek katkının ölçümüyle aynı değildir. GitHub katkı görünümü ve ekip üyelerinin gerçekleştirdiği çalışmalar teslimden önce ayrıca kontrol edilir.

### 6. Gizlilik ve sınırlamalar

Ana Android manifestinde internet ve ağ durumu izinleri kaldırılır; uygulama yedeklemesi devre dışı bırakılır. Debug/profile derlemelerinin Flutter geliştirme izinleri farklı olabilir. Cihaz testinde release paketinin birleştirilmiş manifesti ve uçak modu doğrulanmalıdır. Kullanıcı paylaşmayı seçerse dış uygulama dosyaya erişebilir.

Otomatik belge algılama her açı ve ışık koşulunda başarılı olmayabilir; manuel seçim yedek akıştır. Gölge azaltma, kaydedilmemiş görüntü bilgisini geri getiremez.

### 7. Kabul durumu

Kaynak ve doküman entegrasyonu hazır. Flutter SDK/Android cihaz erişimi bulunmadığından yeni sürümün analiz/test/derleme sonuçları ve gerçek cihaz kabulü beklemektedir. [Final kabul listesi](test-senaryolari/Hafta_12.md), [demo senaryosu](Final_Demo_Akisi.md) ve [geliştirme günlüğü](index.html) kullanılmalıdır. Video, APK, final cihaz ekran görüntüleri ve sunum teslimi ayrı olarak tamamlanacaktır.
