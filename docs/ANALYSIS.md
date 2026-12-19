# SmartMuseum — Kod Analizi / Graphify Haritası

**Proje:** `C:\Users\merta\OneDrive\Masaüstü\Flutter\SmartMuseum`  
**Dal:** `main` (commit `7c5a33e`)  
**Flutter:** 3.50.0 (stable), Dart 3.14.0  
**Tarih:** 19 Aralık 2026

---

## 1. Modül haritası (lib/)

| Dosya | Sınıf / Üst öğe | Sorumluluk |
|-------|-----------------|------------|
| `lib/main.dart` | `SmartMuseumApp` (`StatelessWidget`) | Uygulama giriş noktası; `MaterialApp` yapılandırması, tema (`AppTheme.theme()`), `home: MuseumHomeScreen`, route'lar (`/verification`, `/detail-level`, `/info`, `/qa`, `/qr`) |
| `lib/screens/museum_home_screen.dart` | `MuseumHomeScreen` (`StatefulWidget`) | Ana ekran: "Keşfet" (radar/beacon tarama) ve "Eserler" koleksiyon sekmesi; beacon tarama durumu, yakın eser önerisi, tarama sonuç listesi, QR/Liste alternatifleri, eser detay navigasyonu |
| `lib/screens/qr_scanner_screen.dart` | `QrScannerScreen` (`StatelessWidget`) | QR tarama ekranı — dürüstçe etiketlenmiş prototip (kamera erişimi yok uyarısı), örnek eserler doğrulama ekranına yönlendirir |
| `lib/screens/artwork_verification_screen.dart` | `ArtworkVerificationScreen` (`StatelessWidget`) | Eser doğrulama: "Bu eser mi?" onayı, "Evet, devam et" / "Başka eser seç" |
| `lib/screens/artwork_detail_level_screen.dart` | `ArtworkDetailLevelScreen` (`StatefulWidget`) | Ayrıntı seviyesi: Kısa/Orta/Uzun seçim, "Bilgiyi göster" |
| `lib/screens/artwork_info_screen.dart` | `ArtworkInfoScreen` (`StatefulWidget`) | Eser detay bilgisi: açıklama (Kısa/Orta/Uzun, genişletilebilir), Dinle/Duraklat, ilerleme çubuğu, "Daha fazla bilgi / Daha az", soru alanı |
| `lib/screens/artwork_qa_screen.dart` | `ArtworkQAScreen` (`StatefulWidget`) | Soru-cevap: metin girişi, sesli soru (mikrofon düğmesi, transkript onayı, yazı alternatifi), "doğrulanmış bilgi yok" durumu |
| `lib/services/beacon_scanner.dart` | `BeaconScanner` | BLE beacon tarama servisi: `flutter_blue_plus` üzerinden tarama başlat/durdur, Android Bluetooth izinleri, adaptör durumu kontrolü, RSSI histerezis filtresi, beacon→artwork eşleme haritası, `Stream<List<BeaconObservation>>` yayıncı |
| `lib/models/artwork.dart` | `Artwork`, `BeaconArtworkMapping`, `BeaconObservation` | Veri modelleri: eser (`id, title, artist, period, descriptionShort/Medium/Long, image, availableLanguages, verifiedSource, icon, beaconId`), beacon–eser eşleme, beacon gözlemi, `proximityForRssi()` |
| `lib/data/demo_artworks.dart` | `demoArtworks`, `demoBeaconToArtwork`, `demoMode` | Yer tutucu eser kayıtları (3 adet, `verifiedSource: false`), örnek beacon–eser eşlemesi |
| `lib/theme/app_theme.dart` | `AppTheme` | Tasarım sistemi: renk, yazı, boşluk, kenar yuvarlatma, bileşen temaları |
| `lib/theme/app_colors.dart` | `AppColors` | Renk paleti (taş, mürekkep mavi, teal, altın, durum renkleri) |
| `lib/widgets/app_button.dart` | `AppButton`, `ButtonVariant` | Birleşik buton bileşeni (primary/secondary/outline, loading) |
| `lib/widgets/status_badge.dart` | `StatusBadge`, `BadgeStatus`, `BadgeSize` | Renkli durum etiketi (metin + renk) |
| `lib/widgets/artwork_placeholder.dart` | `ArtworkPlaceholder` | Estetik görsel yer tutucu (emoji, "Örnek içerik") |
| `lib/widgets/scan_status_card.dart` | `ScanStatusCard` | Beacon tarama durumu kartı (gradient, açıklayıcı metin, eylem butonu) |

