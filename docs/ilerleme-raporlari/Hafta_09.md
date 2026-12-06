# 9. Hafta İlerleme Raporu

**Tarih aralığı:** 30 Kasım–6 Aralık 2026  
**Konu:** Görüntü filtreleri, gölge azaltma ve tek sayfalı PDF  
**Ekip:** Rojhat Çetin, Yusuf Emre Gözcü, Bayram Külter

## Haftanın hedefi

Sekizinci hafta sonunda perspektifi düzeltilmiş PNG olarak saklanan belge
fotoğraflarını düzenlenebilir hâle getirmek ve sonuçları cihazda tek sayfalı
PDF dosyalarına dönüştürmek.

## Tamamlanan geliştirmeler

### Görüntü filtreleri — Yusuf Emre Gözcü

- `document_filters.dart` içerisinde orijinal, gri tonlama, siyah-beyaz ve
  kontrast işleme seçenekleri oluşturuldu.
- Siyah-beyaz filtre, belgenin farklı bölgelerindeki aydınlatmaya uyum
  sağlayan adaptif eşikleme yaklaşımıyla uygulandı.
- Belge gölgelerini azaltmak için geniş alanlı Gaussian bulanıklıkla tahmin
  edilen arka plan kullanılarak aydınlatma normalizasyonu eklendi.
- Gölge azaltma, yazıları daha görünür kılmayı hedefleyen gri tonlamalı bir
  çıktı üretir. Sonucun her ışık koşulunda kusursuz olması beklenmez.
- Filtreler ve gölge azaltma için PNG üretimi, görüntü boyutu ve hatalı giriş
  senaryolarını kapsayan testler yazıldı.

### PDF üretimi ve yerel dosyalar — Bayram Külter

- `pdf` paketine dayanan tek sayfalı A4 PDF oluşturma modülü eklendi.
- Kullanıcı isteğine bağlı `SCAN APP` filigranı sayfaya yerleştirilebiliyor.
- Üretilen dosyalar uygulamanın belgeler dizinindeki `scan_pdfs` klasörüne
  geçici dosya üzerinden güvenli biçimde kaydediliyor.
- PDF listesi, dosya uzantısı ve PDF imzası kontrolüyle oluşturuluyor.
- PDF oluşturma ve filigran seçeneğini kapsayan otomatik testler eklendi.

### Arayüz ve entegrasyon — Rojhat Çetin

- Belge sonucundan filtre düzenleyicisine geçiş eklendi.
- Filtre seçimi, gölge azaltma anahtarı, görüntü önizlemesi ve filigran
  seçeneği aynı ekranda birleştirildi.
- PDF oluşturma sonrası belgeyi görüntülemek için `printing` tabanlı önizleme
  ekranı hazırlandı.
- Ana ekrana kayıtlı PDF belgelerinin listesi eklendi.

## Haftalık çıktı

**Kamera → köşe seçimi / perspektif düzeltme → filtre / gölge azaltma →
PDF oluşturma → yerel kayıt → PDF önizleme** akışını destekleyen kaynak kod
hazırlandı. Kaynak PNG dosyaları değiştirilmeden korunuyor.

## Kontrol ve değerlendirme

Test senaryoları `docs/test-senaryolari/Hafta_09.md` ve
`src/test/` altında bulunuyor. Kodda hata yönetimi ve kaynak temizliği
uygulandı. Gerçek Android cihazda kamera, OpenCV, PDF önizleme ve yazdırma
entegrasyonlarının birlikte çalışması ayrıca test edilecektir.

## Sonraki hafta

Onuncu haftada çok sayfalı PDF oluşturma, sayfa ekleme/çıkarma ve sıralama
arayüzüne odaklanılacak.

**Teknik blog:** [9. hafta — Belgedeki gölgeler neden zor?](../blog/hafta-09.html)  
**İş planı:** [9. hafta](../is-planlari/Hafta_09.md)
