# 9. Hafta — Görüntü Filtreleri ve PDF Kontrol Senaryoları

**Çalışma dönemi:** 30 Kasım–6 Aralık 2026

## Görüntü işleme

| Senaryo | Beklenen sonuç |
|---|---|
| Renkli PNG üzerinde orijinal filtre | Geçerli PNG, aynı görüntü boyutu |
| Gri tonlama | Üç kanal yerine gri tonlamalı görüntü |
| Siyah-beyaz | Adaptif eşikleme ile okunaklı siyah metin ve açık arka plan |
| Kontrast | Parlaklık dağılımı yeniden ölçeklenmiş görüntü |
| Sol tarafı karanlık ve sağ tarafı aydınlık belge | Gölge azaltmayla aydınlatma farkının azaltılması |
| Gölge azaltma + siyah-beyaz | İşlem zincirinin hata üretmeden tamamlanması |
| Hatalı / boş görüntü | Kullanıcıya anlaşılır hata ile dönülmesi |

Gölge azaltma, geniş Gaussian bulanıklıkla tahmin edilen arka plana bölme
(normalizasyon) kullanır. Bu yaklaşım renkleri korumaz; gri belge üretir.
Yazının çok koyu gölge altında kaybolduğu kaynak görüntülerde bilgi geri getirilemez.

## Tek sayfalı PDF

| Senaryo | Beklenen sonuç |
|---|---|
| Geçerli PNG'den PDF üretimi | `%PDF-` imzasıyla başlayan geçerli çıktı |
| Filigran kapalı | Sayfa üzerinde yalnızca görüntü |
| Filigran açık | Sayfanın sağ altına `SCAN APP` filigranı eklenmesi |
| PDF kaydı | `scan_pdfs/scan_*.pdf` dosyasının oluşturulması |
| Uygulama ana ekranı | Kayıtlı PDF'lerin yeniden listelenmesi |
| PDF önizleme | Görüntüleme, paylaşma ve yazdırma seçenekleri |
| Eksik / hatalı dosya | Hatanın kullanıcıya gösterilmesi |

`src/test/document_filters_test.dart` ve `src/test/pdf_builder_test.dart` otomatik test
senaryolarını içerir. Android cihaz üzerinde çalışma ve PDF önizlemesi ayrıca
doğrulanmalıdır.
