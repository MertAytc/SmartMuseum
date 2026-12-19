import 'package:flutter/material.dart';

/// SmartMuseum tasarım sisteminin renk paleti (DESIGN.md).
///
/// - Kırık beyaz / taş tonları: arka plan ve yüzeyler
/// - Koyu mürekkep mavi: başlıklar ve temel metin
/// - Koyu teal: birincil eylemler, etkin durumlar, ikon vurguları
/// - Altın / bronz: yalnızca küçük vurgular
class AppColors {
  /// Kırık beyaz / taş arkaplanı
  static const Color surface = Color(0xFFF8F7F3);

  /// Koyu mürekkep mavi — başlıklar, temel metin
  static const Color ink = Color(0xFF18324B);

  /// Koyu teal — birincil eylemler, etkin durumlar
  static const Color teal = Color(0xFF087E79);

  /// Altın / bronz — yalnızca küçük vurgular (asla ana renk olarak kullanılmaz)
  static const Color gold = Color(0xFFC59155);

  /// Açık teal kart / not kutusu arkaplanı
  static const Color lightTealCard = Color(0xFFEAF2EF);

  /// Sıcak krem not / uyarı mesajı arkaplanı
  static const Color warmCreamNote = Color(0xFFFFF2E5);

  /// İnce kenar çizgisi
  static const Color hairline = Color(0xFFE7E9E5);

  /// Semantik durum renkleri (her zaman etiketle desteklenir)
  static const Color success = Color(0xFF2E7D32);
  static const Color infoBlue = Color(0xFF1565C0);
  static const Color warning = Color(0xFFF9A825);
  static const Color neutral = Color(0xFF9E9E9E);

  /// İkincil / gevşek metin
  static const Color secondaryText = Color(0xFF586A78);
  static const Color mutedText = Color(0xFF667986);
}
