> Arşiv • Önceki prototip notları. Güncel sürüm için [kurulum rehberine](SETUP.md) bakın.

# SmartMuseum — Tasarım Sistemi ve Kullanıcı Deneyimi

**Proje:** `SmartMuseum`  
**Uygulama adı:** SmartMuseum (her yerde aynı)  
**Tarih:** 19 Aralık 2026

---

## 1. Tasarım yönü

Çağdaş müze rehberi; editoryal ve kültürel his, sade mobil kullanılabilirlik. Teknoloji panosu veya kurumsal yönetim ekranı gibi görünmemeli. Müze ziyaretinin sakin, kültürel ve odaklı atmosferini yansıtmalı.

Temel değer: ziyaretçinin eser bilgisinin **uzunluğunu** ve **sunum biçimini** seçebilmesi. AR navigasyon veya eseri bulma ana hedef değildir.

---

## 2. Renk paleti

| Rol | Renk | Kullanım |
|-----|------|----------|
| Arka plan / kırık beyaz | `#F8F7F3` | Scaffold, kart arka planı |
| Koyu mürekit mavi | `#18324B` | Başlıklar, temel metin |
| Koyu teal | `#087E79` | Birincil eylemler, etkin durumlar, ikon vurguları |
| Altın / bronz | `#C59155` | Yalnızca küçük vurgular (ikincil) |
| Açık teal kart | `#EAF2EF` | Durum kartları, not kutuları |
| Sıcak krem not | `#FFF2E5` | Uyarı / bilgi mesajları |
| İnce kenar | `#E7E9E5` | Kart sınırları |

**Kural:** Durum bilgisini yalnızca renkle anlatma; her durum etiketle de desteklenmelidir.

---

## 3. Tipografi

- Büyük, rahat okunan başlıklar; kısa satırlar, yeterli satır aralığı (line height 1.4–1.45).
- Koyu mürekkep mavi (`#18324B`) temel metin rengi; `#586A78` ikincil metin.
- Buton ve kart metinleri yeterli kontrastta.

---

## 4. Bileşen kuralları

- Kartlar ve butonlar dokunmatik kullanım için rahat boyutta (en az 48×48 etkileşim alanı), kenarları hafif yuvarlatılmış (borderRadius 12–24).
- Her öğeyi ayrı bir karta dönüştürme; gereksiz kart yoğunluğu kaçınılmalı.
- Eser görseli yoksa estetik bir yer tutucu kullan ve "örnek içerik" olarak işaretle; rastgele internet görseli kullanma.
- Tüm ana ekranlarda Türkçe metin; İngilizce yerelleştirme yapıya uygun olarak sonraki aşama.

---

## 5. Ekran akışı ve öncelikler

### Ana ekran (1. öncelik)
1. Uygulama adı ve üstte tek bir uygulama dili seçici.
2. Kısa açıklama: "Yakındaki eseri keşfet".
3. Belirgin ama sakin "Beacon tara" eylemi.
4. "QR ile eser seç" ve "Listeden seç" daha düşük görsel ağırlıktaki alternatifler.
5. Beacon durumu için açık mesajlar: taranıyor, eser önerildi, eşleşme yok, izin gerekli, Bluetooth kapalı.
6. Beacon bulunduğunda eseri kullanıcıya öner; bilgiyi kendiliğinden açma.

**Ana ekranda gösterilmeyecek:** çok sayıda istatistik, teknik BLE bilgisi (RSSI, geçici cihaz kimliği) — yalnızca tanılama alanında gerekiyorsa.

### Eser doğrulama ekranı (3. öncelik)
- Eserin görseli, adı ve varsa sanatçısı belirgin.
- Eşleşme reddedilirse tekrar deneme, QR ve liste seçenekleri sunulur.

### Ayrıntıları açma
- Özet doğrudan görünür. Daha fazla, hikâyeyi ve beş başlığı aynı sayfada açar.
- Daha az özete döner. Açma ve kapatma devam eden anlatımı etkilemez.
- Başlık açmak yalnızca metni gösterir. Seslendirme için ziyaretçinin isteği gerekir.

### Eser detay ekranı (5. öncelik)
- Eser adı ve görseli dengeli.
- Açıklama geniş, rahat okunabilir satır aralığında.
- "Dinle" açıkça isteğe bağlı; ses otomatik başlamaz.
- Oynat/duraklat ve ilerleme bilgisi görünür.
- "Daha fazla bilgi" mevcut açıklamayı kaybetmeden ayrıntıya geçir.
- Soru sorma alanı bilgiden ayrı, ekranı kalabalıklaştırmamalı.
- Doğrulanmış bilgi yoksa: "Bu konuda doğrulanmış bilgi yok".

