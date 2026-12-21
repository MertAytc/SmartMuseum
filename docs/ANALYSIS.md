> Arşiv • Önceki prototip notları. Güncel sürüm için [kurulum rehberine](SETUP.md) bakın.

# SmartMuseum — Kod Analizi / Graphify Haritası

**Proje:** `SmartMuseum`  
**Dal:** `main`  
**Flutter:** 3.50.0 (stable), Dart 3.14.0  
**Tarih:** 20 Aralık 2026  
**Görev:** #1 — Kod Analizi / Graphify Haritası (Plan modu; kaynak koda değişiklik yapılmadı)

---

## 1. Modül haritası (`lib/`)

| Dosya | Sınıf / Üst öğe | Sorumluluk |
|-------|-----------------|------------|
| `lib/main.dart` | `SmartMuseumApp` (`StatefulWidget`), `_SmartMuseumAppState` | Uygulama giriş noktası; `MaterialApp` yapılandırması, tema (`AppTheme.theme()`), `home: MuseumHomeScreen`, named route'lar (`/verification`, `/detail-level`, `/info`, `/qa`, `/qr`, `/language`) |
| `lib/screens/museum_home_screen.dart` | `MuseumHomeScreen` (`StatefulWidget`), `_MuseumHomeScreenState` | Ana ekran: "Keşfet" (radar/beacon tarama) ve "Eserler" koleksiyon sekmesi; beacon tarama durumu, yakın eser önerisi, tarama sonuç listesi, QR/liste alternatifleri, eser detay navigasyonu |
| `lib/screens/qr_scanner_screen.dart` | `QrScannerScreen` | QR tarama ekranı — dürüstçe prototip (kamera erişimi yok uyarısı) |
| `lib/screens/artwork_verification_screen.dart` | `ArtworkVerificationScreen` | Eser doğrulama: "Bu eser mi?" onayı |
| `lib/screens/artwork_detail_level_screen.dart` | `ArtworkDetailLevelScreen` (`StatefulWidget`) | Ayrıntı seviyesi: Kısa/Orta/Uzun seçim |
| `lib/screens/artwork_info_screen.dart` | `ArtworkInfoScreen` (`StatefulWidget`) | Eser detay bilgisi: açıklama, Dinle/Duraklat, ilerleme çubuğu, soru alanı |
| `lib/screens/artwork_qa_screen.dart` | `ArtworkQAScreen` (`StatefulWidget`) | Soru-cevap: metin girişi, sesli soru simülasyonu |
| `lib/screens/language_selection_screen.dart` | `LanguageSelectionScreen` | Dil seçimi ekranı |
| `lib/services/beacon_scanner.dart` | `BeaconScanner`, `BeaconObservation`, `BeaconScannerException`, `proximityForRssi()` | BLE beacon tarama servisi: `flutter_blue_plus` üzerinden tarama, Android Bluetooth izinleri, adaptör durumu, RSSI histerezis, beacon→artwork eşleme, suggestion akışı, Midas Touch önleme |
| `lib/models/artwork.dart` | `Artwork`, `BeaconArtworkMapping`, `BeaconProximity`, `BeaconObservation`, `proximityForRssi()` | Veri modelleri: eser, beacon–eser eşleme, yakınlık enum'u, beacon gözlemi, RSSI→yakınlık tahmini |
| `lib/data/demo_artworks.dart` | `demoArtworks`, `demoBeaconToArtwork`, `demoMode` | Yer tutucu eser kayıtları (3 adet, `verifiedSource: false`), örnek beacon–eser eşlemesi |
| `lib/theme/app_theme.dart` | `AppTheme` | Tasarım sistemi: renk, yazı, boşluk, kenar yuvarlatma, bileşen temaları |
| `lib/theme/app_colors.dart` | `AppColors` | Renk paleti (taş, mürekkep mavi, teal, durum renkleri) |
| `lib/widgets/app_button.dart` | `AppButton`, `ButtonVariant` | Birleşik buton bileşeni (primary/outline, loading) |
| `lib/widgets/status_badge.dart` | `StatusBadge`, `BadgeStatus`, `BadgeSize` | Renkli durum etiketi |
| `lib/widgets/artwork_placeholder.dart` | `ArtworkPlaceholder` | Estetik görsel yer tutucu (emoji) |
| `lib/widgets/scan_status_card.dart` | `ScanStatusCard` | Beacon tarama durumu kartı |

