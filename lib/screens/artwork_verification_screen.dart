import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/artwork_placeholder.dart';

/// Eser doğrulama ekranı.
///
/// Beacon taramasıyla önerilen eserin, ziyaretçi tarafından onaylanması
/// gerekir. Bilgi ekranına geçmeden önce "Bu eser mi?" sorusu sorulur.
class ArtworkVerificationScreen extends StatelessWidget {
  const ArtworkVerificationScreen({super.key, required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Eser doğrulama'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          children: [
            Text(
              'Bu eser mi?',
              style: AppTheme.styleHeadline,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Aşağıdaki eseri doğruladıktan sonra bilgi ayrıntı seviyesini '
              'seçebileceksiniz.',
              style: AppTheme.styleBodySmall.copyWith(
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXxl),
            Center(
              child: Column(
                children: [
                  ArtworkPlaceholder(
                    size: 130,
                    emoji: artwork.icon,
                    label: 'Örnek görsel',
                  ),
                  const SizedBox(height: AppTheme.spaceLg),
                  Text(
                    artwork.title,
                    style: AppTheme.styleHeadline.copyWith(
                      fontSize: 26,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  if (artwork.artist.isNotEmpty &&
                      artwork.artist != 'Müze içeriği eklenecek')
                    Text(
                      artwork.artist,
                      style: AppTheme.styleBodySmall.copyWith(
                        color: AppColors.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceXxl),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    variant: ButtonVariant.outline,
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('Başka eser seç'),
                    icon: const Icon(Icons.arrow_back),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: AppButton(
                    variant: ButtonVariant.primary,
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        '/detail-level',
                        arguments: artwork,
                      );
                    },
                    child: const Text('Evet, devam et'),
                    icon: const Icon(Icons.check_circle),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: AppColors.lightTealCard,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: const Text(
                'Bu sürüm başlangıç prototipidir. Gerçek eser içeriği müze tarafından '
                'doğrulanmadan önce örnek olarak gösterilmektedir.',
                style: TextStyle(
                  color: Color(0xFF315A56),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
