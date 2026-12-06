# Scan App — Tek Sayfalı PDF İşlemleri

## İşlem akışı

1. Fotoğraf çekilir ve dört köşe onaylanır.
2. Perspektif düzeltme sonucu PNG taslağına kaydedilir.
3. Belge sonucu ekranından **Filtrele ve PDF oluştur** seçilir.
4. Görüntü filtresi ve isteğe bağlı gölge azaltma seçilir.
5. İstenirse PDF filigranı etkinleştirilir.
6. **PDF oluştur ve görüntüle** işlemi çalıştırılır.
7. PDF `scan_pdfs/scan_*.pdf` altında saklanır; PDF önizleme açılır.

## Dosya yönetimi

- PNG taslaklar `scan_drafts` klasöründe korunur.
- PDF çıktıları `scan_pdfs` klasöründe tutulur.
- PDF kaydı, `.writing` dosyasına yazım tamamlandıktan sonra yeniden adlandırılır.
- Ana ekran yalnızca beklenen ada ve PDF dosya imzasına sahip kayıtları listeler.
- Bu aşamada tek sayfa desteklenir; çok sayfalı PDF sonraki aşamadadır.

## Görüntü seçenekleri

- **Orijinal:** Kaynak renkli görüntü.
- **Gri tonlama:** Renk kanallarının tek parlaklık kanalına indirgenmesi.
- **Siyah-beyaz:** Yerel koşullara duyarlı adaptif eşikleme.
- **Kontrast:** Parlaklık ölçeğinin yeniden düzenlenmesi.
- **Gölge azaltma:** Yaklaşık arka plan aydınlatmasına göre normalizasyon;
  gri tonlama sonucu üretir ve çok koyu gölgelerde kaybolmuş bilgiyi kurtaramaz.
- **Filigran:** PDF sayfasına isteğe bağlı `SCAN APP` metni eklenmesi.

## Kullanılan dosyalar

- `src/lib/scan/document_filters.dart` — filtreleme
- `src/lib/pdf/pdf_builder.dart` — A4 PDF düzeni
- `src/lib/data/pdf_store.dart` — yerel kayıt ve listeleme
- `src/lib/ui/filter_editor_screen.dart` — seçenekler ve önizleme
- `src/lib/ui/pdf_preview_screen.dart` — PDF görüntüleme

Android cihaz üzerinde PDF görüntüleme ve paylaşma entegrasyonunun gerçek
koşullarda kontrol edilmesi gerekir.
