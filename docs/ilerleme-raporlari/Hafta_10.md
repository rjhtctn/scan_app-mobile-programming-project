# 10. Hafta İlerleme Raporu

**Planlanan dönem:** 7–13 Aralık 2026
**Güncelleme:** 19 Aralık 2026
**Konu:** Çok sayfalı PDF ve SQLite

## Kapsam ve kaynak kod çıktısı

- `ScanSession` ve `PageDraft`: her sayfa için ayrı düzenleme durumu ve sıralama.
- `PagesScreen`: sayfa ekleme, çıkarma, önce/sonra taşıma ve tekrar düzenleme.
- `PdfExporter`: giriş sırasına göre çok sayfalı PDF üretimi; boş giriş reddedilir.
- `AppDb`, `ScanRec`, `PageRec`, `FolderRec` ve `ScanRepo`: belge, sayfa, klasör, ayar ve imza kayıtları.
- `DocumentStore`: dosyalar tamamlandıktan sonra SQLite'a kayıt; düzenleme için ayrı nesil oluşturma.
- `SaveOptionsScreen`: isim, PDF/JPG biçimi, klasör ve isteğe bağlı metin tanıma.

## Görev dağılımı (iş planına göre)

- Rojhat: tarama oturumu, sayfa yönetimi ve kaydetme akışı.
- Yusuf: çoklu sayfa için bağımsız görüntü düzeltme ve filtreleme.
- Bayram: PDF, SQLite ve tanıtım içeriği.

## Doğrulama

SQLite şeması ve geçişi için kaynak ve SQL kontrolleri yapılır. Çok sayfalı PDF ve sayfa sırası için Dart testleri hazırlandı. Gerçek cihazda yeniden açma ve PDF sayfa sayısı final kontrolünde doğrulanacak.

**Teknik blog:** [Bir belgenin sayfalarını tek bir bütün olarak yönetmek](../blog/hafta-10.html)

**İş planı:** [10. hafta](../is-planlari/Hafta_10.md)
