# SmartMuseum • A ve B

Tek Flutter uygulaması, iki ziyaret akışı. Önce dil seçilir. Sonraki açılışlar tasarım seçimine gider. Geri tuşuyla tasarım değiştirirken ziyaretin ses, tarama ve sohbet durumu sonlandırılır. Dil ortak, yazı ve hız ayarları tasarıma özeldir. Pilot için aynı ayarları seçin. Önceki taslak README-before-AB.md içinde. Eski lib/screens ve lib/services prototipleri yeni girişe bağlı değil.

## Çalıştırma

Flutter 3.50.0, Dart 3.14, JDK 17 ve Android SDK 35–37 ile proje kökünden

    flutter pub get
    flutter run
    flutter analyze
    flutter test
    flutter build apk --debug

A için **Design A** kartına dokunun. Sanatçı veya başlık yazın, listeye dokunun ya da mikrofonu başlatın. Sesle eser bulmada tam başlık ve iki onay gerekir. A'da tarama yoktur. B için **Design B** kartına dokunun. Geliştirme modunda Tek eser veya İki aday seçin. Yaklaşık üç saniye bekleyin. Beş saniye yanıtsız kalan kartı sayaçtan açın. Uzaklaş sinyali keser. B'de katalog ve sesle eser arama yoktur. Her iki modda da QR doğrudan eser açar.

Geliştirme modunda veya --dart-define=DEMO=true ile test seçenekleri görünür. API adresi yokken örnek yanıt yalnızca yerel özettir. Pilot derlemesi için DEMO parametresini vermeyin. Aşağıdaki adresi gerçek sunucuyla değiştirin.

    flutter build apk --release --dart-define=MUSEUM_API=https://sunucu.example/ask

Mevcut Gradle imzası geliştirme amaçlıdır. Mağaza dağıtımı için kendi imzanız gerekir.

## İçerik ve etiketler

lib/main.dart açılış ve dil tercihini, lib/guide ise katalog, yakınlık, ziyaret oturumu, ses, kamera, eser ve sohbeti içerir. assets/works.json içindeki iki dilli açıklamalar kullanıcı görselleri için geçici örnektir. Müze kaydı olarak doğrulanmamıştır. Başlık, sanatçı, haklar ve metinler sahada kullanılmadan kontrol edilmeli. Her kayıt benzersiz id, qrPayload, imageAsset ve her dilde beş kategori içerir. Görsel bulunamazsa yer tutucu gösterilir.

| Kod | Kayıt | Eser |
| --- | --- | --- |
| QR-018 | artwork_18 | Sokrates’in Ölümü |
| QR-023 | artwork_23 | Gümüş Çorbalık |
| QR-007 | artwork_07 | Zeytin Toplayan Kadınlar |

pilot/QR.pdf dosyasını yazdırın. Veri değiştiğinde python -m pip install qrcode pillow reportlab ve python pilot/labels.py çalıştırın. Kamera yalnızca etikete yöneltilir. Müze izni gerekir.

## Gerçek BLE

Android telefonda Bluetooth ve konumu açın. `flutter run` ile Design B’ye girin. Yakındaki cihazlar ve kullanım sırasında hassas konum izinlerini verin. Üstteki böcek simgesi Beacon Debug ekranını açar (debug veya DEMO). Gerçek BLE seçeneğiyle tek tek cihazları yaklaştırarak ad ve sinyal grafiğini kontrol edin.

Emülatörde Design B → Sinyalleri ayarla (Adjust signals) yolunu kullanın. Üç kaydırıcı −100 ile −30 dBm arasında çalışır. Tek eser için birini −50 yapın. İki aday için diğerini −53 yapın. Design B’de göster düğmesi ayarları korur ve üç saniyelik beklemeyi yeniden başlatır. Sıfırla tüm manuel değerleri −85 dBm yapar.

