# Tarama bittiğinde belgeyle işimiz bitmiyor

**Dönem:** 14–20 Aralık 2026
**Hazırlanma:** 19 Aralık 2026

Yerel belge arşivi, düzenleme, OCR, imza ve paylaşım özelliklerinin birlikte çalışması üzerine.

## Arşivde bir belgeyi bulmak

Ana ekranın görevi yalnızca yeni taramayı başlatmak değildir. Kayıtlı belgeler, sayfa sayısı ve küçük kapak görseliyle listelenir. Klasörler belgeleri gruplar; başlık ve OCR ile tanınmış metin üzerinden arama yapılabilir. Kayıtlar SQLite’dan okunur.

## Bir belgeyi yeniden açmak

Görüntüleyici sayfalar arasında gezinmeye, yakınlaştırmaya, belgeyi yeniden adlandırmaya ve silmeye izin verir. Kullanıcı sayfa ekleyebilir, sayfaların sırasını değiştirebilir ve tek bir sayfayı kaldırabilir. PDF değişikliklerden sonra yeniden üretilir. Paylaşım kullanıcı tarafından başlatılır; sistemin paylaşım paneli seçilecek hedefi belirler.

## Kamera ve düzenleme zinciri

Canlı kamera önizlemesinde kararlı köşe algılama otomatik çekimi destekler. Çekimden sonra 8 Aralık düzeltmesindeki düşük kontrastlı belge algılama akışı kullanılır. Geçerli dört köşe bulunamazsa tam görüntü veya manuel seçim sunulur. Perspektif düzeltme, filtreler ve gölge azaltma sonrasında sayfa önizlenebilir.

## OCR ve imza

ML Kit Latin yazı tanıma, cihazdaki görüntüdeki metinleri seçip kopyalamayı ve kaydedilen metinle arama yapmayı destekler. İmzalar şeffaf PNG olarak özel klasörde tutulur; kullanıcı imzanın konumunu ve boyutunu ayarlayabilir. İmza görsel bir işaret olup kriptografik dijital imza değildir.

## Yerel çalışma ve kontrol

Android ana manifesti internet ve ağ durumu izinlerini kaldıracak biçimde düzenlenmiştir. Geliştirme derlemeleri Flutter hata ayıklama bağlantısı için farklı izinlere sahip olabilir. Nihai paket, uçak modunda kamera, galeri, OCR, PDF ve arşiv adımlarıyla ayrıca doğrulanmalıdır.
