# Paperless — Akıllı Belge Tarayıcı

**Ders:** Mobile Programming (2026–2027 Güz)  
**Ekip:** 3 Kişi  
**Proje Başlangıcı:** 5 Ekim 2026  
**Vize Prototipi:** 2 Kasım 2026 öncesi  
**Final Teslimi:** 21 Aralık 2026  

---

## Proje Hakkında

**Akıllı Belge Tarayıcı**, telefon kamerasıyla belge tarayabilen, çekilen görüntüleri kırpıp perspektifini düzeltebilen, okunabilirliği artırmak için görüntü filtreleri uygulayabilen ve tek veya çok sayfalı PDF dosyaları oluşturup cihaz üzerinde (SQLite ve yerel depolama ile) saklayabilen **Flutter** tabanlı bir mobil uygulamadır.

Uygulama, **veri mahremiyeti (privacy-first)** odaklı tasarlanmıştır; belge tarama, görüntü işleme (OpenCV), PDF oluşturma ve saklama işlemlerinin tamamı internet bağlantısına veya uzak sunucuya ihtiyaç duymadan doğrudan cihaz üzerinde gerçekleştirilir.

---

## Proje Ekibi ve Organizasyon

| Ad Soyad | Görev / Rol | GitHub |
| :--- | :--- | :--- |
| **Rojhat Çetin** | Proje Yöneticisi (Yürütücü) ve Arayüz Geliştirme | [github.com/rjhtctn](https://github.com/rjhtctn) |
| **Yusuf Emre Gözcü** | Kamera ve Görüntü İşleme | [github.com/Parzival51](https://github.com/Parzival51) |
| **Bayram Külter** | Veri Yönetimi, PDF ve Halkla İlişkiler (Tanıtım) | [github.com/Bayraminadresi](https://github.com/Bayraminadresi) |

---

## Proje Klasör Yapısı

```text
Akilli-Belge-Tarayici/
├── .git/
├── .gitignore
├── README.md
├── docs/
│   ├── Proje_Kapsami_ve_Is_Plani.md
│   ├── is-planlari/
│   │   └── Hafta_01.md ... Hafta_12.md
│   └── ilerleme-raporlari/
│       └── Hafta_01.md ... Hafta_12.md
├── tasarimlar/
└── src/
    ├── pubspec.yaml
    ├── lib/
    ├── android/
    └── test/
```

---

## Dokümantasyon Bağlantıları

### Ana Proje Dokümanı
- [**Proje Başlığı, Kapsam ve İş Planı Dokümanı**](docs/Proje_Kapsami_ve_Is_Plani.md)

### Haftalık İş Planları
| Hafta | Tarih Aralığı | Konu Başlığı | İş Planı |
| :---: | :--- | :--- | :--- |
| **1. Hafta** | 5–11 Ekim 2026 | Proje Fikrinin ve Kapsamın Belirlenmesi | [Hafta_01.md](docs/is-planlari/Hafta_01.md) |
| **2. Hafta** | 12–18 Ekim 2026 | Teknoloji Seçimi ve Ekip Organizasyonu | [Hafta_02.md](docs/is-planlari/Hafta_02.md) |
| **3. Hafta** | 19–25 Ekim 2026 | Taslak Arayüz Tasarımı ve Prototip Hazırlıkları | [Hafta_03.md](docs/is-planlari/Hafta_03.md) |
| **4. Hafta** | 26 Ekim–1 Kasım 2026 | İlk Flutter Prototipinin Oluşturulması | [Hafta_04.md](docs/is-planlari/Hafta_04.md) |
| **5. Hafta** | 2–8 Kasım 2026 | Vize Prototipi ve Değerlendirme | [Hafta_05.md](docs/is-planlari/Hafta_05.md) |
| **6. Hafta** | 9–15 Kasım 2026 | Kamera Modülünün Geliştirilmesi | [Hafta_06.md](docs/is-planlari/Hafta_06.md) |
| **7. Hafta** | 16–22 Kasım 2026 | Manuel Belge Kırpma | [Hafta_07.md](docs/is-planlari/Hafta_07.md) |
| **8. Hafta** | 23–29 Kasım 2026 | Otomatik Belge Algılama ve Perspektif Düzeltme | [Hafta_08.md](docs/is-planlari/Hafta_08.md) |
| **9. Hafta** | 30 Kasım–6 Aralık 2026 | Görüntü Filtreleri, Gölge Azaltma ve Tek Sayfalı PDF | [Hafta_09.md](docs/is-planlari/Hafta_09.md) |
| **10. Hafta** | 7–13 Aralık 2026 | Çok Sayfalı PDF ve SQLite | [Hafta_10.md](docs/is-planlari/Hafta_10.md) |
| **11. Hafta** | 14–20 Aralık 2026 | Belge Yönetimi, Entegrasyon ve Test | [Hafta_11.md](docs/is-planlari/Hafta_11.md) |
| **12. Hafta** | 21 Aralık 2026 | Final Kontrolü, Sunum ve Teslim | [Hafta_12.md](docs/is-planlari/Hafta_12.md) |

### Haftalık İlerleme Raporları
| Hafta | Tarih Aralığı | Konu Başlığı | İlerleme Raporu |
| :---: | :--- | :--- | :--- |
| **1. Hafta** | 5–11 Ekim 2026 | Proje Fikrinin Belirlenmesi | [Hafta_01.md](docs/ilerleme-raporlari/Hafta_01.md) |
| **2. Hafta** | 12–18 Ekim 2026 | Teknoloji Seçimi ve Ekip Organizasyonu | [Hafta_02.md](docs/ilerleme-raporlari/Hafta_02.md) |
| **3. Hafta** | 19–25 Ekim 2026 | Taslak Arayüz Tasarımı ve Prototip Hazırlıkları | [Hafta_03.md](docs/ilerleme-raporlari/Hafta_03.md) |
| **4. Hafta** | 26 Ekim–1 Kasım 2026 | İlk Flutter Prototipi | [Hafta_04.md](docs/ilerleme-raporlari/Hafta_04.md) |
| **5. Hafta** | 2–8 Kasım 2026 | Vize Prototipi | [Hafta_05.md](docs/ilerleme-raporlari/Hafta_05.md) |
| **6. Hafta** | 9–15 Kasım 2026 | Kamera Modülü | [Hafta_06.md](docs/ilerleme-raporlari/Hafta_06.md) |
| **7. Hafta** | 16–22 Kasım 2026 | Manuel Kırpma — Tamamlanma Raporu | [Hafta_07.md](docs/ilerleme-raporlari/Hafta_07.md) |
| **8. Hafta** | 23–29 Kasım 2026 | Otomatik Belge Algılama ve Perspektif Düzeltme | [Hafta_08.md](docs/ilerleme-raporlari/Hafta_08.md) |
| **9. Hafta** | 30 Kasım–6 Aralık 2026 | Görüntü filtreleri, gölge azaltma ve PDF | [Hafta_09.md](docs/ilerleme-raporlari/Hafta_09.md) |
| **10. Hafta** | 7–13 Aralık 2026 | Çok sayfalı PDF ve SQLite | [Hafta_10.md](docs/ilerleme-raporlari/Hafta_10.md) |
| **11. Hafta** | 14–20 Aralık 2026 | Belge yönetimi, entegrasyon ve test | [Hafta_11.md](docs/ilerleme-raporlari/Hafta_11.md) |
| **12. Hafta** | 21 Aralık 2026 (teslim hedefi) | Final kontrolü ve teslim hazırlığı | [Hafta_12.md](docs/ilerleme-raporlari/Hafta_12.md) |

---

## Kullanılan Teknolojiler

- **Geliştirme Çatısı & Dil:** Flutter & Dart
- **Kamera:** `camera` paketi
- **Görüntü İşleme:** OpenCV entegrasyonu (Belge kenarı algılama, Canny, perspektif düzeltme, filtreler)
- **Yerel Veritabanı:** SQLite (`sqflite`)
- **Belge Üretimi:** PDF oluşturma kütüphanesi (`pdf` / `printing`)
- **Sürüm Kontrolü:** Git & GitHub

## Proje blogu

[Scan App — Geliştirme günlüğü](https://rjhtctn.github.io/scan_app-mobile-programming-project/) sayfasında ürün tasarımı, kamera, Flutter arayüzü ve görüntü işleme çalışmaları hakkında proje tanıtımı kapsamında yayımlanan teknik yazılar bulunmaktadır.

## 9. hafta geliştirme kapsamı (6 Aralık 2026)

Kamera ve fotoğraf önizleme, otomatik belge köşesi arama, elle köşe düzeltme,
perspektif dönüşümü ve PNG taslak saklama işlemlerine **orijinal / gri tonlama /
siyah-beyaz / kontrast filtreleri**, **gölge azaltma**, **tek sayfalı PDF üretimi**
ve yerel PDF listesi eklendi. Kaynak PNG taslaklar korunuyor.

PDF için isteğe bağlı filigran ve `printing` üzerinden önizleme/paylaşım akışı
kaynak kodda bulunuyor. SQLite ve çok sayfalı PDF sonraki haftaların işidir.
Flutter derleme ve Android cihaz üzerinde uçtan uca test ayrıca yapılmalıdır.

- [9. hafta tamamlanma raporu](docs/ilerleme-raporlari/Hafta_09.md)
- [9. hafta teknik blog yazısı](https://rjhtctn.github.io/scan_app-mobile-programming-project/blog/hafta-09.html)
- [Tek sayfalı PDF kullanımı](docs/pdf_kullanimi.md)
- [Flutter uygulaması çalıştırma notları](src/README.md)


## Final kaynak sürümü (19 Aralık 2026)

Ekip tarafından sağlanan Paperless v1.1.2 kaynak tasarımı ile Scan App'in önceki belge algılama çalışması birleştirildi. Mevcut Android uygulama kimliği `com.paperless.paperless` korunmuştur.

- Kamera / galeri, otomatik ve manuel çekim, flaş, köşe seçimi ve perspektif düzeltme.
- Filtreler, kontrast, gölge azaltma, çizim, filigran, OCR ve imza.
- Çoklu sayfa, PDF/JPG, SQLite tabanlı arşiv, klasör, arama, paylaşım, yeniden adlandırma, silme.
- Kimlik kartı modu, tanıtım ve ayarlar.

Kurulum ve derleme: [src/README.md](src/README.md).
Final raporu: [Final_Proje_Raporu.md](docs/Final_Proje_Raporu.md).
Kabul kontrolleri: [Hafta_12.md](docs/test-senaryolari/Hafta_12.md).
Tanıtım senaryosu: [Final_Demo_Akisi.md](docs/Final_Demo_Akisi.md).

Kaynak entegrasyonu hazırdır. Android cihaz testleri ve APK derlemesi kabul listesiyle doğrulanmalıdır.

## Final güncellemesi — Paperless 1.4.14 (20 Aralık 2026)

- Bayram: sürekli kitap tarama, iki sayfayı ayırma, tekrarlı ve bulanık çekimleri önleme, toplu galeri aktarımı ve kamera kontrolleri.
- Yusuf: sayfa bazlı OCR önbelleği, aranabilir PDF, içerik arama ve eşleşme vurgusu, klasör yönetimi, silmeyi geri alma.
- Rojhat: uygulama entegrasyonu, sürüm yapılandırması ve önceki arşivle uyumluluk.

[Güncelleme ve kurulum notları](src/README.md). Önceki haftaların raporları ve planları kendi dönemlerindeki kapsamı belgelemek üzere korunmuştur.
