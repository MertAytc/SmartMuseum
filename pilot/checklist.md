# Pilot kontrol listesi

## 11. Pilot deneyine hazırlık

Aşağıdaki deney düzeni araştırmacı için öneridir. 1.1 sürümünde [isteğe bağlı araştırmacı ölçümü](../docs/YAYIN-KONTROLU.md) bulunur. Görev sırasında katılımcıya geri sayım veya hedef gösterilmez. İlk ve son giriş yöntemi, QR kullanımı ve ret sayısını gözlemci ayrıca not eder.

- Aynı katılımcı iki tasarımı da denesin. Sekiz kişilik örnek pilotta ikişer kişiye A(X) → B(Y), A(Y) → B(X), B(X) → A(Y), B(Y) → A(X) sıralarını ata. X ve Y farklı hedef eserlerdir. Z yakındaki üçüncü eserdir. Eserlerin fiziksel yerlerini ve QR görünürlüğünü sabit tut. A ve B için aynı telefon, dil, yazı boyutu, ses ayarı ve eşdeğer başlangıç koşulları kullan.
- Dil seçimini ve gereken izinleri zaman ölçümünden önce tamamla. Her deneme öncesinde önceki seçimi, bekleyen önerileri, ses ve sohbet durumunu temizle. B taramasını başlangıç çizgisinde başlat. Önceden birikmiş sinyal süresinin ilk öneriyi erkene çekmesini önle.
- Katılımcıya hedefi göster ve “Bu tablonun hikâyesini açın. İstediğiniz yöntemi kullanabilirsiniz.” de. Deneyde hikâyeyi açmak, doğru eserin ilk kısa açıklamasının görünmesidir. B’de yalnızca öneri kartının görünmesi başarı sayılmaz. Learn More veya Listen zorunlu değildir. Katılımcıların hikâye akordeonunu açmasını istiyorsanız bunu ayrı bir görev olarak tanımlayın.
- Başlangıç işaretinden doğru ekran görünene kadar geçen süreyi ölç. Önerilen sınır 60 saniye. Yardımsız başarı, yardımlı tamamlama, zaman aşımı ve bırakmayı ayır. Yanlış eseri açıp süre içinde yardım almadan düzeltmek başarıdır. Hata sayısını ayrıca kaydet. QR kullanımı gözlemci yardımı değildir. İlk yöntem, son yöntem, QR’a geçiş ve reddedilen öneriyi ayır. Hiçbir seçeneği katılımcıya özellikle tavsiye etme.
- Başarısız denemeler dahil her tasarım sonrasında zihinsel talep (0–100), algılanan kontrol (4 madde, 1–7, ters ifadeli 4. madde için 8 − puan) ve ödüllendiricilik (3 madde, 1–5) yanıtlarını mevcut pilot formu üzerinden al. Form sağlanmazsa orijinal soruları uydurma. Süre farkını yalnızca iki tasarımı da yardımsız tamamlayan eşleşmelerde B − A olarak hesapla. Her tasarımın başarı oranını ve QR kullanımını ayrıca raporla.
- B için ayrıca hedefe yaklaşma ve durmadan yanından geçme denemeleri yap. Önerilen 10 saniyelik gözlem penceresi, 3 saniyelik kararlılık eşiğinden ayrıdır. Yaklaşmada öneri varsa TP, yoksa FN. Geçişte öneri varsa FP, yoksa TN. Tekil yanlış eser önerisini ayrıca işaretle. Çoklu aday listesini ayrı olay olarak kaydet ve tekil öneri sayma. Saha sonuçlarına göre eşikleri ayarla, karşılaştırma sırasında değiştirme.
- İsteğe bağlı araştırmacı çıktısı olarak anonim bir CSV şablonu ver. Örnek alanlar participant_code, order, design, target_id, first_method, final_method, elapsed_ms, outcome, wrong_open_count, rejected_suggestion_count, qr_used, build_mode. Ses, konuşma metni, sohbet içeriği, kişi adı veya cihaz adresi kaydetme. Uygulama içinde ziyaret geçmişi oluşturma.

## 12. Kabul testleri

