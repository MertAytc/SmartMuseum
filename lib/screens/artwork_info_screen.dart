import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../theme/app_colors.dart';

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
    final theme = Theme.of(context);
    final description = widget.artwork.descriptionForLevel(widget.level);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.artwork.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.lightTealCard,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.artwork.icon,
                      style: const TextStyle(fontSize: 56),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.artwork.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.ink,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  if (widget.artwork.artist.isNotEmpty &&
                      widget.artwork.artist != 'Müze içeriği eklenecek')
                    Text(
                      widget.artwork.artist,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  if (widget.artwork.period.isNotEmpty &&
                      widget.artwork.period != 'Koleksiyon kaydı bekleniyor')
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        widget.artwork.period,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Text(
                  'Açıklama (${widget.level})',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.ink,
                  ),
                ),
                const Spacer(),
                if (!widget.artwork.verifiedSource)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warmCreamNote,
                      borderRadius: BorderRadius.circular(6),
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
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.hairline),
              ),
              child: Text(
                description.isNotEmpty ? description : 'Açıklama mevcut değil.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildAudioControls(theme),
            const SizedBox(height: 24),
            _buildMoreInfo(theme),
            const SizedBox(height: 24),
            _buildQASection(theme),
            const SizedBox(height: 24),
            _buildPrototypeNote(),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioControls(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightTealCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.headphones, size: 20, color: AppColors.teal),
              const SizedBox(width: 10),
              Text(
                'Sesli anlatım',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.ink,
                ),
              ),
              const Spacer(),
              if (!_isPlaying)
                TextButton.icon(
                  onPressed: () {
                    setState(() => _isPlaying = true);
                  },
                  icon: const Icon(Icons.play_circle, size: 20),
                  label: const Text('Dinle'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.teal,
                  ),
                ),
              if (_isPlaying)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.pause_circle, size: 32),
                      onPressed: () => setState(() => _isPlaying = false),
                    ),
                    const SizedBox(width: 8),
                    const Text('Oynatılıyor…',
                        style: TextStyle(fontSize: 13, color: AppColors.teal)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isPlaying)
            LinearProgressIndicator(
              value: 0.45,
              backgroundColor: AppColors.hairline,
              color: AppColors.teal,
              minHeight: 4,
            ),
        ],
      ),
    );
  }

  Widget _buildMoreInfo(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          // Daha uzun açıklama varsa buraya geçiş yapılabilir.
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Daha fazla bilgi yakında eklenecek.'),
            ),
          );
        },
        icon: const Icon(Icons.info_outline),
        label: const Text('Daha fazla bilgi'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.secondaryText,
          side: const BorderSide(color: AppColors.hairline),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildQASection(ThemeData theme) {
    final questionController = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.question_answer, size: 20, color: AppColors.teal),
            const SizedBox(width: 10),
            Text(
              'Eser hakkında soru sorun',
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: questionController,
          decoration: InputDecoration(
            hintText: 'Sorunuzu yazın',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.hairline),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              final q = questionController.text.trim();
              if (q.isEmpty) return;
              showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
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
            icon: const Icon(Icons.send),
            label: const Text('Gönder'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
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