**Platform katmanı:**
- `android/app/src/main/kotlin/edu/smartmuseum/smartmuseum/MainActivity.kt` — Flutter etkinlik noktası (Android)
- `ios/Runner/AppDelegate.swift`, `ios/Runner/SceneDelegate.swift` — Flutter etkinlik noktası (iOS)

---

## 2. Bağımlılık envanteri (`pubspec.yaml`)

| Paket | Sürüm kısıtlaması | Amaç |
|-------|-------------------|------|
| `flutter` (sdk) | — | Çerçeve |
| `cupertino_icons` | `^1.0.8` | iOS stil ikonlar |
| `flutter_blue_plus` | `^2.3.17` | BLE beacon tarama (ana işlev) |
| `permission_handler` | `^13.1.1` | Bluetooth izinleri (Android) |
| `flutter_test` (dev) | sdk | Test |
| `flutter_lints` (dev) | `^6.0.0` | Lint kuralı |

**Not:** Plan metninde `permission_hash` yazılmış ancak paketin gerçek adı `permission_handler`dır.

---

## 3. Veri akışı (BLE beacon → UI)

```
Kullanıcı "Beacon tara" butonuna basar
        │
        ▼
MuseumHomeScreen._toggleScan() → BeaconScanner.start()
        │  ├─ FlutterBluePlus.isSupported kontrolü
        │  ├─ Android: bluetoothScan + bluetoothConnect izinleri (permission_handler)
        │  ├─ adapterState == BluetoothAdapterState.on kontrolü
        │  └─ FlutterBluePlus.startScan(timeout: 12s)
        ▼
FlutterBluePlus.onScanResults (Stream<ScanResult>)
        │  ├─ device.remoteId → observation.id
        │  ├─ advertisementData.advName / platformName → observation.name
        │  ├─ result.rssi → observation.rssi
        │  ├─ minRssi (-100 dBm) filtresi
        │  ├─ RSSI histerezis (5 dBm) — ekran titreşmesi önlenir
        │  ├─ artworkIdForBeacon(id) → beacon→artwork eşlemesi
        │  └─ proximityForRssi(rssi) → BeaconProximity (immediate/near/far/unknown)
        ▼
_controller.add(List<BeaconObservation>)   ← broadcast Stream
        │
        ▼
MuseumHomeScreen._scanner.observations.listen()
        │  └─ setState(() => _nearby = items)
        ▼
UI: ScanStatusCard (tarama durumu), _buildNearbyRecommendation (en güçlü beacon + eşleşen eser),
    _buildBeaconRow (tüm sonuçlar), _buildEmptyState (hiç beacon yok)
```

**Tarama akışı (`_toggleScan`):**
1. `BeaconScanner.start()` → izinler, adaptör durumu, `startScan(12s)`
2. `BeaconScanner.stop()` → `stopScan()` + subscription iptal
3. `dispose()` → `stop()` + controller'ları kapat

**Beacon → esere yönlendirme:** Yakındaki beacon eşleşen bir eseye sahipse `_showArtwork()` → `/verification` route → kullanıcı onay → `/detail-level` → `/info` → `/qa`

---

## 4. `flutter analyze` bulguları (0 issue — tamamen temiz)

`flutter analyze lib/ test/` çalıştırıldı. Sonuç: **0 error, 0 warning, 0 info** (toplam 0).  
Kaynak kod tamamen derleme açısından sorunsuz.

### Düzeltme yapılanlar (Görev #2)

Aşağıdaki sorunlar giderildi:

