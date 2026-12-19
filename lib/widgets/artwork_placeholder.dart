import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Eser görseli yoksa gösterilecek estetik bir yer tutucu.
///
/// Rastgele internet görseli kullanılmaz; örnek içerik olduğu açıkça
/// belirtilir.
class ArtworkPlaceholder extends StatelessWidget {
  const ArtworkPlaceholder({
    super.key,
    this.size = 120,
    this.emoji = '🖼️',
    this.label = 'Örnek içerik',
  });

  final double size;
  final String emoji;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.lightTealCard,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: Border.all(color: AppColors.hairline),
          ),
          alignment: Alignment.center,
          child: Text(emoji, style: const TextStyle(fontSize: 56)),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF774A1C),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
