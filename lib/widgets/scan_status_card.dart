import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';

/// Beacon tarama durumu kartı.
///
/// Gradient arka plan, açık durum metni ve belirgin bir eylem butonu
/// içerir. Tüm durum metni teknik kod içermez.
class ScanStatusCard extends StatelessWidget {
  const ScanStatusCard({
    super.key,
    required this.isScanning,
    required this.onPressed,
    this.message,
  });

  final bool isScanning;
  final VoidCallback onPressed;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.deepTeal, AppColors.primaryTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(red: 1, green: 1, blue: 1, alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                alignment: Alignment.center,
                child: Icon(
                  isScanning ? Icons.bluetooth_searching : Icons.radar,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Expanded(
                child: Text(
                  isScanning ? 'Yakındaki eserleri arıyor' : 'Yakınındaki eserleri bul',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            isScanning
                ? 'Telefon çevredeki beacon cihazlarını tarıyor.'
                : 'Eser yanındaki beacon’ı taramayı başlat.',
            style: const TextStyle(
              color: Color(0xFFD8E8E6),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: AppTheme.spaceMd),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceSm),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(red: 1, green: 1, blue: 1, alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Text(
                message!,
                style: const TextStyle(
                  color: Color(0xFFFFE5B4),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppTheme.spaceLg),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              onPressed: onPressed,
              variant: ButtonVariant.secondary,
              fullWidth: true,
              icon: Icon(
                isScanning ? Icons.stop_circle_outlined : Icons.radar,
                color: AppColors.deepTeal,
              ),
              child: Text(
                isScanning ? 'Taramayı durdur' : 'Beacon tara',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                ).copyWith(color: AppColors.deepTeal),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