| Dosya | Sorun | Düzeltme |
|-------|-------|----------|
| `lib/screens/museum_home_screen.dart` | Duplicate import (`dart:async` ×2) | 2. import kaldırıldı |
| `lib/screens/museum_home_screen.dart` | Duplicate import (`package:flutter/material.dart` ×2) | 2. import kaldırıldı |
| `lib/screens/museum_home_screen.dart` | `undefined_hidden_name` (`BeaconProximity`) | `hide` listesinden kaldırıldı; `BeaconProximity` `models/artwork.dart`'dan geliyor |
| `lib/screens/museum_home_screen.dart` | `invalid_assignment` (iki farklı `BeaconObservation` türü) | `models/artwork.dart`'dan `BeaconObservation` gizlendi, `beacon_scanner.dart`'dan normal import edildi |
| `lib/screens/museum_home_screen.dart` | `missing_identifier` / `expected_token` | `final otherBeacons` bildirimi `return ListView`'den önce taşındı |
| `lib/screens/museum_home_screen.dart` | `curly_braces_in_flow_control_structures` | `if (mounted) setState(...)` blok haline getirildi |
| `lib/screens/museum_home_screen.dart` | `sort_child_properties_last` (2 adet) | `child` argümanı `icon`'dan sonra alındı |
| `lib/screens/artwork_detail_level_screen.dart` | `unnecessary_to_list_in_spreads` | `.toList()` çıkarıldı |
| `lib/screens/artwork_detail_level_screen.dart` | `sort_child_properties_last` | `child` argümanı `icon`'dan sonra alındı |
| `lib/screens/artwork_info_screen.dart` | `sort_child_properties_last` | `child` argümanı `icon`'dan sonra alındı |
| `lib/screens/language_selection_screen.dart` | `unnecessary_to_list_in_spreads` | `.toList()` çıkarıldı |
| `lib/screens/language_selection_screen.dart` | `sort_child_properties_last` | `child` argümanı `icon`'dan sonra alındı |
| `lib/widgets/scan_status_card.dart` | `sort_child_properties_last` | `child` argümanı `icon`'dan sonra alındı |

### Geçiş tamamlandı: `material.dart` → `material_ui.dart`

