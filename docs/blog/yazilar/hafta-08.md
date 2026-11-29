# Bir fotoğraftaki belgeyi nasıl otomatik buluyoruz?

**Kapsanan hafta:** 23–29 Kasım 2026  
**Yazar:** Bayram Külter

Bir kitabın sayfasını veya masadaki bir formu telefonla fotoğrafladığımızda, ortaya çıkan görüntü yalnızca kağıdı içermez. Masanın dokusu, gölgeler, parmaklar ve kameranın açısı da aynı kadraja girer. Önceki haftada kullanıcının dört köşeyi sürükleyerek belge alanını seçebildiği bir ekran geliştirmiştik. Sekizinci haftada bu akışı bir adım ileriye taşıyıp **belge sınırını otomatik tahmin eden** ve seçilen bölgenin perspektifini düzelten bir yapı hazırladık.

## İlk soru: Fotoğrafta hangi çizgi belgeye ait?

Kameradan gelen görüntü milyonlarca renkli pikselden oluşur. Belge kenarı ise bu piksellerin bir bölümünde renk veya parlaklığın hızla değişmesiyle belirginleşir. Ne var ki bu değişim yalnızca kağıt sınırında gerçekleşmez: Masanın çizikleri veya sayfanın üzerindeki metinler de kenar oluşturur.

Bu nedenle algoritmanın ilk işi, tüm çizgileri belge sınırı kabul etmek yerine daha güçlü adayları öne çıkarmaktır. OpenCV kullanarak hazırladığımız işlem hattında görüntüyü önce sınırlı bir çözünürlüğe indiriyoruz. Bu adım, yüksek megapikselli fotoğraflarda kontur aramanın gereksiz maliyetini azaltmayı hedefliyor.

Ardından sırasıyla **gri tonlama**, **Gaussian bulanıklaştırma** ve **Canny kenar tespiti** uygulanıyor. Gri tonlama renk bilgisini geçici olarak sadeleştiriyor. Gaussian blur küçük pürüzleri yumuşatarak kenar tespitinde paraziti azaltıyor. Canny ise parlaklık geçişlerinin güçlü olduğu pikselleri işaretliyor.

## Bir kenar haritası neden yeterli değil?

Canny çıktısında pek çok kısa ve uzun çizgi bulunabilir. Tek tek çizgilerin dörtgen oluşturup oluşturmadığını anlayabilmek için komşu kenar parçalarını bir araya getirmek gerekir. Bu amaçla küçük bir morfolojik genişletme adımından yararlanıyoruz.

Sonraki adımda OpenCV'nin **kontur analizi** fonksiyonları devreye giriyor. Kontur, benzer sınır boyunca birbirini izleyen noktalardan oluşan bir izdir. Ancak her kontur uygun belge adayı değildir. Bazıları küçüktür, bazıları karmaşık şekillere sahiptir, bazıları da görüntünün neredeyse tamamını kaplayan dış çerçevelerdir.

Bu yüzden belirli bir alanın altındaki ve çok büyük alan kaplayan konturları elemek, ardından konturun çevresini yaklaşık dört köşeli bir poligona sadeleştirmek gerekir. Yaklaşımımızda dört köşeli, dışbükey ve geometrik olarak geçerli adaylar arasından geniş olanı seçiyoruz.

Burada önemli bir ayrım var: **Otomatik algılama kesin sonuç değildir.** Benzer renkte masa ve kağıt, güçlü gölge veya kadraj dışı bir köşe dörtgenin yanlış bulunmasına yol açabilir. Bu nedenle otomatik seçim, kullanıcının düzenleyebildiği bir ilk tahmin olarak tasarlandı.

## Algoritmanın bulduğu köşeler ekrana nasıl taşınıyor?

Köşe tespitini gerçekleştiren kod, fotoğrafı hız için küçültülmüş hâliyle analiz edebiliyor. Fakat düzenleme ekranında fotoğraf farklı bir boyutta görünüyor. Bir noktayı yalnızca `x = 320` gibi bir piksel değeriyle saklamak bu iki gösterim arasında karışıklığa neden olur.

Bunun yerine köşeleri **0 ile 1 arasında normalize edilmiş koordinatlar** olarak ele alıyoruz. Örneğin `(0.2, 0.1)` noktası, fotoğrafın genişliğinin yüzde yirmisi ve yüksekliğinin yüzde onu konumundadır. Bu oranlar görüntü ekranda küçülse de korunur.

