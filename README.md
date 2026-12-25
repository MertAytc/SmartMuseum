# SmartMuseum

**Bir tablonun önünde durduğunuzda rehber size öneri mi sunmalı, seçiminizi mi beklemeli?**

SmartMuseum, aynı üç eseri iki farklı yoldan keşfetmenizi sağlayan Türkçe ve İngilizce bir Flutter müze rehberidir. Advanced HCI pilotunda ziyaretçinin doğru esere ulaşma süresini, zihinsel çabasını, kontrol hissini ve rehber deneyimini karşılaştırmak için tasarlandı.

| Başlangıç | A · Manuel seçim | B · Yakınlık | Ortak eser ekranı |
|:---:|:---:|:---:|:---:|
| ![Rehber seçimi](docs/screens/home.png) | ![Katalog](docs/screens/catalog.png) | ![Simüle edilen yakınlık](docs/screens/nearby.png) | ![Eser özeti](docs/screens/story.png) |

## İlk çalıştırma

Android için Flutter **3.50.0** (Dart 3.14), JDK 17, Android Studio ve Android SDK kurun. SDK Manager’da platform 35, 36, 37 ve CMake 3.22.1 bileşenlerini kontrol edin. Android Studio’dan bir sanal cihaz başlatın veya USB hata ayıklaması açık bir telefon bağlayın. Gizli depo için GitHub hesabınızın erişimi olmalı.

```sh
git clone https://github.com/MertAytc/SmartMuseum.git
cd SmartMuseum
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

Birden fazla hedef varsa örneğin `flutter run -d emulator-5554` kullanın. İlk derleme Gradle ve Android paketlerini indirebilir. **Demo için Python, API anahtarı veya beacon gerekmez.** iOS derlemesi için macOS, Xcode ve Apple imzalaması gerekir. iOS cihaz testi henüz yapılmadı. Projede web hedefi yoktur.

## Bir dakikalık demo

1. Türkçe’yi seçin. **Design A** içinde “Vincent” yazıp **Arleslı Kadın** kartına dokunun. Görseli büyütmek için tabloya dokunun. “Daha fazla” ile beş bölümü açın.
2. Geri tuşuyla rehber seçimine dönün. **Design B → Tek eser** ile simülasyonu başlatın. Yaklaşık üç saniye sonra öneriyi onaylayın. İki akışta da aynı açıklama açılır.
3. B’de “İki aday” ve “Uzaklaş” seçeneklerini deneyin. Beş saniye yanıtsız kalan öneriyi simgesinden geri açabilirsiniz. [QR etiketleri](pilot/QR.pdf) iki akışta da doğrudan çalışır.

| Özellik | Design A | Design B |
| --- | --- | --- |
| Eser bulma | Tam başlığı söyleme, arama, katalog | BLE önerisi veya yakındaki adaylar |
| Onay | Sesli seçimde metin ve görsel onayı | Tek öneride evet/hayır, listede tek dokunuş |
| QR, anlatım, sesli komut, detay ve sohbet | Ortak | Ortak |

## Gerçek cihaz ve pilot

- **Bluetooth** · Üç Estimote [eşleştirmesini](assets/beacons.json) Design B’deki [Beacon Debug ekranından](docs/SETUP.md#gerçek-ble) kontrol edin. Üç saniye ve sinyal eşikleri sahada kalibre edilecek başlangıç değerleridir.
- **Ses** · Telefonun konuşma tanıma ve seslendirme paketlerini kontrol edin. Kamera, mikrofon ve fiziksel beacon davranışını salonda doğrulayın.
- **Claude** · Sunucu olmadan geliştirme sürümü yerel özeti simülasyon olarak gösterir. Canlı yanıt için [FastAPI ve HTTPS kurulumu](docs/SETUP.md) gerekir. Anahtar yalnız sunucuda kalır.
- **Araştırma** · [Görev sırası ve 24 kabul senaryosu](pilot/checklist.md). Simülasyon gözlemlerini ziyaretçi verisi olarak kullanmayın. Örnek içerikler müze onayı bekliyor.

## Doğrulama

```sh
flutter analyze
flutter test
flutter build apk --debug
```

APK çıktısı `build/app/outputs/flutter-apk/app-debug.apk`. Sunucuyu ayrıca sınamak için Python 3.12+ ortamında proje kökünden çalıştırın.

```sh
python -m venv .venv
# Windows PowerShell
.venv\Scripts\Activate.ps1
# macOS / Linux için bunun yerine
# source .venv/bin/activate
python -m pip install -r backend/requirements.txt
python -m unittest backend.test_main
```

## Kodun haritası

| Konum | Görev |
| --- | --- |
| [main.dart](lib/main.dart) | Dil, tema ve rehber seçimi |
| [visit.dart](lib/guide/visit.dart) | Katalog, yakınlık önerileri ve oturum |
| [catalog.dart](lib/guide/catalog.dart) · [radio.dart](lib/guide/radio.dart) | Yerel kayıtlar, reklam paketleri, zaman ve RSSI kuralları |
| [input.dart](lib/guide/input.dart) · [story.dart](lib/guide/story.dart) | Ses, QR, eser inceleme ve soru akışı |
| [works.json](assets/works.json) · [backend](backend/main.py) | İki dilli örnek koleksiyon ve Claude aracısı |

Önceki taslağın ekranları arşiv amaçlı duruyor. Yeni geliştirmeler için `lib/guide` dizinini kullanın. Görseller proje materyallerinden alınmıştır. Yeniden dağıtımdan önce görsel izinlerini kontrol edin.
