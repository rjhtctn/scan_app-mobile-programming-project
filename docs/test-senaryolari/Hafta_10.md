# 10. hafta — Çok sayfalı PDF ve SQLite kabul senaryoları

| Senaryo | Beklenen sonuç |
|---|---|
| Üç farklı boyutta sayfa ekle | Her sayfanın kendi önizlemesi ve düzenleme durumu |
| İlk ve son sayfayı yer değiştir | PDF sayfa sırası aynı şekilde değişir |
| Orta sayfayı kaldır | Sayaç iki, PDF iki sayfa |
| Boş liste kaydet | PDF üretimi engellenir |
| PDF/JPG format seçimi | Uygun biçimde dosya ve SQLite kaydı |
| Uygulamayı kapat ve aç | Belge, klasör, sayfa sırası ve başlık korunur |
| Kayıt sırasında dosya yazma hatası | Eski belgeye zarar gelmez |

Dart testleri: `final_session_test.dart`, `multi_page_pdf_test.dart`. Kaynak kod hazırlanmıştır; Flutter testleri cihaz/SDK ortamında çalıştırılacaktır.
