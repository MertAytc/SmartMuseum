import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Renkli durum etiketi. Durum bilgisi yalnızca renkle değil, metinle de
/// desteklenir (erişilebilirlik için).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.status,
    this.size = BadgeSize.small,
  });

  final String label;
  final BadgeStatus status;
  final BadgeSize size;

  @override
  Widget build(BuildContext context) {
    final color = _colorForStatus(status);
    return Container(
      padding: size == BadgeSize.small
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(red: 1, green: 1, blue: 1, alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: size == BadgeSize.small ? 11 : 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Color _colorForStatus(BadgeStatus status) {
    switch (status) {
      case BadgeStatus.success:
        return AppColors.primaryTeal;
      case BadgeStatus.info:
        return AppColors.deepTeal;
      case BadgeStatus.warning:
        return AppColors.goldAccent;
      case BadgeStatus.neutral:
        return AppColors.mutedText;
      case BadgeStatus.teal:
        return AppColors.primaryTeal;
    }
  }
}

/// Durum etiketinin boyutu.
enum BadgeSize { small, medium }

/// Durum etiketinin rengini belirten durum.
enum BadgeStatus { success, info, warning, neutral, teal }
