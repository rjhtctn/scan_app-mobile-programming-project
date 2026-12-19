# 11. Hafta İlerleme Raporu

**Planlanan dönem:** 14–20 Aralık 2026
**Güncelleme:** 19 Aralık 2026
**Konu:** Belge yönetimi, entegrasyon ve test

## Kapsam ve kaynak kod çıktısı

- Material 3 Türkçe ana ekran, tarama, kırpma, araçlar, kayıt ve görüntüleyici: ekip tarafından sağlanan Paperless v1.1.2 kaynak tasarımı temel alındı.
- Kayıtlı belge arama, klasörler, yeniden adlandırma, silme, sayfa ekleme/çıkarma/sıralama ve paylaşım.
- 8 Aralık algılama iyileştirmesi çekim sonrası kırpma akışına bağlandı. Manuel dörtgen doğrulaması ve perspektif dönüşümü korunuyor.
- OCR, metin seçimi/kopyalama, imza, çizim, filigran, filtreler, kontrast, gölge azaltma, kimlik modu.
- Ayarlar üzerinden eski PNG/PDF kayıtlarını yeni arşive kopyalama; kaynak dosyalar korunur.
- Android ana manifestinde ağ izinlerini kaldırma, uygulama yedeğini devre dışı bırakma.

## Görev dağılımı (iş planına göre)

- Rojhat: ekranların bütünleştirilmesi ve gezinme.
- Yusuf: kamera, köşe algılama, gölge azaltma ve görüntü işleme regresyonları.
- Bayram: arşiv, PDF, paylaşım ve tanıtım içeriği.

## Doğrulama

Kaynak kod ve yapılandırma denetimleri yapıldı. Flutter SDK olmadığı için analiz, test ve APK derleme işlemleri bu ortamda çalıştırılamadı. Fiziksel cihazda uçak modu, kamera, düşük kontrastlı fiş, OCR, imza ve kayıt tutarlılığı senaryoları bekliyor.

**Teknik blog:** [Tarama bittiğinde belgeyle işimiz bitmiyor](../blog/hafta-11.html)

**İş planı:** [11. hafta](../is-planlari/Hafta_11.md)