Her satırı doğrulanabilir test haline getir. Mantık için birim testi, görünür davranış için widget testi, donanım için fiziksel cihaz kontrol listesi kullan. Süreye bağlı testlerde sahte saat ve zaman damgalı sinyal örnekleri kullan. Çalıştırmadığın testi başarılı olarak işaretleme.

| Kimlik | Senaryo | Beklenen sonuç |
|---|---|---|
| C01 | A ve B akışlarını aynı uygulamada ayrı ayrı aç | İki mod seçim ekranından açılır. A Bluetooth izni istemez. |
| C02 | Dil seç, uygulamayı kapat ve aç | Dil korunur. Ayarlardan değiştirilebilir. |
| A01 | Sanatçı adının bir kısmını yaz, listeden seç | Filtre doğru çalışır. Ek onay olmadan özet açılır. |
| A02 | Konuşmayı başlat, bekle, elle bitir, metni düzelt | Onay öncesinde eser açılmaz. Doğru eşleşmede isim ve görsel gösterilir. |
| A03 | Sesli eşleşmeyi reddet veya eşleşme bulama | QR önerilir. Yeniden deneme ve liste erişilebilir kalır. |
| B01 | Güçlü sinyal 2,9 saniye sonra kaybolur | Kart açılmaz. Ayrı kısa ziyaretlerin süreleri birikmez. |
| B02 | Tek geçerli beacon eşik üzerinde 3 saniye kalır | Tek kart görünür. Onaylanana kadar eser değişmez. |
| B03 | İki yakın aday benzer güçte, üçüncü uzak | Sadece yakın adaylar görünür. Seçilen eser tekrar sorulmaz. |
| B04 | Kartı 5 saniye yanıtsız bırak | Kart simgeye küçülür. Simgeyle geri açılır. Uzaklaşınca temizlenir. |
| B05 | Reddet, aynı yerde bekle, uzaklaş ve geri gel | Tekrarlı bildirim yoktur. Yeni ziyarette kararlılık koşulu yeniden aranır. |
| B06 | Bluetooth kapalı veya izin reddedildi | Açıklama, düzeltme yolu ve QR vardır. Genel katalog açılmaz. |
| B07 | Taramayı duraklat, yeniden başlat | Duraklatmada kart üretilmez. Eski ölçümlerle anında seçim yapılmaz. |
| Q01 | Geçerli, bilinmeyen ve yinelenen QR okut | Geçerli kod bir ekran açar. Bilinmeyen kod tekrar denenir. |
| C03 | Özeti aç, detayları genişlet ve daralt | Otomatik ses yoktur. Sayfa değişmez. Beş bölüm erişilebilirdir. |
| C04 | Anlatım sırasında başka bölümün sesini başlat | Aynı anda tek ses duyulur. |
| C05 | B’de anlatım sürerken yeni öneri üret | Kart ses akışını kesmez. Kartın kapanması eseri değiştirmez. |
| C06 | Ses sürerken farklı esere geçmeyi dene | Kal seçimi mevcut durumu korur. Geç seçimi eski sesi durdurup yeni özeti sessiz açar. |
| C07 | Ask AI aç, sesli soruyu düzelt, takip sorusu sor | Anlatım duraklar. Soru onaydan sonra gider. Sohbet aynı eser bağlamını kullanır. |
| C08 | AI yanıtı beklerken başka esere geç | Eski yanıt yeni eserde görünmez ve okunmaz. |
| C09 | Ağ kesilir, mikrofon veya kamera izni reddedilir | Hata anlaşılır ve geri dönülebilir. Kullanılabilir alternatifler korunur. |
| C10 | Büyük yazı ve iki dilde küçük ekranı dene | Taşma, kesik eylem ve erişilemeyen kontrol olmaz. |
| C11 | Aynı eseri A ve B’de aç | İçerik, detay sırası, dinleme ve soru deneyimi aynıdır. |
| C12 | Pilot modunda gerçek sağlayıcı yapılandırılmamış | Sahte başarı üretilmez. Eksik yapılandırma açıkça raporlanır. |
| C13 | B’de öneri beklerken geri dön, A’yı aç, ardından yeniden B’ye gir | A’da öneri veya tarama görünmez. B yeniden açıldığında süre sıfırdan başlar ve eski sohbet yoktur. |