### Eser listesi (7. öncelik)
- "Eser A/B/C" gibi açıkça örnek işaretli kayıtlar.
- Her kayıt beacon kimliği ile eşleştirilebilir; bilinmeyen kimlikler için sahte eşleme yok.

---

## 6. Durumlar ve hata mesajları

| Durum | Kullanıcıya gösterilecek mesaj |
|-------|-------------------------------|
| Tarama sürüyor | "Yakındaki beacon'lar aranıyor." |
| Hiç beacon bulunamadı | "Hiç beacon bulunamadı. QR ile tarayabilir veya listeden seçim yapabilirsiniz." |
| Beacon bulundu, eşleşme yok | "Beacon bulundu ama bu eserle eşleştirilmedi." |
| Birden fazla beacon | En güçlü sinyal önerilir; diğerleri alt listede, ekran titreşmez. |
| Bluetooth kapalı | "Bluetooth'u açarak tekrar deneyin." |
| Bluetooth izni reddedildi | "Beacon taraması için Bluetooth izni gerekli. Ayarlar üzerinden izin verebilirsiniz." |
| QR okunamadı | "QR kodu okunamadı. Lütfen tekrar deneyin veya listeden seçim yapın." |
| Dil içinde içerik yok | "Seçilen dilde bu eser için içerik bulunamadı. Şu anki dilde gösteriliyor." |
| Ses oynatılamıyor | "Sesli anlatım şu anda kullanılamıyor." |
| Sorunun yanıtı yok | "Bu konuda doğrulanmış bilgim yok." |

Hata mesajları teknik kod göstermesin; ne olduğunu ve sıradaki eylemi kısaca anlatsın.

---

## 7. Erişilebilirlik

- Anlamlı buton etiketleri.
- Yeterli renk kontrastı.
- Ölçeklenebilir yazı.
- Nylonı renkle anlatmayan durumlar (durum etiketi + renk).
- Klavyenin açıldığında içerik kaymamasını önle (SafeArea, scrollable listeler).

---

## 8. Veri modeli (önerilen)

```dart
class Artwork {
  String id;
  String title;
  String artist;
  String period;
  String image;           // yer tutucu veya dosya yolu
  String descriptionShort;
  String descriptionMedium;
  String descriptionLong;
  List<String> availableLanguages;
  bool verifiedSource;    // müze tarafından doğrulanmış mı
}

class BeaconArtworkMapping {
  String beaconStableId;
  String artworkId;
  String museumId;
  String? room;           // opsiyonel konum/oda
}

class BeaconObservation {
  String deviceId;        // geçici tarama kimliği
  String? stableBeaconId; // doğrulanmış sabit kimlik
  int rssi;
  DateTime lastSeen;
}
```

İlk aşamada yerel örnek JSON/veri deposu yeterlidir. Gerçek müze API'si veya Cloud hesabı verilmediyse backend kurma.

---

## 9. Gerçek cihazla doğrulanması gerekenler

- Üç Estimote FG1.1 cihazının gerçek yayın kimliği ve reklam paketinin yapısı.
- Android + iOS'de BLE tarama davranışının aynı olup olmadığı (iBeacon vs genel BLE).
- iOS'ta CoreLocation ve iBeacon desteği gerekip gerekmediği.
- UWB mesafe ölçümü telefon/firmware ile doğrulanmadan kullanılmayacak.
- API anahtarı veya gizli bilgi uygulama içine konulmayacak.

---

## 10. Yeni ekranlar ve modaliteler (eklenen)

### QR tarama ekranı (`QrScannerScreen`)
- Kamera erişimi bu prototipte yok; "Kamera erişimi yok" uyarısı gösterilir.
- Örnek eserler doğrulama ekranına (`/verification`) yönlendirilir.
- Gerçek kamera entegrasyonu sonraki aşama; duruş dürüstçe "prototip" olarak işaretlenir.

### Sesli soru girişi (`ArtworkQAScreen`)
- Mikrofon düğmesiyle isteğe bağlı sesli soru girişi.
- Konuşma metni kullanıcıya gösterilir; kullanıcı düzeltip onaylamadan soru gönderilmez.
- Ses tanınamama durumunda metinle yazma alternatifi sunulur.
- "Konuşuyorunuzu dinliyorum…" yükleniyor durumu; mikrofon kapalı durumuna geçişli buton.

### Eser detay ekranı iyileştirmeleri (`ArtworkInfoScreen`)
- Açıklama genişletilebilir: "Daha fazla bilgi / Daha az" toggle (Kısa/Orta/Uzun → Uzun geçişi).
- "Dinle/Duraklat" kontrolleri, ilerleme çubuğu; ses otomatik başlamaz.
- "Ses oynatılamıyor" hata durumu + "Tekrar dene" butonu.
- Soru-cevap bölümü bilgi içeriğinden görsel olarak ayrı.
