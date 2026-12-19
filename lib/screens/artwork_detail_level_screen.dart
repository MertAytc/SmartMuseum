import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../theme/app_colors.dart';

/// Ayrıntı seviyesi ekranı.
///
/// Ziyaretçi eser bilgisini kısa, orta veya uzun olarak seçer ve
/// "Bilgiyi göster" ile sonraki ekrana geçer.
class ArtworkDetailLevelScreen extends StatefulWidget {
  const ArtworkDetailLevelScreen({super.key, required this.artwork});

  final Artwork artwork;

  @override
  State<ArtworkDetailLevelScreen> createState() =>
      _ArtworkDetailLevelScreenState();
}

class _ArtworkDetailLevelScreenState extends State<ArtworkDetailLevelScreen> {
  String? _selectedLevel;

  final List<String> _levels = const ['Kısa', 'Orta', 'Uzun'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilgi uzunluğunu seçin'),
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
              'Ne kadar bilgi istersiniz?',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Eser hakkında kısa, orta veya uzun bir açıklama seçebilirsiniz. '
              'Seçiminiz sadece bu esere özel değildir; tercihiniz hatırlanmaz.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: 32),
            ..._levels.map((level) {
              final isSelected = _selectedLevel == level;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _selectedLevel = level),
                    icon: Icon(
                      isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: isSelected ? AppColors.teal : AppColors.secondaryText,
                    ),
                    label: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          level,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: isSelected ? AppColors.teal : AppColors.ink,
                            fontSize: 17,
                          ),
                        ),
                        if (isSelected) const Icon(Icons.check, size: 18),
                      ],
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      side: BorderSide(
                        color: isSelected ? AppColors.teal : AppColors.hairline,
                        width: isSelected ? 2 : 1,
                      ),
                      backgroundColor: isSelected
                          ? AppColors.teal.withValues(red: 1, green: 1, blue: 1, alpha: 0.08)
                          : null,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _selectedLevel == null
                    ? null
                    : () {
                        Navigator.of(context).pushNamed(
                          '/info',
                          arguments: {
                            'artwork': widget.artwork,
                            'level': _selectedLevel,
                          },
                        );
                      },
                icon: const Icon(Icons.visibility),
                label: const Text('Bilgiyi göster'),
                style: FilledButton.styleFrom(
                  backgroundColor: _selectedLevel == null
                      ? AppColors.neutral
                      : AppColors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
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
