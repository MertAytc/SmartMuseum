import 'package:material_ui/material_ui.dart';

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
      backgroundColor: AppColors.warmBackground,
      appBar: AppBar(
        title: const Text('Artwork Verification'),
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
              'Is this the artwork?',
              style: AppTheme.styleDisplay,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Confirm this artwork before selecting the information depth.',
              style: AppTheme.styleSupporting.copyWith(
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXxl),
            Center(
              child: Column(
                children: [
                  ArtworkPlaceholder(
                    size: 140,
                    emoji: artwork.icon,
                    label: 'Artwork image',
                  ),
                  const SizedBox(height: AppTheme.spaceLg),
                  Text(
                    artwork.title,
                    style: AppTheme.styleArtworkTitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  if (artwork.artist.isNotEmpty &&
                      artwork.artist != 'Museum content pending')
                    Text(
                      artwork.artist,
                      style: AppTheme.styleArtworkArtist,
                      textAlign: TextAlign.center,
                    ),
                  if (artwork.period.isNotEmpty &&
                      artwork.period != 'Collection record pending')
                    Text(
                      artwork.period,
                      style: AppTheme.styleSupporting.copyWith(
                        color: AppColors.mutedText,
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
                    icon: const Icon(Icons.arrow_back),
                    child: const Text('Choose another'),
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
                    icon: const Icon(Icons.check_circle),
                    child: const Text('Yes, continue'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: AppColors.softTeal,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: const Text(
                'This is an initial prototype. Artwork content will be verified by the museum before release.',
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
