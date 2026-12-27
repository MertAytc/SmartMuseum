# SmartMuseum

**Bir tablonun önünde durduğunuzda rehber size öneri mi sunmalı, seçiminizi mi beklemeli?**

SmartMuseum, 30 eserlik koleksiyon ve üç fiziksel beacon ile çalışan Türkçe ve İngilizce bir Flutter müze rehberidir. Advanced HCI pilotunda ziyaretçinin doğru esere ulaşma süresini, zihinsel çabasını, kontrol hissini ve rehber deneyimini karşılaştırmak için tasarlandı.

| Başlangıç | A · Manuel seçim | B · Yakınlık | Ortak eser ekranı |
|:---:|:---:|:---:|:---:|
| ![Rehber seçimi](docs/screens/home.png) | ![Katalog](docs/screens/catalog.png) | ![Simüle edilen yakınlık](docs/screens/nearby.png) | ![Eser özeti](docs/screens/story.png) |

[Güncel kullanım akışları, kaynaklar ve cihaz test planı](docs/YAYIN-KONTROLU.md)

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

1. Türkçeyi seçin. Design A → Listeden seç ekranında “Vincent” yazıp Arleslı Kadın kartına dokunun. Eseri büyütün, kısa özeti dinleyin ve Daha fazla ile hikâyeyi açın.
2. Soru sor ekranında “Ne zaman yapıldı?” seçeneğine dokunun. Yanıtı dinleyin. Başka bir soru için Hazır sorular menüsünü açın.
3. Design B’de gerçek bir beacon yanında üç saniye bekleyin. Tek öneriyi onaylayın veya yakın sinyallerde listeden seçin. Bluetooth olmadan [30 QR etiketinden](pilot/QR-30.html) birini başka bir ekrandan okutabilirsiniz.

| Özellik | Design A | Design B |
| --- | --- | --- |
| Eser bulma | Tam başlığı söyleme, arama, katalog | BLE önerisi veya yakındaki adaylar |
| Onay | Sesli seçimde metin ve görsel onayı | Tek öneride evet/hayır, listede tek dokunuş |
| QR, anlatım, sesli komut, detay ve sohbet | Ortak | Ortak |

## Gerçek cihaz ve pilot

- **Bluetooth** · Üç Estimote [eşleştirmesini](assets/beacons.json) fiziksel cihazda kontrol edin. Geliştirici paneli normal kullanımda gizlidir. Üç saniye ve sinyal eşikleri sahada kalibre edilecek başlangıç değerleridir.
- **Ses** · Telefonun konuşma tanıma ve seslendirme paketlerini kontrol edin. Kamera, mikrofon ve fiziksel beacon davranışını salonda doğrulayın.
- **Claude** · Sunucu adresi tanımlanmamışsa iki platformda da hazır sorular kayıtlı eser metinlerinden yanıtlanır. Canlı yanıt için [FastAPI ve HTTPS kurulumu](docs/SETUP.md) gerekir. Anahtar yalnız sunucuda kalır.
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
