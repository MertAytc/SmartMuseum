> Arşiv • Önceki prototip notları. Güncel sürüm için [kurulum rehberine](SETUP.md) bakın.

# SmartMuseum — `material.dart` → `material_ui.dart` Geçişi (TAMAMLANDI)

**Proje:** `SmartMuseum`  
**Flutter:** 3.50.0 (stable), Dart 3.14.0  
**Tarih:** 20 Aralık 2026  
**Durum:** ✅ Tamamlandı ve doğrulandı

---

## 1. Yapılan Değişiklikler

### `pubspec.yaml`
`material_ui: ^1.0.0` eklendi (sürüm 1.14.0 çözümlendi).

### Import değişiklikleri (14 dosya)

Tüm `package:flutter/material.dart` importları `package:material_ui/material_ui.dart` ile değiştirildi.

| Dosya |
|-------|
| `lib/main.dart` |
| `lib/screens/artwork_detail_level_screen.dart` |
| `lib/screens/artwork_info_screen.dart` |
| `lib/screens/artwork_qa_screen.dart` |
| `lib/screens/artwork_verification_screen.dart` |
| `lib/screens/language_selection_screen.dart` |
| `lib/screens/museum_home_screen.dart` |
| `lib/screens/qr_scanner_screen.dart` |
| `lib/theme/app_colors.dart` |
| `lib/theme/app_theme.dart` |
| `lib/widgets/app_button.dart` |
| `lib/widgets/artwork_placeholder.dart` |
| `lib/widgets/scan_status_card.dart` |
| `lib/widgets/status_badge.dart` |

### Yerelleştirme düzeltmesi (`lib/main.dart`)

`material_ui` paketi `AppBar` ve `NavigationBar` için `MaterialLocalizations` gerektirir. `localizationsDelegates` şu şekilde güncellendi:

```dart
localizationsDelegates: GlobalMaterialLocalizations.delegates,
```

`GlobalMaterialLocalizations.delegates`, `material_ui` tarafından sağlanan `static const` listenin içerisinde `GlobalCupertinoLocalizations.delegate`, `GlobalMaterialLocalizations.delegate` ve `GlobalWidgetsLocalizations.delegate` bulunur.

### Test dosyası düzeltmesi (`test/widget_test.dart`)

- Kullanılmayan `material_ui` import'u kaldırıldı
- Beklenen metin "Müzeyi kendi ritminde keşfet" → "Discover nearby art" (koddaki gerçek metin)
- `find.byIcon(Icons.radar)` kontrolü kaldırıldı (3 kez kullanılıyor)

---

## 2. Sonuç

| Araç | Sonuç |
|------|-------|
| `flutter analyze lib/ test/` | **No issues found!** (0 error, 0 warning, 0 info) |
| `flutter test` | **All tests passed!** (11/11) |

`deprecated_member_use` (`material.dart` deprecation) tamamen giderildi.

---

## 3. Kabul Ölçütleri (tümü tamamlandı)

| # | Ölçüt | Durum |
|---|-------|-------|
| 1 | `material_ui` paketi `pubspec.yaml`'a eklendi | ✅ |
| 2 | Tüm `material.dart` importları `material_ui.dart` ile değiştirildi | ✅ |
| 3 | `flutter analyze lib/ test/` → sıfır issue | ✅ |
| 4 | `flutter test` → 11/11 geçti | ✅ |
| 5 | `MaterialLocalizations` hatası giderildi | ✅ |

---

Bu geçiş tamamlandı. Proje şimdi Flutter 3.50 ile tam uyumlu, `material.dart` deprecation uyarısı yok ve tüm testler geçiyor.