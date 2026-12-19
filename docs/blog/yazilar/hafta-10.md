# Bir belgenin sayfalarını tek bir bütün olarak yönetmek

**Dönem:** 7–13 Aralık 2026
**Hazırlanma:** 19 Aralık 2026

Tek bir fotoğraftan çok sayfalı, sıralanabilir ve cihazda saklanabilir bir belgeye geçiş.

## Sayfa ile belge aynı şey değil

Bir tarama oturumundaki her görüntü bağımsız bir sayfadır. PageDraft nesnesi kaynak görüntüyü, kırpılan dosyayı, seçilen filtre ve kontrastı, çizimleri ve filigranı birbirinden ayırır. Bir sayfada yapılan değişikliğin diğer sayfaları etkilememesi bu ayrım sayesinde mümkün olur.

## Kullanıcının sırası PDF’nin sırasıdır

Sayfalar ekranı küçük önizlemeler ve sayfa sayacı sunar. Yeni fotoğraf veya galeri görüntüsü eklenebilir; mevcut sayfalar kaldırılabilir ya da komşularıyla yer değiştirebilir. PdfExporter, görüntüleri oturumdaki sırayla PDF sayfalarına dönüştürür. Her görüntü kendi oranını korur; kimlik kartı bir A4 uyumlu sayfada birleştirilir.

## Dosya ile kayıt neden ayrı?

Yüksek çözünürlüklü görselleri veritabanına gömmek yerine uygulamanın özel depolama alanında dosya olarak tutuyoruz. SQLite tablolarında belge kimliği, başlık, tarih, biçim, klasör, sayfa sayısı ve dosya yolları saklanıyor. Sayfaların pageIndex alanı PDF’deki sırayı koruyor. Bu yapı uygulamanın tekrar açılmasında arşivi yeniden oluşturmayı kolaylaştırıyor.

## Bir kayıt işlemi yarıda kalırsa

Kaydetme ve düzenleme işlemlerinde yeni bir dosya nesli hazırlanıyor; PDF ve sayfa dosyaları tamamlandıktan sonra SQLite işlemi yürütülüyor. Başarısız bir düzenlemede önceki belge dosyaları silinmiyor. Başarılı güncellemeden sonra artık kullanılmayan eski dosyalar temizleniyor.

## Kullanıcının denetimi

Kaydetme ekranı belge adı, PDF/JPG seçimi, klasör ve isteğe bağlı OCR sunuyor. Görüntü işleme ve bu arşiv işlemleri cihazda yürütülmek üzere tasarlandı. Fiziksel cihazda sıralama, kayıt, yeniden açma ve hata durumlarının doğrulanması final kontrol listesinde yer alıyor.
