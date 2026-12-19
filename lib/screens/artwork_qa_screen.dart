import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';

/// Soru-cevap ekranı.
///
/// Ziyaretçi eser hakkında metinle soru gönderebilir. Yanıtlar yalnızca
/// doğrulanmış müze eser kaydına dayanır; kaynakta bilgi yoksa dürüstçe
/// "Bu konuda doğrulanmış bilgim yok" denir. Bilgi uydurulmaz.
class ArtworkQAScreen extends StatefulWidget {
  const ArtworkQAScreen({super.key, required this.artwork});

  final Artwork artwork;

  @override
  State<ArtworkQAScreen> createState() => _ArtworkQAScreenState();
}

class _ArtworkQAScreenState extends State<ArtworkQAScreen> {
  final _controller = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Soru sorun'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.spaceLg),
                children: [
                  Text(
                    '${widget.artwork.title} hakkında sorunuzu yazın.',
                    style: AppTheme.styleTitle,
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  Text(
                    'Yanıtlar yalnızca müze tarafından doğrulanmış eser kaydına '
                    'dayanır. Kaynakta bilgi yoksa söyleriz, uydurmuyoruz.',
                    style: AppTheme.styleBodySmall.copyWith(
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXl),
                  TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Sorunuzu buraya yazın',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        borderSide: const BorderSide(color: AppColors.hairline),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    maxLines: 4,
                  ),
                  const SizedBox(height: AppTheme.spaceMd),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      variant: ButtonVariant.primary,
                      onPressed: _isSending ? null : _sendQuestion,
                      child: const Text('Gönder'),
                      icon: _isSending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceLg),
                  _buildAnswerPlaceholder(),
                ],
              ),
            ),
            _buildTranscriptBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.lightTealCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline,
                size: 18,
                color: AppColors.teal,
              ),
              const SizedBox(width: AppTheme.spaceXs),
              Text(
                'Yanıt',
                style: AppTheme.styleTitle.copyWith(fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          const Text(
            'Henüz soru gönderilmedi. '
            'Doğrulanmış içerik yoksa "Bu konuda doğrulanmış bilgim yok" cevabı alacaksınız.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.secondaryText,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranscriptBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceMd,
        vertical: AppTheme.spaceSm,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.mic_none,
            size: 20,
            color: AppColors.secondaryText,
          ),
          const SizedBox(width: AppTheme.spaceXs),
          Text(
            'Sesli soru kullanılabilir olduğunda burada görünür.',
            style: AppTheme.styleBodySmall.copyWith(
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendQuestion() async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    setState(() => _isSending = true);
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      _controller.clear();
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
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }
}
