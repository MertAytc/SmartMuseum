import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../theme/app_colors.dart';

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
    final theme = Theme.of(context);
    return Scaffold(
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
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    '${widget.artwork.title} hakkında sorunuzu yazın.',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Yanıtlar yalnızca müze tarafından doğrulanmış eser kaydına '
                    'dayanır. Kaynakta bilgi yoksa söyleriz, uydurmuyoruz.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Sorunuzu buraya yazın',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.hairline),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSending ? null : _sendQuestion,
                      icon: _isSending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                      label: const Text('Gönder'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildAnswerPlaceholder(),
                ],
              ),
            ),
            _buildTranscriptBar(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerPlaceholder() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.lightTealCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.hairline),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.teal),
            const SizedBox(width: 8),
            Text(
              'Yanıt',
              style: themeTextStyle(context).titleMedium?.copyWith(
                color: AppColors.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'Henüz soru gönderilmedi. '
          'Doğrulanmış içerik yoksa "Bu konuda doğrulanmış bilgim yok" cevabı alacaksınız.',
          style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
        ),
      ],
    ),
  );

  TextTheme themeTextStyle(BuildContext context) => Theme.of(context).textTheme;

  Widget _buildTranscriptBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          const Icon(Icons.mic_none, size: 20, color: AppColors.secondaryText),
          const SizedBox(width: 10),
          Text(
            'Sesli soru kullanılabilir olduğunda burada görünür.',
            style: theme.textTheme.bodyMedium?.copyWith(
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
      // Gerçek yanıt motoru yok: doğrulanmış içerik varsayılan olarak yok.
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      _controller.clear();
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
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }
}