Ayrıca köşelerin sıralanması önemlidir. Perspektif dönüşümü, hangi noktanın sol üst, sağ üst, sağ alt ve sol alt olduğunu bilmelidir. Algılanan dört nokta önce geometrik olarak sıralanıyor, ardından dörtgenin geçerli olduğu kontrol ediliyor.

## Perspektif düzeltme ile kırpma arasındaki fark

Geçen haftaki manuel kırpma işlemi, seçilen dörtgenin dışını saydamlaştırıp PNG çıktısı üretiyordu. Bu, arka planı ayırmanın ilk yoluydu; ancak çaprazdan çekilmiş bir sayfa hâlâ yamuk görünüyordu.

Perspektif dönüşümünde farklı bir işlem yapıyoruz. Seçilen dörtgenin dört köşesini, yeni ve düzgün bir dikdörtgenin köşeleriyle eşleştiriyoruz. OpenCV'nin `getPerspectiveTransform` fonksiyonu bu eşleşmeyi temsil eden dönüşüm matrisini hesaplıyor; `warpPerspective` fonksiyonu ise görüntünün piksellerini yeni düzleme taşıyor.

Burada hedef, sayfanın **karşıdan çekilmişe yakın bir görünüme** getirilmesi. Çıktı genişliği ve yüksekliği dörtgenin karşılıklı kenar uzunluklarına göre hesaplanıyor. Çok büyük görüntüler için üst sınır uygulanması, işlemi telefon belleği açısından daha kontrollü hâle getiriyor.

## Peki manuel müdahale ortadan kalkıyor mu?

Hayır. Kullanıcı fotoğrafı onayladığında otomatik sınır arama başlıyor; uygun bir dörtgen bulunursa dört tutamak ekranda gösteriliyor. Köşeler doğru değilse kullanıcı bunları sürükleyerek konumlarını değiştirebiliyor. Otomatik algılama hiçbir sonuç üretmezse manuel seçim yine kullanılabilir durumda kalıyor.

Böylece iki farklı işlev aynı düzenleme ekranında buluşuyor:

- **Otomatik seçim:** Sistem belge sınırını tahmin eder ve ilk dörtgeni yerleştirir.
- **Manuel seçim:** Kullanıcı başlangıç dörtgenini veya otomatik tespit edilen köşeleri kendi ihtiyacına göre ayarlar.

Her iki yol da aynı perspektif düzeltme aşamasında birleşir. Kullanıcının kontrolünü korumak özellikle kitap sayfası, fiş veya kağıt olmayan düz yüzeyler gibi alışılmadık fotoğraflarda önemlidir.

## İşlenen görüntüleri neden aynı klasörde saklıyoruz?

Belge işleme tek başına görüntüyü üretmekten ibaret değildir; kullanıcı aynı sonucu daha sonra açabilmelidir. Bu nedenle otomatik ve manuel düzenlenmiş PNG dosyaları uygulamanın aynı yerel taslak klasöründe saklanıyor. Dosya adlarında işlemin türünü gösteren ön ekler bulunuyor: otomatik sonuçlar `scan_auto_`, manuel sonuçlar `scan_manual_` ile başlıyor.

Önceki sürümün `crop_` ile başlayan taslakları da listede korunuyor. Bu ayrım, yeni sürümün eski belgeleri görünmez hâle getirmesini önlüyor. Dosya kaydı önce geçici bir isimle yazılıp tamamlandığında kalıcı adına alınıyor; yarıda kalan kayıtlar taslak listesine girmiyor.

## Hangi örneklerle değerlendirmek gerekiyor?

Geliştirme kapsamında perspektifli yapay belge ve belge içermeyen düz yüzey görüntülerinden oluşan tekrarlanabilir test girdileri hazırlandı. Bunlar kontur arama ve geçersiz algılama senaryoları için yararlı olsa da gerçek telefon fotoğraflarını tam olarak temsil etmiyor.

Özellikle düşük ışık, gölgeli sayfa, kitap kıvrımı, karmaşık arka plan ve kadraj dışı köşe örnekleriyle ek değerlendirme gerekiyor. Otomatik algılama başarısız olduğunda işlemin tamamen durması yerine manuel yolun korunması, bu belirsizliği kullanıcı açısından yönetilebilir kılıyor.

Sekizinci hafta sonunda kamera fotoğrafı, köşe seçimi, perspektif düzeltme ve PNG taslak saklama parçaları aynı uygulama akışında bir araya geldi. Sonraki geliştirme odağımız, ortaya çıkan görüntünün okunabilirliğini artıran filtreler ve **tek sayfalı PDF üretimi** olacak.
