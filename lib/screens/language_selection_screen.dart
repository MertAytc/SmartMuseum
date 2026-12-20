import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';

/// Dil seçimi ekranı.
///
/// Dil seçimi üst çubuktan açılan basit bir bottom sheet'tir.
/// Seçilen dil local storage üzerinde hatırlanır.
class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key, required this.onLanguageChanged});

  final ValueChanged<String> onLanguageChanged;

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String _selectedLanguage = 'tr';

  final List<Map<String, String>> _languages = const [
    {'code': 'tr', 'label': 'Türkçe'},
    {'code': 'en', 'label': 'English'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmBackground,
      appBar: AppBar(
        title: const Text('Application language'),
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
              'Application language',
              style: AppTheme.styleDisplay,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Select your preferred language for the app interface '
              'and artwork descriptions.',
              style: AppTheme.styleSupporting.copyWith(
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXl),
            ..._languages.map((lang) {
              final isSelected = _selectedLanguage == lang['code'];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spaceMd),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _selectedLanguage = lang['code']!);
                    },
                    icon: Icon(
                      isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: isSelected ? AppColors.primaryTeal : AppColors.mutedText,
                    ),
                    label: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            lang['label']!,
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
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check,
                            size: 18,
                            color: AppColors.primaryTeal,
                          ),
                      ],
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.inkNavy,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primaryTeal
                            : AppColors.border,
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
            const SizedBox(height: AppTheme.spaceXxl),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                variant: ButtonVariant.primary,
                onPressed: () {
                  widget.onLanguageChanged(_selectedLanguage);
                  Navigator.of(context).pop();
                },
                child: const Text('Done'),
                icon: const Icon(Icons.done),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
