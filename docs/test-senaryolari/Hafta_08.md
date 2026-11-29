# 8. Hafta — Belge Algılama ve Perspektif Kontrol Senaryoları

**Dönem:** 23–29 Kasım 2026  
**Sorumlu alan:** Yerel dosya yönetimi ve görüntü taslakları

Bu senaryolar, cihaz testlerinde tek bir fotoğrafın algılama, elle düzeltme ve yerel dosya saklama zincirini kontrol etmek için oluşturulmuştur.

## Görüntü grupları

| Senaryo | Görüntü | Beklenen davranış |
|---|---|---|
| Düz sayfa | Kenarlardan boşluk bırakılmış tek kağıt | Dört köşenin tespiti; düzgün dikdörtgen çıktı |
| Perspektifli sayfa | Yandan çekilmiş kağıt | Dörtgen tespiti ve perspektif düzeltmesi |
| Düşük kontrast | Açık renk arka plan ve beyaz belge | Otomatik algılama başarısız olursa manuel köşe seçimi |
| Karmaşık arka plan | Masa üzerinde çok sayıda nesne | Yanlış köşeler kullanıcı tarafından düzenlenebilmeli |
| Belge olmayan fotoğraf | Tek renk veya rastgele görüntü | Otomatik bulma sonucu boş; manuel seçim kullanılabilir |
| Kısmen kadraj dışı | Sayfanın köşesi fotoğrafta yok | Manuel seçime dönüş, hatalı otomatik dörtgen zorlanmamalı |

## Yerel kayıt kontrolleri

1. Otomatik tespit sonucu düzeltilen dosya `scan_auto_*.png` biçiminde saklanır.
2. Kullanıcı köşeleri elle düzenleyip uygularsa `scan_manual_*.png` kaydedilir.
3. Önceki haftanın `crop_*.png` taslakları aynı listede görünmeye devam eder.
4. Uygulama kapatılıp açıldığında taslak PNG kayıtları yeniden listelenir.
5. Dosya eksikse veya bozuksa görüntü açılamadığı kullanıcıya gösterilir.
6. Sonuç görüntüsünün gerçek PNG biçiminde olduğu imza kontrolüyle doğrulanır.
7. Yanlışlıkla iki kere Uygula basılması iki ayrı dosya üretmemelidir.
8. Geçici `.writing` kayıtları tamamlanmamış belge gibi listelenmez.

## Test görüntüsü kaynakları

`src/test/fixtures/` içindeki iki yapay görüntü, algoritmanın tekrarlanabilir girdilerle sınanması için kullanılır:

- `perspective_page.png`: Dörtgen perspektife sahip bir sayfa örneği; keskin sınır ve metin çizgileri içerir.
- `no_document.png`: Belge içermeyen düz yüzey; yanlış olumlu algılamayı kontrol eder.

Bu görüntüler gerçek cihaz fotoğraflarının yerine geçmez; farklı ışık ve açı koşullarında çekilmiş gerçek fotoğraflarla ayrıca sınanmalıdır.
