# Paperless: fotoğraftan arşive son ürün akışı

**Dönem:** 21 Aralık 2026 (teslim hedefi)
**Hazırlanma:** 19 Aralık 2026

Belgeyi yakalamaktan PDF/JPG arşivine uzanan final sürümü ve kabul ölçütleri.

## Uygulamanın temel deneyimi

Paperless Material 3 arayüzü; ana ekran, tarama, kırpma, önizleme ve araçlar, sayfa listesi, kayıt seçenekleri, belge görüntüleyici ve ayarlar arasında bir ürün akışı sunar. İlk açılıştaki tanıtım turu temel işlevleri görünür hale getirir.

## Farklı belge türleri

Belge, fiş, kartvizit, beyaz tahta ve kimlik kartı modları farklı kullanım amaçlarını aynı tarama akışı içinde sunar. Kimlik kartının ön ve arka yüzü tek A4 uyumlu görüntüde, nominal kart boyutunu hedefleyen kutular içinde yerleştirilir. Yazdırmada gerçek boyut için ölçek ayarı ayrıca kontrol edilmelidir.

## Final demosu

Örnek bir ders notu çekilir, köşeler kontrol edilir ve gölge azaltma uygulanır. İkinci sayfa galeriden veya kameradan eklenir, sıra değiştirilerek PDF kaydedilir. Arşivden tekrar açılır; OCR, yeniden adlandırma ve paylaşım gösterilir. Bu senaryo kayda alınmadan bir video tamamlanmış sayılmaz.

## Kabul ve kalite

Kod yapısı, dosya/yol bağlantıları, SQLite şeması ve kaynak arşivinin bütünlüğü kontrol edilir. Flutter analiz ve testleri ile gerçek Android cihaz doğrulaması final kabulünün gerekli adımlarıdır. Kaynak kodda işlevin bulunması tek başına cihaz testinin geçtiği anlamına gelmez.

## Teslim paketi

Kaynak kod, geçmiş haftaların raporları, son üç haftanın dokümanları, teknik blog, kontrol listesi ve final demo akışı birlikte tutulur. Sunum ve video gerçek cihaz çıktılarıyla tamamlanacak; kurulabilir APK yerel Flutter/Android ortamında üretilip denenmelidir.
