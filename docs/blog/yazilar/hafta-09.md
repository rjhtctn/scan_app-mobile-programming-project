# Belgedeki gölgeler neden zor? Filtrelerden PDF'ye bir tarama zinciri

**Yazar:** Bayram Külter  
**Çalışma dönemi:** 30 Kasım–6 Aralık 2026  
**Konu:** Görüntü iyileştirme, aydınlatma normalizasyonu ve tek sayfalı PDF

Telefonla bir belgeyi tam karşıdan çekmek, fotoğrafın iyi bir tarama olduğu
anlamına gelmiyor. Masadaki lambanın açısı, telefonu tutan elin gölgesi veya
sayfa üzerindeki kırışıklıklar, beyaz kâğıdın bir bölümünü gri bir zemine
dönüştürebiliyor. Özellikle küçük puntolu metinlerde bu fark, belgenin
okunmasını zorlaştırıyor. Bu hafta, sekizinci haftanın perspektif düzeltme
akışının ardından görüntünün *nasıl göründüğü* sorusuna odaklandık.

## Aynı belgenin dört farklı görünümü

Belge işleme sırasında her zaman tek doğru filtre yok. Renkli bir faturada
mühür veya imza bilgisini korumak için **orijinal** görüntü uygun olabilir.
Gri tonlama renkli arka planı sadeleştirir. **Siyah-beyaz** modda amaç,
özellikle metinleri açık bir zemin üzerinde okunaklı kılmaktır. **Kontrast**
ayarında ise koyu ve açık tonlar arasındaki farkı artırırız.

Bu dört seçeneği tek bir `DocumentFilters` modülünde topladık. Kullanıcı
filtreler arasında geçiş yaptığında işlem daha önce filtrelenmiş görüntüye
değil, **orijinal perspektifi düzeltilmiş PNG** dosyasına uygulanıyor. Böylece
arka arkaya filtre değiştirmek görüntüde kademeli kalite kaybına yol açmıyor.

## Neden sabit bir eşik değeri kullanmıyoruz?

Kâğıt üzerindeki bütün piksellerin aynı parlaklıkta olmadığını düşünelim.
Sayfanın gölgeli tarafındaki beyaz pikselin değeri 145, aydınlık taraftaki
bir harfin çevresindeki beyaz pikselin değeri 245 olabilir. Bütün görüntüye
sabit bir eşik uygulandığında gölgeli bölümün önemli bir kısmı yanlışlıkla
siyahlaşabilir.

Bu nedenle siyah-beyaz görünümde **adaptif eşikleme** (adaptive thresholding)
kullanıyoruz. OpenCV, eşik değerini görüntünün tamamı için tek seferde
belirlemek yerine her pikselin yakın çevresindeki parlaklık değerlerine göre
hesaplar. Bu yaklaşım hem gölgeli hem aydınlık bölümlerde metnin ayrışmasına
yardımcı olabilir.

## Gölge giderme yerine neden aydınlatma normalizasyonu diyoruz?

Fotoğraftaki bir gölgeyi geriye dönük olarak bütünüyle silmek her zaman
mümkün değil. Gölgenin altında kalan bir yazının bilgisi sensör tarafından
hiç kaydedilmemişse yazılım onu geri getiremez. Bu nedenle hedefi gölgeyi
**azaltmak** ve sayfanın aydınlatmasını daha dengeli hâle getirmek olarak
belirledik.

Algoritma önce görüntüyü gri tonlamaya dönüştürüyor. Ardından geniş
çekirdekli bir **Gaussian blur** ile sayfanın yavaş değişen arka plan
aydınlatmasını tahmin ediyor. Son adımda görüntünün her piksel değeri,
bulunduğu bölgenin tahmini arka planına göre yeniden ölçekleniyor:

`düzeltilmiş ≈ orijinal / tahmini_aydınlatma × 235`

Bu işlem yerel aydınlatma farklarını azaltmayı amaçlıyor. Koyu yazı ve çizgi
gibi ayrıntılar, geniş alanlı bir bulanıklaştırmaya göre çok daha hızlı
değiştiğinden işlem sırasında görece korunabiliyor. Ancak çok sert gölgelerde,
parlak yüzeylerde ve kıvrımlı sayfalarda sonuç değişebilir.

Bu sürümde gölge azaltma **gri tonlamalı sonuç** üretiyor. Renkleri koruyan
aydınlatma düzeltmesi daha farklı bir işlem hattı gerektirir; kullanıcı
arayüzünde bu ayrımı görünür tutuyoruz.

## Bir filtreyi önizlemeden PDF'ye taşımak

Görüntüyü iyileştiren algoritmanın ürettiği şey yine bir piksel dizisi.
`FilterEditorScreen` kullanıcının seçtiği filtreyi ve gölge azaltma durumunu
takip ediyor, görüntünün yeni PNG önizlemesini gösteriyor. Her seçimin
kaynak dosyaya zarar vermemesi için düzenleme sonucu bellek üzerinde tutuluyor.

Kullanıcı sonucu beğendiğinde **PDF oluştur** komutuyla bu PNG tek bir A4
sayfasına yerleştiriliyor. Sayfanın görüntü alanını aşmamak için görüntü
orantılı biçimde sığdırılıyor. Dileyen kullanıcı sayfanın alt kısmına küçük
bir `SCAN APP` filigranı ekleyebiliyor. Filigran PNG'ye değil, PDF sayfasına
uygulanıyor; bu nedenle kaynak taslak bozulmuyor.

## Dosyanın kaybolmaması da işin bir parçası

Üretilen PDF'yi doğrudan son adına yazmak yerine önce geçici bir
`.writing` dosyası oluşturuyoruz. Yazma işlemi tamamlanınca dosya `scan_`
ile başlayan kalıcı adına taşınıyor. Böylece yarım kalan bir kayıt,
kullanıcının belge listesinde tamamlanmış bir PDF gibi görünmüyor.

Uygulama açıldığında `scan_pdfs` klasörü taranıyor. Yalnızca `.pdf` uzantısı
taşıyan ve `%PDF-` imzasıyla başlayan dosyalar listeleniyor. PDF önizleme
ekranı aynı dosyayı açarak görüntüleme, paylaşma ve yazdırma seçeneklerini
sunuyor.

## Sıradaki soru: Birden fazla sayfa nasıl yönetilecek?

Tek sayfalı PDF, belge tarama zincirinin önemli bir aşaması. Ancak sözleşme,
ödev veya ders notu çoğu zaman birkaç sayfadan oluşuyor. Önümüzdeki
çalışmada tek bir fotoğrafı işlemekten çok, birden fazla sayfayı ekleme,
sıralama ve tek PDF içinde birleştirme problemini ele alacağız.

Bu haftanın kodunda görüntü filtreleri, gölge azaltma, PDF oluşturma ve
yerel kayıt için ayrı modüller bulunuyor. Birim testleri de eklendi; gerçek
Android cihaz üzerinde kamera ve PDF görüntüleyiciyle uçtan uca kontrol
ayrıca yapılacak.
