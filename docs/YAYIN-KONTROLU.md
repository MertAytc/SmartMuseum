# SmartMuseum · İkinci hafta sürüm kontrolü

## 1.1.1+3 · Pilot yerleşimi

[iPhone derlemesi](https://github.com/MertAytc/SmartMuseum/actions/runs/52082053736) başarılı. Yerel build klasöründe SmartMuseum-1.1.1.ipa (imzasız) ve SmartMuseum-1.1.1-arm64.apk (geliştirme imzası) hazır. İki arşivde de eşleşmeler doğrulandı. PDF üzerindeki üç QR okundu. 24 Flutter testi geçti. Canlı Claude bağlantısı sonraya bırakıldı. Sırada Sideloadly kurulumu ve fiziksel cihaz denemeleri var.

Her katılımcı aynı üç eseri görür. Liste ve arama sonuçları seçilen dilde alfabetiktir. Eser kimliği ve QR kodu sıralamadan bağımsızdır. [Baskı dosyası](../pilot/QR.pdf) sayfa sırasıyla aşağıdaki cihazların yanına asılır.

| Hedef | Estimote | Eser | QR | TR sırası | EN sırası |
|---|---|---|---|---|---|
| X | EL1FCFA20E | Sokrates’in Ölümü | QR-018 | 23 | 17 |
| Y | EL2817EC50 | Gümüş Çorbalık | QR-023 | 9 | 21 |
| Z | ELA5696221 | Zeytin Toplayan Kadınlar | QR-007 | 30 | 28 |

Liste konumu süreyi etkileyebilir. X ve Y her tasarıma eşit sayıda atanmalı. Örnek sıra P1–2 A/X → B/Y, P3–4 A/Y → B/X, P5–6 B/X → A/Y, P7–8 B/Y → A/X. Hedefi her denemede elle kontrol edin. Aynı katılımcının iki denemesinde dili değiştirmeyin. Z üçüncü sinyal olarak kalır. Telefonlara güncel paket kurulmalı ve her cihaz fiziksel olarak doğrulanmalı.

## 1.1.0+2 · Önceki sürüm

- Faz 1 · Hikâyeyi açıp kapatma, cümle bazında önceki, sonraki, duraklat, sürdür ve durdur denetimleri eklendi. Cümle sayacı süre tahmini değildir. Hareket azaltma tercihinde açılış animasyonu kapalıdır.
- Faz 2 · Ayarlar → Pilot ölçümü üzerinden araştırmacı tarafından başlatılan ölçüm ve CSV kopyalama eklendi. Otomatik testler gerçek kullanıcı sonuçları değildir.
- Faz 3 · HTTPS bağlantısı ve yanıt hatalarında yerel yanıt devreye girer. Kimlik bilgileri veya çalışan bir sunucu adresi bulunmadığı için canlı Claude denemesi yapılmadı.
- Faz 4 · Sürüm kodu artırıldı. iOS iş akışı isteğe bağlı MUSEUM_API depo değişkenini alıyor. Android özel imza desteği eklendi. Paketler mağaza onayı veya dağıtım sertifikası içermez.

## Pilot operatör notları

1. Katılımcının onayını al. P1–P4 için A ardından B, P5–P8 için B ardından A uygula. İki farklı hedefi gruplar arasında dengele. Aynı katılımcıya iki tasarımda aynı kodu ver. Test ve gerçek verileri ayrı cihazlarda veya temiz oturumlarda tut.
2. Her tasarımın başlangıç ekranında Ayarlar → Pilot ölçümü → katılımcı → eser → Erişim seç. Görevi söyle ve Başlat'a dokun. Zaman başlangıcı bu dokunuş, bitişi doğru eserin uygulama durumunda seçilmesidir. İlk pikselin çizim zamanı ölçülmez. Yanlış seçim sayılır ve süre devam eder. Yardım vermeden önce pilot menüsünden Yardım verildi seç. 60 saniye sınırı vardır. Uygulamanın arka plana geçmesi denemeyi iptal eder.
3. Her kullanımdan sonra daha önce hazırlanan sekiz değerlendirme sorusunu ayrı uygula. Bu sürümde öznel puanlar CSV’ye eklenmez. Hatalı denemeleri silmeden dışa aktar, gerekiyorsa analizde ayır.
4. B’de tarama açıkken bir yaklaşma ve bir geçiş denemesi başlat. Her birinde 10 saniye boyunca ana ekranda kal, karta dokunma ve ayarları açma. İlk öneri algılama sayılır. Yaklaşmada öneri TP, yokluğu FN, geçişte öneri FP ve yokluğu TN. Hedef listeye girmiş mi ayrıca kontrol edilir. TP tek başına doğru tablo demek değildir.
5. Ayarlar → Pilot ölçümü → CSV kopyala. Veriler uygulama tercihlerinde kalır. Kodları gerçek isimlerle eşleştirme. Katılımcı kodunu tekrar kullanmadan önce dışa aktar. Ölçümler mikrofon kaydı veya soru metni içermez. Cihazdaki tüm kayıtlar için precision = TP/(TP+FP), recall = TP/(TP+FN), yanlış alarm = FP/(FP+TN). Payda sıfırsa çizgi gösterilir. Erişim süresinde her kodun iptal edilmemiş ilk A ve B denemesi yardımsız başarılmışsa B−A hesaplanır. Negatif medyan B’nin bu örneklemde daha kısa sürdüğünü gösterir. Küçük örneklemden üstünlük veya nedensellik çıkarma.


Yerel sürümde katalog 30 eser içeriyor. Türkçe ve İngilizce anlatımlar, 30 QR etiketi ve iki platformun simgeleri güncellendi. Cihazda önceden kurulan IPA bu değişiklikleri içermez. Canlı servis ve mağaza onayı henüz tamamlanmadı.

## Araştırmacı için değerlendirme

Uygulamada kopyalanan CSV metnini UTF-8 olarak `trials.csv` dosyasına kaydet. [Anket şablonunun](../pilot/ratings-template.csv) kopyasını `ratings.csv` olarak doldur. mental 0–100, c1–c4 1–7, r1–r3 1–5 aralığındadır. Kontrolün dördüncü maddesini ham olarak gir. Araç ters puanlamayı kendisi yapar. Boş satırlar atlanır. Form değiştiyse ölçekleri yeniden kontrol et.

Proje kökünde `python pilot/report.py trials.csv ratings.csv` çalıştır. Anketler hazır değilse ikinci dosyayı atla. Veriler cihazdan bir sunucuya gönderilmez. Her P kodu bir kişiyi temsil eder. Aynı kodu birden çok grup için kullanma. Uygulama tüm oturumların ham oranlarını gösterir. Rapor, iptalleri ve her katılımcının aynı görevdeki tekrarlarını dışlar. Tekli öneri ile çoklu listede hedef bulunmasını ayrı gösterir. Yanlış tanıma, eksik deneme ve yardım durumlarını CSV'den kontrol et. P1–2 A(X)→B(Y), P3–4 A(Y)→B(X), P5–6 B(X)→A(Y), P7–8 B(Y)→A(X) sırasını uygula. X ve Y farklı iki eser olsun.

## Sunumdaki görevlerin cihaz provası

| Slayt ve görev | Deneme | Beklenen sonuç |
|---|---|---|
| 4–5, 10 · A01–04 | Arleslı Kadın adını söyle, metni düzenle, eseri doğrula. Yanlış eseri reddet. | Onaya kadar hikâye açılmaz. Hatalı eşleşmede yeniden deneme veya QR kullanılabilir. |
| 10 · A05–06 | Listede Vincent ara, Ayakkabılar’a dokun. | Kısa anlatım tek dokunuşta açılır. |
| 10–11 · UC03–04 | [Etiket sayfasını](../pilot/QR-30.html) ikinci ekranda aç. İki tasarımda da QR-003 ve QR-030 okut. Geçersiz kod dene. | Üç Kadın ve orman yolu açılır. Hatalı kodda yeniden tarama yapılabilir. |
| 11 · B01–06 | Otomatik açma kapalıyken tek beacon yanında 3 saniye bekle. 5 saniye yanıt verme. Reddet, tekrar dene, yakın sinyallerle tekrarla. | Tek öneri küçülür. Eşit güçteki eserler listelenir. Bir adaya dokunmak yeterlidir. Bluetooth kapalıyken QR kullanılabilir. |
| 6, 12 · UC05–08 | Arleslı Kadın’ı aç. Dinle, daha fazla, bölüm dinleme ve daha azı dene. | Önce Marie Ginoux tanıtılır. Genişletince kafe ve ikinci portre anlatılır. Her bölüm ayrı dinlenir. Ses kendiliğinden başlamaz. |
| 7–8, 12 · UC01, 09–11 | Dinlerken soru ekranına gir. Tarih sorusunu seç, yanıtı dinle. Dili, hızı ve yazı boyutunu değiştir. | Ses duraklar. Yerel yanıt 1888–89 tarihini verir. Desteklenmeyen soruda bilgi uydurulmaz. |
| 14 · Ses kesintisi | Bir hikâye çalarken başka eseri seç. Önce vazgeç, ardından onayla. | İlkinde mevcut ses korunur. İkincisinde yeni esere geçilir. |

## Android deneme paketi

`build/SmartMuseum-1.1.0-arm64.apk` fiziksel ARM64 telefonlar için oluşturuldu. APK arşivi, içindeki 30 eser görseli ve katalog dosyasının kaynakla eşleşmesi kontrol edildi. Bu paket geliştirme anahtarıyla imzalıdır. Çıktı Git takibinde değildir.

Windows’ta AOT derleyicisi Masaüstü yolundaki app.dill dosyasını okuyamadı. Aynı kaynaklar yalnız ASCII karakterleri olan bir klasöre kopyalanınca derleme tamamlandı. Tekrarlamak için bu tür bir klasörde `flutter pub get` ve `flutter build apk --release --target-platform android-arm64` çalıştırın. Tüm mimarileri içeren derleme x86_64 indirme hatası nedeniyle tamamlanmadı.

## Test edilenler

- Flutter analizinde hata yok. 24 Flutter testi ve 2 sunucu testi geçti. Bunlar fiziksel donanım veya canlı Claude yanıt testi değildir.
- Etiket sayfasındaki 30 QR matrisi ayrı bir okuyucuyla çözüldü ve katalogla karşılaştırıldı.
- 20 simge dosyası RGB ve kare PNG olarak doğrulandı.
- Graphify kod grafiği güncellendi. Desteklenmeyen dosyalar için Flutter projesi ve varlıklar ayrıca incelendi.

## Sıradaki işler

1. **Cihaz testi.** iPhone ve Android’de yukarıdaki tabloyu uygula. Özellikle ses izni reddi, yanlış QR, ses sürerken eser değişimi ve düşük ışığı kaydet. Üç Estimote yukarıdaki sabit pilot eserlerine bağlı. Diğer 27 eser liste, ses veya QR ile açılır. Pilot sırasında otomatik açmayı kapalı tut.
2. **UC10.** API adresi yokken hazır sorular ve belirli ifadeler cihazdaki içerikten yanıtlanır. Serbest soru için [sunucuyu](SETUP.md) HTTPS üzerinde çalıştır. ANTHROPIC_API_KEY ve ANTHROPIC_MODEL yalnız sunucuda kalmalı. Flutter derlemesine MUSEUM_API ile tam soru adresini ver. GitHub Actions için MUSEUM_API değişkenini HTTPS /ask adresine ayarla. Anahtarları mobil uygulamaya ekleme. Yayın öncesi API erişimini ve maliyet sınırlarını yapılandır. Gerçek yanıt, zaman aşımı, bilinmeyen soru ve dil değişimini sına.
3. **İçerik kontrolü.** Tarih, görsel eşleşmesi ve kullanım hakkını eser bazında gözden geçir. Metinler kaynaklardan yararlanılarak yeniden yazıldı. Yorum ve gözlem soruları editoryaldir. Müze onayı alınmadı.
4. **Dağıtım.** Güncel kod GitHub’a gönderildikten sonra iPhone iş akışını çalıştır ve yeni IPA’yı imzala. Android mağaza yayını için MUSEUM_KEYSTORE, MUSEUM_STORE_PASSWORD, MUSEUM_KEY_ALIAS ve MUSEUM_KEY_PASSWORD ortam değişkenleriyle imzalı AAB üret. Tanımsız durumda APK yerel deneme anahtarını kullanır. Gizlilik bildirimlerini ve ses verisinin işlenmesini doğrula.

## Eser kaynakları

- QR-001 · [Ayakkabılar](https://www.metmuseum.org/art/collection/search/436533)
- QR-002 · [Arleslı Kadın](https://www.metmuseum.org/art/collection/search/436529)
- QR-003 · [Üç Kadın](https://resources.metmuseum.org/resources/metpublications/pdf/Recent_Acquisitions_A_Selection_1996_1997_The_Metropolitan_Museum_of_Art_Bulletin_v_55_no_2_1997.pdf#page=59)
- QR-004 · [Servili Buğday Tarlası](https://www.metmuseum.org/art/collection/search/436535)
- QR-005 · [Süsenler](https://www.metmuseum.org/art/collection/search/436528)
- QR-006 · [Güller](https://www.metmuseum.org/art/collection/search/436534)
- QR-007 · [Zeytin Toplayan Kadınlar](https://www.metmuseum.org/art/collection/search/436536)
- QR-008 · [Ayçiçekleri](https://www.metmuseum.org/art/collection/search/436524)
- QR-009 · [İlk Adımlar (Millet Yorumu)](https://www.metmuseum.org/art/collection/search/436526)
- QR-010 · [Çiçek Açan Meyve Bahçesi](https://www.metmuseum.org/art/collection/search/436527)
- QR-011 · [Serviler](https://www.metmuseum.org/art/collection/search/437980)
- QR-012 · [Lavtalı Genç Kadın](https://www.metmuseum.org/art/collection/search/437880)
- QR-013 · [Genç Kadın Etüdü](https://www.metmuseum.org/art/collection/search/437879)
- QR-014 · [Su Sürahili Genç Kadın](https://www.metmuseum.org/art/collection/search/437881)
- QR-015 · [Uyuyan Hizmetçi](https://www.metmuseum.org/art/collection/search/437878)
- QR-016 · [Santa Maria della Salute’den Venedik](https://www.metmuseum.org/art/collection/search/437853)
- QR-017 · [Üçüncü Sınıf Vagon](https://www.metmuseum.org/art/collection/search/436095)
- QR-018 · [Sokrates’in Ölümü](https://www.metmuseum.org/art/collection/search/436105)
- QR-019 · [Kavanoz, Fincan ve Elmalar](https://www.metmuseum.org/art/collection/search/435884)
- QR-020 · [Kart Oyuncuları](https://www.metmuseum.org/art/collection/search/435868)
- QR-021 · [Elmalar ve Çuha Çiçeği Saksısı](https://www.metmuseum.org/art/collection/search/435882)
- QR-022 · [Falcı](https://www.metmuseum.org/art/collection/search/436838)
- QR-023 · [Gümüş Çorbalık](https://www.metmuseum.org/art/collection/search/435887)
- QR-024 · [Saçları Taranan Kadın](https://www.metmuseum.org/art/collection/search/436173)
- QR-025 · [Mezzetin](https://www.metmuseum.org/art/collection/search/437926)
- QR-026 · [Jeanne d’Arc](https://www.metmuseum.org/art/collection/search/435621)
- QR-027 · [İspanyol Şarkıcı](https://www.metmuseum.org/art/collection/search/436944)
- QR-028 · [Kayık Gezisi](https://www.metmuseum.org/art/collection/search/436947)
- QR-029 · [Hasatçılar](https://www.metmuseum.org/art/collection/search/435809)
- QR-030 · [Yolcuların Bulunduğu Orman Yolu](https://www.metmuseum.org/art/collection/search/435810)