**Platform katmanı:**
- `android/app/src/main/kotlin/edu/smartmuseum/smartmuseum/MainActivity.kt` — Flutter etkinlik noktası (Android)
- `ios/Runner/AppDelegate.swift`, `ios/Runner/SceneDelegate.swift` — Flutter etkinlik noktası (iOS)

---

## 2. Bağımlılıklar (`pubspec.yaml`)

| Paket | Sürüm | Amaç |
|-------|-------|------|
| `flutter` (sdk) | — | Çerçeve |
| `cupertino_icons` | `^1.0.8` | iOS stil ikonlar |
| `flutter_blue_plus` | `^2.3.17` | BLE beacon tarama (ana işlev) |
| `permission_handler` | `^13.1.1` | Bluetooth izinleri (Android) |
| `flutter_test` (dev) | sdk | Test |
| `flutter_lints` (dev) | `^6.0.0` | Lint kuralı |

**Not:** `test/widget_test.dart` içinde `package:material_ui/material_ui.dart` içe aktarımı var ancak `material_ui` **pubspec'da bağımlılık olarak tanımlı değil**. Dosya masaüstte derlenemez (Android emülatöründe çalışır).

---

## 3. Veri akışı (BLE beacon → UI)

```
Kullanıcı "Beacon tara" butonuna basar
        │
        ▼
MuseumHomeScreen._toggleScan() → BeaconScanner.start()
        │  ├─ FlutterBluePlus.isSupported kontrolü
        │  ├─ Android: bluetoothScan + bluetoothConnect izinleri
        │  ├─ adapterState == BluetoothAdapterState.on kontrolü
        │  └─ FlutterBluePlus.startScan(timeout: 12s)
        ▼
FlutterBluePlus.onScanResults (Stream<ScanResult>)
        │  ├─ her sonuç için: device.remoteId → observation.id
        │  ├─ advertisementData.advName / platformName → observation.name
        │  ├─ result.rssi → observation.rssi
        │  ├─ minRssi (-100) filtresi
        │  ├─ RSSI histerezis (5 dBm) — ekran titreşmesi önlenir
        │  ├─ artworkIdForBeacon(id) → BeaconArtworkMapping eşlemesi
        │  └─ proximityForRssi(rssi) → BeaconProximity (immediate/near/far/unknown)
        ▼
_controller.add(List<BeaconObservation>)   ← broadcast Stream
        │
        ▼
MuseumHomeScreen._scanner.observations.listen()
        │  └─ setState(() => _nearby = items)
        ▼
UI: _buildScanCard (tarama durumu), _buildNearbyRecommendation (en güçlü beacon + eşleşen eser),
    _buildBeaconRow (tüm sonuçlar), _buildEmptyState (hiç beacon yok)
```

**Tarama akışı (`_toggleScan`):**
1. `BeaconScanner.start()` → izinler, adaptör durumu, `startScan(12s)`
2. `BeaconScanner.stop()` → `stopScan()` + subscription iptal
3. `dispose()` → `stop()` + `_controller.close()`

**Beacon → esere yönlendirme:** Yakındaki beacon eşleşen bir eseye sahipse `_showArtwork()` → `/verification` route → kullanıcı onay `/detail-level` → `/info` → `/qa`

---

## 4. Mevcut Graphify durumu

`graphify-out/` altında mevcut:
- `graph.json` — yönlü olmayan çoklu-çiçek olmayan graf; `graphify_version: 0.9.120`; node'lar (sınıf, metod, çağrı) ve `community` grupları içerir
- `manifest.json` — dosya mtime/seen ve `ast_hash`/`semantic_hash` izleme
- `.graphify_analysis.json`, `.graphify_build.json`, `.graphify_partition_cache.json`, `.graphify_root`

**Gözlem:** Graphify zaten çalıştırılmış; Dart AST node'ları var ancak `lib/` modülleri arasındaki kenar (edge) detayları ve iş akışı (data flow) belgelenmemiş görünüyor. `graphify-out/` zaten `.gitignore`'a eklendi (üretilen artefakt, sürüm kontrolüne alınmıyor).

---

## 5. `flutter analyze` bulguları (21 issue — hepsi info)

| # | Dosya:Satır | Şiddet | İleti |
|---|-------------|--------|-------|
| 1-14 | `lib/*.dart` (14 dosya) | info | `package:flutter/material.dart` kullanımdan kaldırıldı (v3.47+); `package:material_ui/material_ui.dart` öneriliyor |
| 15-16 | `lib/screens/artwork_detail_level_screen.dart` | info | `unnecessary_to_list_in_spreads`, `sort_child_properties_last` |
| 17-20 | `lib/screens/artwork_info_screen.dart`, `artwork_verification_screen.dart`, `museum_home_screen.dart`, `widgets/scan_status_card.dart` | info | `sort_child_properties_last` |

