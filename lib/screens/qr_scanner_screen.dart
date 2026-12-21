import 'package:material_ui/material_ui.dart';

import '../data/demo_artworks.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';

/// QR tarama ekranı (dürüstçe etiketlenmiş prototip).
///
/// Gerçek kamera entegrasyonu bu prototipte bulunmamaktadır. Kullanıcı
/// "QR ile eser seç" dediğinde bu ekran açılır ve örnek bir QR tarama
/// deneyimi sunulur. Gerçek cihazdaQR kod okuma sonucu buraya yönlendirilir.
class QrScannerScreen extends StatelessWidget {
  const QrScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('QR ile eser seç'),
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
              'QR kodunu okutun',
              style: AppTheme.styleDisplay,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Kamera erişimi bu prototipte henüz entegre edilmedi. '
              'Aşağıdan örnek bir eser seçebilir veya manuel olarak geçebilirsiniz.',
              style: AppTheme.styleSupporting.copyWith(
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXl),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppColors.softTeal,
                      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                      border: Border.all(color: AppColors.border),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.qr_code,
                      size: 64,
                      color: AppColors.primaryTeal,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceMd),
                  const Text(
                    'Kamera erişimi yok',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceXxl),
            Text(
              'Örnek eserler',
              style: AppTheme.styleScreenTitle,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            ...demoArtworks.map((artwork) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spaceMd),
                child: AppButton(
                  variant: ButtonVariant.outline,
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      '/verification',
                      arguments: artwork,
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              artwork.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.inkNavy,
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              artwork.icon,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.qr_code_scanner, size: 20),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: AppTheme.spaceMd),
            _buildPrototypeNote(),
          ],
        ),
      ),
    );
  }

  Widget _buildPrototypeNote() => Container(
    padding: const EdgeInsets.all(AppTheme.spaceMd),
    decoration: BoxDecoration(
      color: AppColors.softTeal,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
    ),
    child: const Text(
      'Bu sürüm başlangıç prototipidir. Gerçek kamera ile QR tarama '
      'sonraki aşamada eklenecektir.',
      style: TextStyle(
        color: Color(0xFF315A56),
        fontSize: 13,
        height: 1.5,
      ),
    ),
  );
}
