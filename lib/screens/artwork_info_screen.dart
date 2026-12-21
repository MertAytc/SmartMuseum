import 'package:material_ui/material_ui.dart';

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
  bool _audioError = false;
  bool _showLongDescription = false;

  @override
  Widget build(BuildContext context) {
    final description = widget.artwork.descriptionForLevel(widget.level);

    return Scaffold(
      backgroundColor: AppColors.warmBackground,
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
                    label: 'Artwork image',
                  ),
                  const SizedBox(height: AppTheme.spaceMd),
                  Text(
                    widget.artwork.title,
                    style: AppTheme.styleArtworkTitle.copyWith(fontSize: 24),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  if (widget.artwork.artist.isNotEmpty &&
                      widget.artwork.artist != 'Museum content pending')
                    Text(
                      widget.artwork.artist,
                      style: AppTheme.styleArtworkArtist.copyWith(
                        color: AppColors.mutedText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  if (widget.artwork.period.isNotEmpty &&
                      widget.artwork.period != 'Collection record pending')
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
                  'Description (${widget.level})',
                  style: AppTheme.styleSectionTitle,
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
                      'Example content',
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
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                _showLongDescription
                    ? widget.artwork.descriptionLong
                    : description.isNotEmpty
                        ? description
                        : 'Description not available.',
                style: AppTheme.styleBody.copyWith(
                  color: AppColors.inkNavy,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  setState(() => _showLongDescription = !_showLongDescription);
                },
                child: Text(
                  _showLongDescription
                      ? 'Show less'
                      : 'Show more',
                  style: const TextStyle(
                    color: AppColors.primaryTeal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceXl),

            // Sesli anlatım kontrolleri (isteğe bağlı, otomatik başlamaz)
            _buildAudioControls(),
            const SizedBox(height: AppTheme.spaceXl),

            // Soru-cevap bölümü (görsel olarak ayrı)
            _buildQASection(),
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

  Widget _buildAudioControls() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.softTeal,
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
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: AppTheme.spaceXs),
              Text(
                'Audio narration',
                style: AppTheme.styleSectionTitle.copyWith(fontSize: 17),
              ),
              const Spacer(),
              if (_audioError)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmCreamNote,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 16,
                            color: Color(0xFF774A1C),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Audio unavailable',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF774A1C),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _audioError = false;
                          _isPlaying = false;
                        });
                      },
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Try again'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryTeal,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                )
              else if (!_isPlaying)
                TextButton.icon(
                  onPressed: () {
                    // Simülasyon: prototipte ses dosyası yok, 'Dinle' tıklanınca
                    // oynatma durumu gösterilir; gerçek uygulamada burada
                    // ses dosyası oynatılacaktır.
                    setState(() => _isPlaying = true);
                  },
                  icon: const Icon(
                    Icons.play_circle,
                    size: 20,
                    color: AppColors.primaryTeal,
                  ),
                  label: const Text('Listen'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryTeal,
                    padding: EdgeInsets.zero,
                  ),
                ),
              if (!_audioError && _isPlaying)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.pause_circle,
                        size: 32,
                        color: AppColors.primaryTeal,
                      ),
                      onPressed: () => setState(() => _isPlaying = false),
                    ),
                    const SizedBox(width: AppTheme.spaceSm),
                    const Text(
                      'Playing…',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.primaryTeal,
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
              backgroundColor: AppColors.border,
              color: AppColors.primaryTeal,
              minHeight: 4,
              borderRadius: BorderRadius.circular(2),
            ),
        ],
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
              color: AppColors.primaryTeal,
            ),
            const SizedBox(width: AppTheme.spaceXs),
            Text(
              'Ask about this artwork',
              style: AppTheme.styleSectionTitle.copyWith(fontSize: 17),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          'Answers are based only on verified museum records. If no information is available, we will say so.',
          style: AppTheme.styleSupporting.copyWith(
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(height: AppTheme.spaceMd),
        TextField(
          controller: questionController,
          decoration: InputDecoration(
            hintText: 'Type your question',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              borderSide: const BorderSide(color: AppColors.border),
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
                  title: const Text('Answer'),
                  content: const Text(
                    'The museum record does not contain this information.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.send),
            child: const Text('Send'),
          ),
        ),
      ],
    );
  }
}
