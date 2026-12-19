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
  bool _isListening = false;
  String? _voiceTranscript;
  String? _voiceError;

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
                    style: AppTheme.styleScreenTitle,
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  Text(
                    'Yanıtlar yalnızca müze tarafından doğrulanmış eser kaydına '
                    'dayanır. Kaynakta bilgi yoksa söyleriz, uydurmuyoruz.',
                    style: AppTheme.styleSupporting.copyWith(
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
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    maxLines: 4,
                  ),
                  const SizedBox(height: AppTheme.spaceMd),
                  _buildVoiceInputSection(),
                  const SizedBox(height: AppTheme.spaceMd),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      variant: ButtonVariant.primary,
                      onPressed: _isSending ? null : _sendQuestion,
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
                      child: const Text('Gönder'),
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
        color: AppColors.softTeal,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline,
                size: 18,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: AppTheme.spaceXs),
              Text(
                'Yanıt',
                style: AppTheme.styleScreenTitle.copyWith(fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          const Text(
            'Henüz soru gönderilmedi. '
            'Doğrulanmış içerik yoksa "Bu konuda doğrulanmış bilgim yok" cevabı alacaksınız.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.mutedText,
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
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.mic_none,
            size: 20,
            color: AppColors.mutedText,
          ),
          const SizedBox(width: AppTheme.spaceXs),
          Text(
            'Sesli soru kullanılabilir olduğunda burada görünür.',
            style: AppTheme.styleSupporting.copyWith(
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.mic,
              size: 20,
              color: AppColors.primaryTeal,
            ),
            const SizedBox(width: AppTheme.spaceXs),
            Text(
              'Sesli soru (isteğe bağlı)',
              style: AppTheme.styleScreenTitle.copyWith(fontSize: 16),
            ),
            const Spacer(),
            if (!_isListening)
              TextButton.icon(
                onPressed: _startListening,
                icon: const Icon(Icons.mic, size: 20, color: AppColors.primaryTeal),
                label: const Text('Konuşmaya başla'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryTeal,
                  padding: EdgeInsets.zero,
                ),
              ),
            if (_isListening)
              TextButton.icon(
                onPressed: _stopListening,
                icon: const Icon(Icons.mic_off, size: 20, color: AppColors.neutral),
                label: const Text('Durdur'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.neutral,
                  padding: EdgeInsets.zero,
                ),
              ),
          ],
        ),
        if (_isListening) ...[
          const SizedBox(height: AppTheme.spaceXs),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            decoration: BoxDecoration(
              color: AppColors.softTeal,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: AppTheme.spaceSm),
                Text(
                  'Konuşuyorunuzu dinliyorum…',
                  style: TextStyle(fontSize: 13, color: AppColors.mutedText),
                ),
              ],
            ),
          ),
        ],
        if (_voiceError != null) ...[
          const SizedBox(height: AppTheme.spaceXs),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            decoration: BoxDecoration(
              color: AppColors.warmCreamNote,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 18,
                  color: Color(0xFF774A1C),
                ),
                const SizedBox(width: AppTheme.spaceXs),
                Expanded(
                  child: Text(
                    _voiceError!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF774A1C),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_voiceTranscript != null && _voiceTranscript!.isNotEmpty) ...[
          const SizedBox(height: AppTheme.spaceXs),
          Container(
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
                      Icons.transcribe,
                      size: 16,
                      color: AppColors.primaryTeal,
                    ),
                    const SizedBox(width: AppTheme.spaceXs),
                    Text(
                      'Tanınan konuşma',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceXs),
                Text(
                  _voiceTranscript!,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _acceptTranscript,
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Onayla ve gönder'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryTeal,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _rejectTranscript,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Tekrar dinle'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.mutedText,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _startListening() async {
    setState(() {
      _isListening = true;
      _voiceError = null;
      _voiceTranscript = null;
    });
    try {
      // Gerçek uygulamada burada speech_to_text paketiyle mikrofon dinlenir.
      // Prototipte kullanıcı mikrofon düğmesine bastığında bu durum gösterilir;
      // gerçek ASR entegrasyonu sonraki aşamadır.
      await Future<void>.delayed(const Duration(seconds: 3));
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _voiceTranscript = 'Bu eser hakkında daha fazla bilgi alabilir miyim?';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isListening = false;
        _voiceError = 'Ses tanınamadı. Lütfen metinle yazabilirsiniz.';
      });
    }
  }

  Future<void> _stopListening() async {
    setState(() {
      _isListening = false;
    });
  }

  void _acceptTranscript() {
    if (_voiceTranscript == null) return;
    _controller.text = _voiceTranscript!;
    setState(() {
      _voiceTranscript = null;
    });
  }

  void _rejectTranscript() {
    setState(() {
      _voiceTranscript = null;
    });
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
