import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/artwork_placeholder.dart';

/// Eser detay bilgisi ekranı.
///
/// Seçilen ayrıntı seviyesine göre açıklamayı gösterir. Sesli anlatım
/// kullanıcı isteği üzerine başlatılır; otomatik başlamaz. Doğrulanmış
/// içerik yoksa dürüstçe bildirilir.
class ArtworkInfoScreen extends StatefulWidget {
  const ArtworkInfoScreen({
    super.key,
    required this.artwork,
    required this.level,
  });

  final Artwork artwork;
  final String level;

  @override
  State<ArtworkInfoScreen> createState() => _ArtworkInfoScreenState();
}

class _ArtworkInfoScreenState extends State<ArtworkInfoScreen> {
  bool _isPlaying = false;

  @override
  Widget build(BuildContext context) {
    final description = widget.artwork.descriptionForLevel(widget.level);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(widget.artwork.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          children: [
            // Görsel ve başlık bölümü (dengeli)
            Center(
              child: Column(
                children: [
                  ArtworkPlaceholder(
                    size: 120,
                    emoji: widget.artwork.icon,
                    label: 'Örnek görsel',
                  ),
                  const SizedBox(height: AppTheme.spaceMd),
                  Text(
                    widget.artwork.title,
                    style: AppTheme.styleHeadline.copyWith(fontSize: 24),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  if (widget.artwork.artist.isNotEmpty &&
                      widget.artwork.artist != 'Müze içeriği eklenecek')
                    Text(
                      widget.artwork.artist,
                      style: AppTheme.styleBodySmall.copyWith(
                        color: AppColors.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  if (widget.artwork.period.isNotEmpty &&
                      widget.artwork.period != 'Koleksiyon kaydı bekleniyor')
                    Padding(
                      padding: const EdgeInsets.only(top: AppTheme.spaceXs),
                      child: Text(
                        widget.artwork.period,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedText,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceXl),

            // Açıklama başlığı ve örnek içerik etiketi
            Row(
              children: [
                Text(
                  'Açıklama (${widget.level})',
                  style: AppTheme.styleTitle,
                ),
                const Spacer(),
                if (!widget.artwork.verifiedSource)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warmCreamNote,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: const Text(
                      'Örnek içerik',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF774A1C),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSm),

            // Metin bloğu: geniş, rahat okunabilir satır aralığı
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: AppColors.hairline),
              ),
              child: Text(
                description.isNotEmpty ? description : 'Açıklama mevcut değil.',
                style: AppTheme.styleBody.copyWith(
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceXl),

            // Sesli anlatım kontrolleri (isteğe bağlı, otomatik başlamaz)
            _buildAudioControls(),
            const SizedBox(height: AppTheme.spaceXl),

            // Daha fazla bilgi
            _buildMoreInfo(),
            const SizedBox(height: AppTheme.spaceXl),

            // Soru-cevap bölümü (görsel olarak ayrı)
            _buildQASection(),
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

  Widget _buildAudioControls() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.lightTealCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.headphones,
                size: 20,
                color: AppColors.teal,
              ),
              const SizedBox(width: AppTheme.spaceXs),
              Text(
                'Sesli anlatım',
                style: AppTheme.styleTitle.copyWith(fontSize: 17),
              ),
              const Spacer(),
              if (!_isPlaying)
                TextButton.icon(
                  onPressed: () {
                    setState(() => _isPlaying = true);
                  },
                  icon: const Icon(
                    Icons.play_circle,
                    size: 20,
                    color: AppColors.teal,
                  ),
                  label: const Text('Dinle'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.teal,
                    padding: EdgeInsets.zero,
                  ),
                ),
              if (_isPlaying)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.pause_circle,
                        size: 32,
                        color: AppColors.teal,
                      ),
                      onPressed: () => setState(() => _isPlaying = false),
                    ),
                    const SizedBox(width: AppTheme.spaceSm),
                    const Text(
                      'Oynatılıyor…',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.teal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          if (_isPlaying)
            LinearProgressIndicator(
              value: 0.45,
              backgroundColor: AppColors.hairline,
              color: AppColors.teal,
              minHeight: 4,
              borderRadius: BorderRadius.circular(2),
            ),
        ],
      ),
    );
  }

  Widget _buildMoreInfo() {
    return SizedBox(
      width: double.infinity,
      child: AppButton(
        variant: ButtonVariant.outline,
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Daha fazla bilgi yakında eklenecek.'),
            ),
          );
        },
        child: const Text('Daha fazla bilgi'),
        icon: const Icon(Icons.info_outline),
      ),
    );
  }

  Widget _buildQASection() {
    final questionController = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.question_answer,
              size: 20,
              color: AppColors.teal,
            ),
            const SizedBox(width: AppTheme.spaceXs),
            Text(
              'Eser hakkında soru sorun',
              style: AppTheme.styleTitle.copyWith(fontSize: 17),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          'Yanıtlar yalnızca müze tarafından doğrulanmış eser kaydına dayanır. '
          'Kaynakta bilgi yoksa söyleriz, uydurmuyoruz.',
          style: AppTheme.styleBodySmall.copyWith(
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(height: AppTheme.spaceMd),
        TextField(
          controller: questionController,
          decoration: InputDecoration(
            hintText: 'Sorunuzu yazın',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              borderSide: const BorderSide(color: AppColors.hairline),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          maxLines: 2,
        ),
        const SizedBox(height: AppTheme.spaceMd),
        SizedBox(
          width: double.infinity,
          child: AppButton(
            variant: ButtonVariant.primary,
            onPressed: () {
              final q = questionController.text.trim();
              if (q.isEmpty) return;
              showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  title: const Text('Yanıt'),
                  content: const Text(
                    'Bu konuda doğrulanmış bilgim yok. '
                    'Yanıtlar yalnızca müze tarafından doğrulanmış eser kaydına dayanır.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Tamam'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Gönder'),
            icon: const Icon(Icons.send),
          ),
        ),
      ],
    );
  }
}