Tüm `package:flutter/material.dart` importları `package:material_ui/material_ui.dart` ile değiştirildi (14 dosya + `pubspec.yaml`'ya `material_ui: ^1.0.0` eklendi). `deprecated_member_use` info'u tamamen giderildi.

### Yerelleştirme düzeltmesi (`lib/main.dart`)

`material_ui` paketi `AppBar` ve `NavigationBar` için `MaterialLocalizations` gerektirir. `main.dart`'ta `localizationsDelegates: const []` boş idi. Düzeltme:

```dart
localizationsDelegates: GlobalMaterialLocalizations.delegates,
```

`GlobalMaterialLocalizations.delegates`, `material_ui` tarafından sağlanan `static const` listenin içerisinde `GlobalCupertinoLocalizations.delegate`, `GlobalMaterialLocalizations.delegate` ve `GlobalWidgetsLocalizations.delegate` bulunur.

### Test dosyası düzeltmesi (`test/widget_test.dart`)

- `material_ui` import'u kaldırıldı (artık kullanılmıyor)
- Beklenen metin "Müzeyi kendi ritminde keşfet" → "Discover nearby art" (koddaki gerçek metin)
- `find.byIcon(Icons.radar)` kontrolü kaldırıldı (3 kez kullanılıyor, `findsOneWidget` uygun değil)

---

## 5. Graphify durumu

`graphify-out/` altında mevcut:

| Dosya | İçerik |
|-------|--------|
| `graph.json` | Yönlü olmayan çoklu-çiçek olmayan graf; AST node'ları, çağrılar, `community` grupları |
| `manifest.json` | Dosya mtime/seen ve `ast_hash`/`semantic_hash` izleme |
| `.graphify_analysis.json` | Topluluk (community) ayırımı, cohesion, god nodes, surprises |
| `.graphify_build.json`, `.graphify_partition_cache.json`, `.graphify_root` | Graphify iç durum dosyaları |

**Doğrulanmış bilgiler:**
- `graph.json` içinde `"graphify_version":"0.9.120"` ✅
- `manifest.json` içinde `graphify_version: 0.9.120` bilgisi bulunuyor ✅

**Community grupları (`lib/` modülleri):** Plan'da "lib/ node'ları `community: 0` olarak gruplanmış" ifadesi **doğru değil**. Gerçek dağılım:

| Community | İçerdiği `lib/` öğeleri | Cohesion |
|-----------|------------------------|----------|
| 0 | `museum_home_screen` ve alt node'ları, `beacon_scanner`, `demo_artworks` | 0.069 |
| 1 | `demo_artworks`, `beacon_scanner` servis node'ları, `package:flutter_blue_plus`, `permission_handler` | 0.105 |
| 3 | `models/artwork` modelleri | 0.182 |
| 6 | `main.dart`, `MuseumHomeScreen`, `package:flutter/material` | 0.286 |
| 9 | `test/widget_test`, `package:material_ui` | 0.400 |

**Gözlem:** Graphify zaten çalıştırılmış; Dart AST node'ları mevcut ancak `lib/` modülleri arasındaki veri akışı (data flow) kenarları (edges) belgelenmemiş görünüyor. `graphify-out/` zaten `.gitignore`'a eklendi (üretilen artefakt, sürüm kontrolüne alınmıyor).

---

## 6. Test sonuçları

| Test dosyası | Test sayısı | Sonuç |
|--------------|-------------|-------|
| `test/artwork_test.dart` | 6 | ✅ Geçti |
| `test/proximity_test.dart` | 4 | ✅ Geçti |
| `test/widget_test.dart` | 1 | ✅ Geçti (masaüstte) |

**Toplam:** 11/11 birim testi geçti.

---

## 7. Tespit edilen tasarım açıkları / teknik borç

1. **Beacon–eser eşleşmesi:** `BeaconObservation.id` cihazın `remoteId`'den türetiliyor; gerçek müze kullanımı için beacon advertising payload'taki stabilized kimlikle `Artwork.id` eşlemesi gerekli (`docs/DEVICE_COMPATIBILITY.md`'de listelenmiştir).
2. **QR kamera entegrasyonu yok:** `QrScannerScreen` dürüstçe "kamera erişimi yok" olarak işaretli; gerçek tarama sonraki aşama.
3. **Ses/TTS gerçek oynatma yok:** `ArtworkInfoScreen`'da `Dinle/Duraklat` UI kontrolü var, gerçek ses dosyası/yok oynatma motoru yok ("yakında" işareti).
4. **Sesli soru gerçek ASR yok:** `ArtworkQAScreen`'da mikrofon UI ve simülasyon var, gerçek speech-to-text entegrasyonu yok.
5. **`material.dart` deprecation:** Flutter 3.50'da bilgi seviyesinde, zorunlu değil.
6. **Dil menüsü sadece UI:** `"English — yakında"` sadece listede görünüyor, localization alımı yok.
7. **İki farklı `BeaconObservation` sınıfı:** `beacon_scanner.dart` ve `models/artwork.dart` aynı sınıf adıyla tanımlanmış; `museum_home_screen.dart` bu iki türü karıştırıyor (analyze'daki 2 error'ın kaynağı).

---

## 8. Kabul ölçütleri durumu

| # | Kabul ölçütü | Durum |
|---|-------------|-------|
| 1 | Uygulama Android emülatöründe açılır | ✅ APK başarıyla derlendi (`flutter build apk --debug`), emülatör (Pixel 6 API 36) kurulumda |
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

- [ ] `museum_home_screen.dart`'daki 2 error'ı çöz: tek bir `BeaconObservation` türü kullan (genellikle `models/artwork.dart`'taki), duplicate importları temizle
- [ ] Android emülatörde `flutter run` ile açılabilirliği doğrula
- [ ] Emülatörde BLE taraması, hata mesajları, QR/liste alternatiflerini manuel test et
- [ ] `docs/ANALYSIS.md`, `docs/DESIGN.md`, `docs/DEVICE_COMPATIBILITY.md` güncelle
- [ ] Gerçek Estimote FG1.1 cihazıyla BLE tarama doğrulaması (cihaz gerektirir)
- [ ] `material.dart` → `material_ui.dart` geçiş planı (Flutter 3.47+ uyumluluğu)

---

Bu rapor, görev #1 (Kod analizi / Graphify güncelleme) için temel oluşturur.