assets/beacons.json başlangıç eşlemesi EL1FCFA20E → Sokrates’in Ölümü, EL2817EC50 → Gümüş Çorbalık, ELA5696221 → Zeytin Toplayan Kadınlar. Fiziksel yerleşime göre identifier değerlerini değiştirip yeniden derleyin. Bu üç cihaz için estimote anahtarı FE9A servis verisindeki 20 hex baytını izleyen dört bayttan türetilir (EL + 8 hex). Alternatif olarak 015D üreticisiyle birlikte yayın adı okunur. Sahada yeniden tarayıp kimliklerin aynı kaldığını doğrulayın.

- ibeacon için UUID (tire yok) + major + minor, toplam 40 küçük hex karakter. Major ve minor ayrı ayrı dört hex rakamdır.
- eddystone için UID namespace + instance, 32 hex karakter.
- manufacturer için ondalık üretici numarası, iki nokta ve tam veri hex dizesi. Yalnız tüm yük sabitse kullanın. Değişkense lib/guide/radio.dart içinde belgelenmiş sabit alanı ayıklayın. Diğer protokoller için ayrıştırıcı ekleyin.

Başlangıç değerleri −65 dBm eşik, 6 dB fark, 1600 ms örnek boşluğu, 2400 ms ret sıfırlama ve 3000 ms uygunluk. Personelle yaklaşma ve geçiş provası yapın. Reklam sıklığına göre ayarlayıp pilot öncesinde sabitleyin. RSSI mesafe veya niyet kanıtı değildir. Tek paket yeterli değildir.

## Ses ve izinler

speech_to_text sistem tanıyıcısını, flutter_tts yerleşik konuşma motorunu kullanır. Türkçe ve İngilizce dil paketlerini cihazda doğrulayın. Manuel Bitir düğmesi vardır. Sistem erken sonlandırabilir. Metin düzenlenebilir. TTS duraklatmadan sonra son cümlenin başından sürer. Örnek komutlar “açıklamayı oku”, “duraklat”, “devam et”, “durdur”, “daha fazla”, “daha az”, “sanatçıyı anlat”, “tarihsel arka planı oku”. Uygulama kayıt saklamaz. Platformun ses hizmeti çevrimiçi çalışabilir.

Android’de B eser yakınlığı için konum izni, Android 12 ve sonrasında ayrıca yakındaki cihazlar izni ister. Kamera ve mikrofon kullanım anında istenir. iOS açıklamaları Info.plist içinde. macOS/Xcode ile izinler, ses dili, BLE reklam görünürlüğü ve gerçek cihaz testi gerekir. Özellikle iBeacon için iOS Core Location uyarlaması gerekebilir.

## Claude aracısı

    python -m pip install -r backend/requirements.txt
    python -m uvicorn backend.main:app --host 127.0.0.1 --port 8000 --no-access-log

Önce sunucu ortamında ANTHROPIC_API_KEY ve ANTHROPIC_MODEL ayarlayın. backend/.env.example sadece şablondur. API anahtarını uygulamaya koymayın. Sunucuyu yalnız korumalı pilot ağına, HTTPS sonlandırma ve erişim/kota kontrolü arkasına açın. POST /ask seçili kayıt, dil, soru ve son altı mesajla [Messages API](https://platform.claude.com/docs/en/api/messages/create) kullanır. Kullanıcıya soru içeriğinin harici servise gittiğini açıklayın. Sağlayıcının saklama politikası ayrıca incelenmeli. Sunucu konuşma veritabanı tutmaz. Bağlantı hatasında soru korunur.

## Pilot

[Görevler ve 24 kontrol](../pilot/checklist.md). Uygulamayı her denemeden önce seçim ekranına döndürün. B için izinleri önceden verin, başlangıç çizgisinde B'yi açın. Ölçüme tasarım seçimini katmayın. Simülasyon saha verisi değildir. Gerçek BLE kimlikleri, etiketler, ses hizmetleri ve canlı API sahada ayrıca kontrol edilmeli.
