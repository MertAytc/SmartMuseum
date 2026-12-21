> Arşiv • Önceki prototip notları. Güncel sürüm için [kurulum rehberine](SETUP.md) bakın.

# SmartMuseum — Cihaz Uygunluluk Değerlendirmesi (Estimote FG1.1)

**Proje:** `SmartMuseum`  
**Hedef cihaz:** 3 adet Estimote FG1.1 (BLE / UWB destekli)  
**Tarih:** 19 Aralık 2026  
**Durum:** Gerçek cihaz kimliği, yayın biçimi, firmware sürümü ve Estimote Cloud hesabı **doğrulanmamıştır**. Bu rapor tahmini/dokümantasyon düzeyindedir.

---

## 1. Cihazın yayınladığı gerçek kimliği ve reklam paketinin bulunması

Estimote FG1.1 cihazı, BLE reklam paketinde (advertising payload) şu kimlikleri taşıyabilir:

- **MAC adresi** (`device.remoteId` / `remoteId.toString()`): Geçici ve randomize olabilir (iOS'ta Private Address). **Kalıcı eşleme için kullanılmamalıdır.**
- **UUID + Major + Minor** (iBeacon formatı): iOS/CoreLocation ile okunabilir; Android'de genel BLE taramasıyla görünmeyebilir (platform kısıtlaması).
- **Estimote sabit kimlik / telemetry**: Estimote SDK veya Estimote Cloud/Web IDE üzerinden öğrenilebilir. Uygulama içinde hardcode edilmemeli.

**Tavsiye:** Gerçek cihazla test edildiğinde, `flutter_blue_plus` ile `onScanResults` dinlenip `advertisementData.serviceData` ve `manufacturerData` incelenerek Estimote'ye ait reklam paketi belirlenmelidir. `beaconStableId` alanı, cihazın advertising payload'ındaki sabit kimlikle doldurulmalıdır (`lib/models/artwork.dart` → `BeaconArtworkMapping.beaconStableId`).

---

## 2. Android ve iOS platform farkları

| Konu | Android | iOS |
|------|---------|-----|
| Genel BLE tarama | `flutter_blue_plus` ile `startScan()` çalışır. `BLUETOOTH_SCAN` + `BLUETOOTH_CONNECT` izinleri gereklidir (Android 12+). | CoreBluetooth ile genel BLE tarama çalışır ancak **iBeacon paketlerini göremeyebilir** (Apple kısıtlaması). |
| iBeacon desteği | Android'de iBeacon paketleri genel BLE taramayla görünmez; özel kütüphane gerekir. | `CoreLocation` + `CLBeaconRegion` ile iBeacon tespiti mümkün. `NSBluetoothAlwaysUsageDescription` gereklidir. |
| Arka plan tarama | Kısıtlı;Foreground Service gerekebilir. | Kısıtlı; "Bluetooth always" izni ve arka plan modu gerekebilir. |
| UWB mesafe ölçümü | Telefon ve firmware destekliyorsa Estimote SDK üzerinden. | Telefon ve firmware destekliyorsa Estimote SDK üzerinden. |

**Sonuç:** Genel BLE taraması (`flutter_blue_plus`) her iki platformda da temel beacon algılaması için yeterli olabilir, ancak **iBeacon formatındaki Estimote FG1.1 paketlerini okumak iOS'ta `CoreLocation` gerektirebilir.** Uygulama şu an genel BLE taraması kullanıyor; iBeacon gerekirse platform-kanal ile native kod eklenmeli.

---

## 3. Genel BLE taraması yeterli değilse alternatifler

| Alternatif | Ne işe yarar | Not |
|------------|-------------|-----|
| **Estimote SDK** | Estimote cihazlarına özel, telemetry ve UWB erişimi | Estimote Cloud hesabı ve API kimlikleri gerektirebilir; şu an projeye dahil **değil**. |
| **iOS CoreLocation** | iBeacon tespiti, arka plan geofencing | Sadece iOS; `NSLocationAlwaysAndWhenInUseUsageDescription` gerekir. |
| **Estimote Web IDE / Cloud** | Cihaz yapılandırması, firmware güncellemesi | Bulut tabanlı; uygulama runtime'ında kullanılmamalı (API anahtarı mobilde saklanmaz). |

**Karar:** MVP'de genel BLE taraması (`flutter_blue_plus`) tutulur. iBeacon / UWB gerekiyorsa sonraki aşama için separate modül olarak eklenir.

---

## 4. UWB mesafe ölçümü

- Telefon ve Estimote FG1.1 firmware uyumluluğu **doğrulanmamıştır.**
- UWB mesafe ölçümü "uygulandı" olarak **sunulmamalıdır.**
- `BeaconObservation.rssi` yalnızca yaklaşık bir yakinluk tahmini sağlar (`proximityForRssi`: immediate/near/far/unknown); kesin metre cinsinden mesafe değildir.

---

## 5. Donanım olmadan test edilemeyen noktalar ("cihazla doğrulanmalı")

Aşağıdaki madde gerçek Estimote FG1.1 cihazı ve hedef telefonlarla test edilmelidir:

1. Üç FG1.1 cihazının reklam paketinin yapısı (UUID/Major/Minor veya Estimote sabit kimliği).
2. Android (API 31+) ve iOS (en son sürüm)lerde `flutter_blue_plus` tarama davranışının eşlik olup olmadığı.
3. iOS'ta iBeacon paketlerinin genel BLE tarama ile görülüp görülmediği (CoreLocation gerekirse).
4. UWB mesafe ölçümünün telefon/firmware ile çalışıp çalışmadığı.
5. Bluetooth izni reddedildiğinde uygulamanın çökmeden hata mesajı gösterip ayarlara yönlendirip yönlendirmediği.
6. Tarama esnasında pil tüketimi ve ısı ontwikki.

---

## 6. Açık kararlar

- Uygulama içine **API anahtarı veya gizli bilgi konulmamıştır.**
- **Estimote Cloud hesabı veya API kimliği varmış gibi davranılmamıştır.**
- Gerçek beacon kimliği–eser eşlemesi, cihazla doğrulanmadan kod içinde sabit kalmamıştır (`demoBeaconToArtwork` sadece örnek/demodur).
- `verifiedSource: false` olan demo içerikleri, müze tarafından doğrulanmadan üretime alınmamalıdır.
- Harita/rota navigasyonu MVP kapsamında **değildir**, sonraki aşama önerisi olarak belgelenecektir.
