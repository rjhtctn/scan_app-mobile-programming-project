# Akıllı Belge Tarayıcı
## 8. Hafta — 23–29 Kasım 2026
### Otomatik Belge Algılama ve Perspektif Düzeltme

- **Rapor dönemi sonu:** 29 Kasım 2026
- **Rapor sorumlusu:** Yusuf Emre Gözcü — Kamera ve görüntü işleme
- **Haftalık kapsam:** Otomatik belge köşesi arama, manuel düzeltme, perspektif dönüşümü, yerel PNG taslağı

[← 7. Hafta Raporu](Hafta_07.md) | [Ana İş Planı](../Proje_Kapsami_ve_Is_Plani.md) | [8. Hafta İş Planı](../is-planlari/Hafta_08.md) | [9. Hafta İş Planı](../is-planlari/Hafta_09.md)

---

#### 8.1. Haftanın amacı

Yedinci haftadaki elle dörtgen maskeleme işlemini geliştirerek belge fotoğrafında mümkün olduğunca otomatik biçimde dört sınır noktası belirlemek, kullanıcıya bu köşeleri elle değiştirme seçeneği sunmak ve seçilen alanı perspektif dönüşümüyle dikdörtgen bir PNG'ye çevirmek.

#### 8.2. Yapılan geliştirmeler

**Yusuf Emre Gözcü — Görüntü işleme**

- OpenCV'nin Dart/Flutter bağlayıcısı `opencv_dart` projeye bağımlılık olarak eklendi.
- `scan/document_detector.dart` içinde yüksek çözünürlüklü görüntülerin en fazla 960 piksel kenara küçültülerek taranması düzenlendi.
- Gri tonlama (`cvtColor`), Gaussian bulanıklaştırma, Canny kenar tespiti ve morfolojik genişletme işleme zinciri oluşturuldu.
- Bulunan konturların alanı ve çevresi kontrol edildi; dört köşeli dışbükey konturlar arasından uygun belge adayı seçildi.
- Köşeler normalize edilip sol üst, sağ üst, sağ alt, sol alt sırasına getirildi. Geçersiz dörtgenler elendi.
- `scan/perspective_rectifier.dart` modülünde dört nokta üzerinden perspektif dönüşümü (`getPerspectiveTransform`, `warpPerspective`) ve PNG kodlaması eklendi.
- Çıktı en uzun kenarda 3200 piksel ile sınırlandırılarak aşırı bellek tüketimi azaltıldı.
- Belge tespiti, köşe sıralama, çıktı boyutu ve perspektif dönüşümü için `test/` senaryoları eklendi.

**Rojhat Çetin — Arayüz ve entegrasyon**

- Belge düzenleme ekranına otomatik ve manuel seçim seçenekleri eklendi.
- Algılanan köşeler aynı dört tutamaçlı çizim alanında gösteriliyor; köşe sürüklendiğinde elle düzenleme moduna geçiliyor.
- Otomatik algılama başarısız olduğunda manuel köşe seçimi korunuyor.
- Seçilen dörtgen perspektif dönüşümüne aktarılıyor; sonuç ekranında işlem türüne uygun bilgi veriliyor.
- Ana ekran eski PNG taslaklarıyla birlikte otomatik ve manuel düzeltilmiş taslakları da listeliyor.
- `src/README.md` uygulama çalıştırma adımları ve kaynak kod haritasıyla güncellendi.

**Bayram Külter — Yerel kayıt ve proje iletişimi**

- Otomatik ve manuel sonuçların aynı `scan_drafts` belge klasöründe PNG olarak saklanması düzenlendi.
- `scan_auto_*`, `scan_manual_*` ve önceki `crop_*` dosya adlarını tanıyan kayıt/listeleme altyapısı eklendi.
- Dosya yazımı sırasında geçici dosya kullanımı ve PNG imza kontrolü korundu.
- Kayıt türleri için regresyon senaryoları ve iki yapay test görüntüsü eklendi.
- Belge algılama ile perspektif düzeltme yaklaşımını ele alan 8. hafta teknik blog yazısı hazırlandı.

#### 8.3. Uygulama akışı

1. Kullanıcı çektiği fotoğrafı onaylayıp belge düzenleme ekranına ilerler.
2. Uygulama arka planı ve sayfa kenarlarını analiz ederek dörtgen belge sınırını arar.
3. Dörtgen bulunursa seçili köşeler gösterilir; kullanıcı isterse konumlarını değiştirir.
4. Algılama başarısızsa otomatik mod yerine manuel seçimle işlem devam eder.
5. Seçilen dört köşe perspektif dönüşümüyle dikdörtgen görüntüye dönüştürülür.
6. PNG yerel taslak klasörüne kaydedilir; sonuç önizleme ve ana ekranda açılabilir.

#### 8.4. Kontroller ve sınırlar

- Kontur işlemlerinin mantığına karşılık gelen OpenCV zinciri, yapay açılı belge ve boş zemin görselleri üzerinde örnek veriyle ayrıca incelendi.
- Otomatik tespitin bütün fotoğraflarda kesin sonuç vereceği varsayılmıyor; elle düzeltme bu nedenle temel işlev olarak korunuyor.
- Dörtgen geometrisi ve depolama etiketleri için otomatik test kodları projeye eklendi.
- Android cihaz üzerinde `flutter pub get`, `flutter analyze`, `flutter test` ve `flutter run` adımlarıyla gerçek derleme ve kamera sınaması ayrıca gerçekleştirilmelidir.
- Bu haftaki sonuç **PNG taslağıdır**; PDF üretimi, filtreler ve SQLite kayıtları henüz sonraki haftaların kapsamındadır.

#### 8.5. Sonraki hafta — 30 Kasım–6 Aralık 2026

9. haftada orijinal, gri tonlama, siyah-beyaz ve kontrast filtreleri ile tek sayfalı PDF üretimi planlanmaktadır. Düzeltilmiş PNG taslakları PDF üretim akışının girdisi olacaktır.

---

### Proje tanıtımı

- **Tanıtım sorumlusu:** Bayram Külter
- **Teknik blog yazısı:** [Bir fotoğraftaki belgeyi nasıl otomatik buluyoruz?](https://rjhtctn.github.io/scan_app-mobile-programming-project/blog/hafta-08.html)
- **İlgili dönem:** 23–29 Kasım 2026
