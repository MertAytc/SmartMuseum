# SmartMuseum — Kod Analizi / Graphify Haritası

**Proje:** `C:\Users\merta\OneDrive\Masaüstü\Flutter\SmartMuseum`  
**Dal:** `main` (commit `1e2b713`)  
**Flutter:** 3.50.0 (stable), Dart 3.14.0  
**Tarih:** 19 Aralık 2026

---

## 1. Modül haritası (lib/)

| Dosya | Sınıf / Üst öğe | Sorumluluk |
|-------|-----------------|------------|
| `lib/main.dart` | `SmartMuseumApp` (`StatelessWidget`) | Uygulama giriş noktası; `MaterialApp` yapılandırması, tema (M3, teal/ink renkleri), `home: MuseumHomeScreen` |
| `lib/screens/museum_home_screen.dart` | `MuseumHomeScreen` (`StatefulWidget`) | Ana ekran: "Keşfet" (radar/beacon tarama) ve "Eserler" koleksiyon sekmesi; beacon tarama durumu, yakın eser kartı, tarama sonuç listesi, eser detay bottom-sheet'i, dil menüsü |
| `lib/services/beacon_scanner.dart` | `BeaconScanner` | BLE beacon tarama servisi: `flutter_blue_plus` üzerinden tarama başlat/durdur, Android Bluetooth izinleri, adaptör durumu kontrolü, `Stream<List<BeaconObservation>>` yayıncı |
| `lib/models/artwork.dart` | `Artwork`, `BeaconObservation` | Veri modelleri: eser (`id, title, artist, period, description, icon`) ve beacon gözlemi (`id, name, rssi`) |
| `lib/data/demo_artworks.dart` | `demoArtworks` (`const List<Artwork>`) | Yer tutucu eser kayıtları (3 adet); müze içeriğiyle değiştirilecek |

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

**Not:** `test/widget_test.dart` içinde `package:material_ui/material_ui.dart` içe aktarımı var ancak `material_ui` **pubspec'da bağımlılık olarak tanımlı değil**.

---

## 3. Veri akışı (BLE beacon → UI)

```
FlutterBluePlus.onScanResults (Stream<ScanResult>)
        │
        ▼
BeaconScanner._scanSubscription.listen()
        │  ├─ her sonuç için: device.remoteId → observation.id
        │  ├─ advertisementData.advName / platformName → observation.name
        │  ├─ result.rssi → observation.rssi
        │  └─ _observations[id] = BeaconObservation (RSSI'ye göre sıralı)
        ▼
_controller.add(List<BeaconObservation>)   ← broadcast Stream
        │
        ▼
MuseumHomeScreen._scanner.observations.listen()
        │  └─ setState(() => _nearby = items)
        ▼
UI: _buildNearbyCard (en güçlü), _buildBeaconRow (tüm sonuçlar), _buildScanCard
```

**Tarama akışı (`_toggleScan`):**
1. `BeaconScanner.start()`:
   - `FlutterBluePlus.isSupported` kontrolü
   - Android: `Permission.bluetoothScan` + `Permission.bluetoothConnect` istenir
   - `FlutterBluePlus.adapterState.first == BluetoothAdapterState.on` kontrolü
   - `FlutterBluePlus.startScan(timeout: 12s)`
2. `BeaconScanner.stop()`: `stopScan()` + subscription iptal
3. `dispose()`: `stop()` + `_controller.close()`

---

## 4. Mevcut Graphify durumu

`graphify-out/` altında mevcut:
- `graph.json` — yönlü olmayan çoklu-çiçek olmayan graf; `graphify_version: 0.9.120`; node'lar (sınıf, metod, çağrı) ve `community` grupları içerir; `lib/` altındaki node'lar `community: 0`'a bağlı
- `manifest.json` — dosya mtime/seen ve `ast_hash`/`semantic_hash` izleme (13 dosya; `lib/main.dart`, `pubspec.yaml`, `lib/screens/museum_home_screen.dart`, `lib/services/beacon_scanner.dart`, `lib/models/artwork.dart`, `lib/data/demo_artworks.dart`, `test/widget_test.dart` dahil)
- `.graphify_analysis.json`, `.graphify_build.json`, `.graphify_partition_cache.json`, `.graphify_root`

