import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../theme/app_colors.dart';

/// Eser doğrulama ekranı.
///
/// Beacon taramasıyla önerilen eserin, ziyaretçi tarafından onaylanması
/// gerekir. Bilgi ekranına geçmeden önce "Bu eser mi?" sorusu sorulur.
class ArtworkVerificationScreen extends StatelessWidget {
  const ArtworkVerificationScreen({super.key, required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eser doğrulama'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Bu eser mi?',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Aşağıdaki eseri doğruladıktan sonra bilgi ayrıntı seviyesini '
              'seçebileceksiniz.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: 32),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: AppColors.lightTealCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      artwork.icon,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    artwork.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.ink,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  if (artwork.artist.isNotEmpty &&
                      artwork.artist != 'Müze içeriği eklenecek')
                    Text(
                      artwork.artist,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Başka eser seç'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondaryText,
                      side: const BorderSide(color: AppColors.hairline),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        '/detail-level',
                        arguments: artwork,
                      );
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Evet, devam et'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildPrototypeNote(),
          ],
        ),
      ),
    );
  }

  Widget _buildPrototypeNote() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.lightTealCard,
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Text(
      'Bu sürüm başlangıç prototipidir. Gerçek eser içeriği müze tarafından '
      'doğrulanmadan önce örnek olarak gösterilmektedir.',
      style: TextStyle(color: Color(0xFF315A56), height: 1.4),
    ),
  );
}
