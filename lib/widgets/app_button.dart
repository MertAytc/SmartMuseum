import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Uygulama genelinde kullanılan birleşik buton bileşeni.
///
/// [variant] ile primary (teal), secondary (gold vurgulu) veya outline
/// stilleri seçilebilir. Tüm butonlar minimum 48×48 dp dokunma alanı ve
/// 54 dp yüksekliğe sahiptir.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.fullWidth = false,
    this.isSelected = false,
    this.icon,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool isLoading;
  final bool fullWidth;
  /// Seçili durumda buton filled (primary) stiline geçer ve işaret işareti gösterir.
  final bool isSelected;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          icon!,
          const SizedBox(width: AppTheme.spaceSm),
        ],
        if (isLoading)
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        else
          child,
      ],
    );

    if (fullWidth) {
      content = SizedBox(
        width: double.infinity,
        child: Align(
          alignment: Alignment.center,
          child: content,
        ),
      );
    }

    switch (variant) {
      case ButtonVariant.primary:
        return FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primaryTeal,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 17),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            minimumSize: const Size(double.infinity, AppTheme.buttonHeight),
          ),
          child: content,
        );
      case ButtonVariant.secondary:
        return FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.goldAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 17),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            minimumSize: const Size(double.infinity, AppTheme.buttonHeight),
          ),
          child: content,
        );
      case ButtonVariant.outline:
        if (isSelected) {
          return FilledButton(
            onPressed: effectiveOnPressed,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 17),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              minimumSize: const Size(double.infinity, AppTheme.buttonHeight),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check, size: 20, color: Colors.white),
                const SizedBox(width: AppTheme.spaceSm),
                content,
              ],
            ),
          );
        }
        return OutlinedButton(
          onPressed: effectiveOnPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.inkNavy,
            side: const BorderSide(color: AppColors.border),
            padding: const EdgeInsets.symmetric(vertical: 17),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            minimumSize: const Size(double.infinity, AppTheme.buttonHeight),
          ),
          child: content,
        );
    }
  }
}

enum ButtonVariant { primary, secondary, outline }