**Gözlem:** Graphify zaten çalıştırılmış; Dart AST node'ları var ancak `lib/` modülleri arasındaki kenar (edge) detayları ve iş akışı (data flow) belgelenmemiş görünüyor. `graphify-out/` zaten `.gitignore`'a eklendi (üretilen artefakt, sürüm kontrolüne alınmıyor).

---

## 5. `flutter analyze` bulguları (6 tespit)

| # | Dosya:Satır | Şiddet | İleti |
|---|-------------|--------|-------|
| 1 | `lib/main.dart:1:1` | info | `package:flutter/material.dart` kullanımı kullanımdan kaldırıldı (v3.47+); `package:material_ui/material_ui.dart` öneriliyor |
| 2 | `lib/screens/museum_home_screen.dart:3:1` | info | Aynı `material.dart` kullanımdan kaldırma uyarısı |
| 3 | `test/widget_test.dart:9:8` | info | `material_ui` importing paketi bir bağımlılık değil (`depend_on_referenced_packages`) |
| 4 | `test/widget_test.dart:9:8` | error | `package:material_ui/material_ui.dart` URI'si bulunamadı (`uri_does_not_exist`) |
| 5 | `test/widget_test.dart:16:35` | error | `MyApp` sınıfı yok (`creation_with_non_type`; uygulama sınıfı `SmartMuseumApp`) |
| 6 | `test/widget_test.dart:23:34` | error | `Icons` tanımsız (`undefined_identifier`) |

**Sonuç:** `lib/` kaynak kodu derleme açıdan sorunsuz (sadece 2 bilgi seviyesinde deprecation uyarısı). `test/widget_test.dart` ise bozuk: başlangıç şablonundan kalan `MyApp`/`Icons.add`/`material_ui` referanslarıyla derlenemiyor.

---

## 6. Tespit edilen tasarım açıkları / teknik borç

1. **Beacon–eser eşleşmesi yok:** `BeaconObservation.id` cihazın `remoteId`'den türetiliyor; modeldeki yorum da bu geçici olduğunu belirtiyor. Gerçek müze kullanımı için beacon advertising payload'taki stabilized kimlikle `Artwork.id` eşlemesi gerekli.
2. **Bozuk test dosyası:** `test/widget_test.dart` çalışmıyor; yeni bir test paketi yazılması gerekiyor (`Artwork` modeli ve `BeaconScanner` mantığı için).
3. **SegmentedButton işlevsiz:** `_showArtwork()` içinde `"Kısa"/"Orta"/"Uzun"` segmented butonunun `onSelectionChanged: (_) {}` boş; içerik boyutu değişimi bağlanmamış.
4. **`material.dart` deprecation:** Flutter 3.50'da `package:flutter/material.dart` kullanımdan kaldırıldı; `package:material_ui/material_ui.dart`'a geçiş öneriliyor (şu anlık bilgi seviyesinde, zorunlu değil).
5. **Dil menüsü sadece UI:** `"English — yakında"` sadece listede görünüyor, localization alımı yok.

---

## 7. Öneriler (Graphify güncelleme ve sonraki görevler için)

- [ ] Graphify'ı yeniden çalıştırıp `lib/` kenarlarını (import/call) ve iş akışını güncellemek
- [ ] `test/widget_test.dart`'ı `SmartMuseumApp`/`MuseumHomeScreen` üzerine yeniden yazmak
- [ ] `BeaconScanner`'a RSSI eşiği ve beacon–artwork eşleme haritası eklemek
- [ ] `material.dart` → `material_ui.dart` geçiş planı hazırlamak (Flutter 3.47+ uyumluluğu)
- [ ] Eser detay ekranı (`artwork_detail_screen.dart`) ve navigasyon eklemek

---

Bu rapor, görev #1 (Kod analizi / Graphify güncelleme) için temel oluşturur. Sonraki görev (beacon servisi güçlendirme) bu haritada belirtilen açıkları hedef alabilir.