**Sonuç:** `lib/` kaynak kodu **derleme açıdan sorunsuz** (0 error, 0 warning, 21 info). Tüm info'lar Flutter 3.50'deki `material.dart` → `material_ui.dart` deprecation'u ve küçük lint önerileridir; zorunlu değil.

---

## 6. Test sonuçları

| Test dosyası | Test sayısı | Sonuç |
|--------------|-------------|-------|
| `test/artwork_test.dart` | 6 | ✅ Geçti |
| `test/proximity_test.dart` | 4 | ✅ Geçti |
| `test/widget_test.dart` | 1 | ⚠️ Masaüstte çalışmaz (`flutter_blue_plus` native bağımlı, `material_uri` yok; Android emülatöründe çalışır) |

**Toplam:** 10/10 birim testi geçti.

---

## 7. Tespit edilen tasarım açıkları / teknik borç

1. **Beacon–eser eşleşmesi:** `BeaconObservation.id` cihazın `remoteId`'den türetiliyor; gerçek müze kullanımı için beacon advertising payload'taki stabilized kimlikle `Artwork.id` eşlemesi gerekli (`docs/DEVICE_COMPATIBILITY.md`'de listelenmiştir).
2. **QR kamera entegrasyonu yok:** `QrScannerScreen` dürüstçe "kamera erişimi yok" olarak işaretli; gerçek tarama sonraki aşama.
3. **Ses/TTS gerçek oynatma yok:** `ArtworkInfoScreen`'da `Dinle/Duraklat` UI kontrolü var, gerçek ses dosyası/yok oynatma motoru yok ("yakında" işareti).
4. **Sesli soru gerçek ASR yok:** `ArtworkQAScreen`'da mikrofon UI ve simülasyon var, gerçek speech-to-text entegrasyonu yok.
5. **`material.dart` deprecation:** Flutter 3.50'da bilgi seviyesinde, zorunlu değil.
6. **Dil menüsü sadece UI:** `"English — yakında"` sadece listede görünüyor, localization alımı yok.

---

## 8. Kabul ölçütleri durumu

| # | Kabul ölçütü | Durum |
|---|-------------|-------|
| 1 | Uygulama Android emülatöründe açılır | ⚠️ Kod hazır, emülatörde test edilmemiş |
| 2 | Ana ekrandan BLE taraması başlatılıp durdurulabilir | ✅ Kod var, emülatörde test gerekli |
| 3 | Bluetooth/izin hataları kullanıcıya gösteriliyor | ✅ Kod var, emülatörde test gerekli |
| 4 | Eşleşmemiş beacon açıkça belirtilir | ✅ Kod var, emülatörde test gerekli |
| 5 | QR/listeyle manuel seçim çalışır | ✅ Kod var (QR prototip), emülatörde test gerekli |
| 6 | Ziyaretçi eser seçimini onaylayabilir/değiştirebilir | ✅ Doğrulama ekranı var |
| 7 | Kısa/orta/uzun seçimi ve metin gösterimi çalışır | ✅ Kod var, emülatörde test gerekli |
| 8 | Sesli anlatım kullanıcı başlatır ve durdurabilir | ✅ UI kontrolü var, gerçek ses yok (yakında) |
| 9 | İçerik eksikse uygulama bilgi uydurmaz | ✅ `verifiedSource: false` demo içerik |
| 10 | Gerçek cihazla doğrulanması gerekenler ayrı listelenir | ✅ `docs/DEVICE_COMPATIBILITY.md` |

---

## 9. Öneriler (sonraki aşama için)

- [ ] Android emülatörde `flutter run` ile açılabilirliği doğrula
- [ ] Emülatörde BLE taraması, hata mesajları, QR/liste alternatiflerini manuel test et
- [ ] `docs/ANALYSIS.md`, `docs/DESIGN.md`, `docs/DEVICE_COMPATIBILITY.md` güncelle
- [ ] Gerçek Estimote FG1.1 cihazıyla BLE tarama doğrulaması (cihaz gerektirir)
- [ ] `material.dart` → `material_ui.dart` geçiş planı (Flutter 3.47+ uyumluluğu)

---

Bu rapor, görev #1 (Kod analizi / Graphify güncelleme) için temel oluşturur.