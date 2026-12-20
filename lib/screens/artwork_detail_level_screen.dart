import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';

/// Ayrıntı seviyesi ekranı.
///
/// Ziyaretçi eser bilgisini kısa, orta veya uzun bir açıklama seçer ve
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

  final List<Map<String, String>> _levels = const [
    {
      'value': 'Short',
      'label': 'Short',
      'desc': 'A quick summary',
    },
    {
      'value': 'Medium',
      'label': 'Medium',
      'desc': 'The main story',
    },
    {
      'value': 'Long',
      'label': 'Long',
      'desc': 'A closer look',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmBackground,
      appBar: AppBar(
        title: const Text('Information depth'),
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
              'How much detail?',
              style: AppTheme.styleDisplay,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Choose how much information you would like to see.',
              style: AppTheme.styleSupporting.copyWith(
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXl),
            ..._levels.map((level) {
              final isSelected = _selectedLevel == level['value'];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spaceMd),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        setState(() => _selectedLevel = level['value']),
                    icon: Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isSelected ? AppColors.primaryTeal : AppColors.mutedText,
                    ),
                    label: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                level['label']!,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w700,
                                  color: isSelected
                                      ? AppColors.primaryTeal
                                      : AppColors.inkNavy,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(height: AppTheme.spaceXs),
                              Text(
                                level['desc']!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.mutedText,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(Icons.check, size: 18, color: AppColors.primaryTeal),
                      ],
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.inkNavy,
                      side: BorderSide(
                        color: isSelected ? AppColors.primaryTeal : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                      backgroundColor: isSelected
                          ? AppColors.primaryTeal.withValues(
                              red: 1, green: 1, blue: 1, alpha: 0.06)
                          : null,
                      padding: const EdgeInsets.all(AppTheme.spaceMd),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: AppTheme.spaceXl),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                variant: ButtonVariant.primary,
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
                child: const Text('Show story'),
                icon: const Icon(Icons.visibility),
              ),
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
