part of '../main.dart';

class Speaker {
  FlutterTts? engine;
  String text = '';
  int index = 0, epoch = 0;
  bool playing = false, answer = false;
  VoidCallback? changed;
  Future<void> pause() async {
    epoch++;
    playing = false;
    changed?.call();
    await engine?.stop();
  }

  Future<void> stop() {
    text = '';
    index = 0;
    return pause();
  }

  Future<void> play(String lang, double rate, VoidCallback failed) async {
    final token = ++epoch;
    playing = true;
    changed?.call();
    try {
      final tts = engine ??= FlutterTts();
      await tts.stop();
      final locale = lang == 'tr' ? 'tr-TR' : 'en-US';
      if (await tts.isLanguageAvailable(locale) != true) {
        throw StateError('voice');
      }
      await tts.setLanguage(locale);
      await tts.setSpeechRate(rate);
      await tts.awaitSpeakCompletion(true);
      final parts = text.split(RegExp(r'(?<=[.!?])\s+'));
      while (token == epoch && index < parts.length) {
        final result = await tts.speak(parts[index]);
        if (token != epoch) return;
        if (result != 1) throw StateError('speech');
        index++;
      }
      if (token == epoch) await stop();
    } catch (_) {
      if (token == epoch) {
        text = '';
        playing = false;
        changed?.call();
        failed();
      }
    }
  }
}

extension _Input on _Visit {
  Future<void> qr() async {
    final value = await Navigator.push<Object>(
      context,
      MaterialPageRoute(builder: (_) => _CameraPage(lib, t, app)),
    );
    if (!mounted) return;
    if (value is Work) await choose(value);
    if (value == 'list' && mounted) {
      if (current != null) await choose(null);
      if (mounted && current == null) {
        browsing = true;
        refresh();
      }
    }
  }

  Future<void> resume() => voice.play(
    lang,
    rate,
    () => notice(
      t('Bu dilde ses kullanılamıyor.', 'Voice unavailable for this language.'),
    ),
  );
  void say(String text, {bool answer = false}) {
    voice.text = text;
    voice.answer = answer;
    voice.index = 0;
    resume();
  }

  Future<void> microphone() async {
    final wasPlaying = voice.playing;
    if (wasPlaying) await voice.pause();
    if (!mounted) return;
    final result = await showDialog<String>(
      context: context,
      builder: (_) => Dictate(t, lang, current != null && !chat, chat),
    );
    if (!mounted) return;
    if (result == null) {
      if (wasPlaying) resume();
      return;
    }
    if (chat) {
      question.text = result;
      return;
    }
    if (current != null) {
      final cmd = norm(result);
      final i = commands.indexOf(cmd);
      switch (i) {
        case 0:
          say(current!.data[lang]['summary']);
        case 1:
          voice.pause();
        case 2:
          if (voice.text.isNotEmpty) resume();
        case 3:
          voice.stop();
        case 4:
        case 5:
          expanded = i == 4;
          detailLevel = expanded ? 2 : 0;
          refresh();
          if (wasPlaying) resume();
        case 6:
        case 7:
          expanded = true;
          detailLevel = 2;
          category = i == 6 ? 0 : 2;
          refresh();
          say(current!.data[lang]['categories'][category]);
        default:
          notice(t('Komut tanınmadı', 'Unknown command'));
          if (wasPlaying) resume();
      }
      return;
    }

    final matches = lib.works.where(
      (w) => w.matches(result, lang, exact: true),
    );
    if (matches.length == 1) {
      await reviewArtwork(matches.first);
      return;
    }
    if (!mounted) return;
    final next = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t('Başka bir yöntem dene', 'Try another method')),
        actions: [
          TextButton(
            onPressed: () {
              browsing = true;
              refresh();
              Navigator.pop(c);
            },
            child: Text(t('Liste', 'List')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, 1),
            child: Text(t('QR Tara', 'Scan QR')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, 2),
            child: Text(t('Tekrar dene', 'Try again')),
          ),
        ],
      ),
    );
    if (mounted && next != null) {
      if (next == 1) {
        qr();
      } else {
        microphone();
      }
    }
  }

  List<String> get commands => lang == 'tr'
      ? [
          'açıklamayı oku',
          'duraklat',
          'devam et',
          'durdur',
          'daha fazla',
          'daha az',
          'sanatçıyı anlat',
          'tarihsel arka planı oku',
        ]
      : [
          'read the description',
          'pause',
          'continue',
          'stop',
          'learn more',
          'show less',
          'tell me about the artist',
          'read the historical background',
        ];
}

class _CameraPage extends StatefulWidget {
  final Collection lib;
  final Translate t;
  final _App app;
  const _CameraPage(this.lib, this.t, this.app);
  @override
  State<_CameraPage> createState() => _Camera();
}

class _Camera extends State<_CameraPage> {
  final controller = MobileScannerController(
    formats: [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.normal,
  );
  bool locked = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void detect(BarcodeCapture c) async {
    if (locked || !mounted) return;
    locked = true;
    final w = widget.lib.qr(c.barcodes.firstOrNull?.rawValue);
    if (w != null) {
      Navigator.pop(context, w);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(widget.t('Geçersiz eser kodu', 'Unknown artwork code')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(widget.t('Tekrar dene', 'Retry')),
          ),
        ],
      ),
    );
    locked = false;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const _MuseumBrand(),
      actions: [_languageMenu(widget.app)],
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          heading(widget.t('QR kodu tara', 'Scan QR code')),
          gap,
          Text(
            widget.t(
              'Kamerayı eserin yanındaki QR koda doğrult.',
              'Point your camera at the artwork’s QR code.',
            ),
          ),
          gap,
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MobileScanner(
                    controller: controller,
                    onDetect: detect,
                    errorBuilder: (_, _) => Center(
                      child: TextButton(
                        onPressed: openAppSettings,
                        child: Text(
                          widget.t(
                            'Kamera açılamadı. İzinleri kontrol et.',
                            'Camera unavailable. Check permissions.',
                          ),
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: Center(
                      child: FractionallySizedBox(
                        widthFactor: .68,
                        heightFactor: .68,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 3),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          gap,
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (_, state, child) => Text(
              state.isRunning
                  ? widget.t('Kamera açık', 'Camera is active')
                  : widget.t('Kamera hazır değil', 'Camera not ready'),
              textAlign: TextAlign.center,
            ),
          ),
          gap,
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context, 'list'),
            icon: const Icon(Icons.list),
            label: Text(widget.t('Listeden seç', 'Select from list')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.t('İptal', 'Cancel')),
          ),
        ],
      ),
    ),
  );
}

class Dictate extends StatefulWidget {
  final Translate t;
  final String lang;
  final bool command;
  final bool question;
  const Dictate(this.t, this.lang, this.command, this.question, {super.key});
  @override
  State<Dictate> createState() => _Dictate();
}

class _Dictate extends State<Dictate> {
  final stt = SpeechToText();
  final field = TextEditingController();
  final editFocus = FocusNode();
  bool listening = true, manual = false;
  String info = '';
  Timer? ticker;
  int elapsed = 0;
  Translate get t => widget.t;
  @override
  void initState() {
    super.initState();
    start();
  }

  void end(String message) {
    if (!mounted) return;
    ticker?.cancel();
    setState(() {
      listening = false;
      info = message;
    });
  }

  Future<void> start() async {
    setState(() {
      elapsed = 0;
      manual = false;
      info = '';
      listening = true;
      field.clear();
    });
    final error = t(
      'Mikrofon veya dil kullanılamıyor. Ayarları kontrol et.',
      'Microphone or language unavailable. Check settings.',
    );
    try {
      if (!await stt.initialize()) {
        end(error);
        return;
      }
      // SpeechToText reuses one platform session across dialog instances.
      if (!mounted || !listening) return;
      stt.errorListener = (_) => end(error);
      stt.statusListener = (s) {
        if (s == 'done' && !manual && listening) {
          end(t('Cihaz dinlemeyi sonlandırdı.', 'Device ended recognition.'));
        }
      };
      ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => elapsed++);
      });
      await stt.listen(
        onResult: (r) {
          if (mounted) {
            field.text = r.recognizedWords;
            if (r.finalResult) {
              end(
                manual
                    ? ''
                    : t(
                        'Cihaz dinlemeyi sonlandırdı.',
                        'Device ended recognition.',
                      ),
              );
            }
          }
        },
        listenOptions: SpeechListenOptions(
          localeId: widget.lang == 'tr' ? 'tr_TR' : 'en_US',
          listenFor: const Duration(seconds: 60),
          pauseFor: const Duration(seconds: 55),
        ),
      );
    } catch (_) {
      end(error);
    }
  }

  @override
  void dispose() {
    ticker?.cancel();
    stt.errorListener = null;
    stt.statusListener = null;
    stt.cancel();
    editFocus.dispose();
    field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    child: Scaffold(
      appBar: AppBar(title: const _MuseumBrand()),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            heading(
              widget.command
                  ? t('Sesli komut', 'Voice command')
                  : widget.question
                  ? t('Sorunu söyle', 'Ask your question')
                  : t('Eser adını söyle', 'Speak your request'),
            ),
            gap,
            Text(
              widget.command
                  ? t('Örneğin “açıklamayı oku”', 'Try “read the description”')
                  : widget.question
                  ? t('Eser hakkında bir soru sor.', 'Ask about the artwork.')
                  : t('Eserin adını söyle.', 'Say the title of the artwork.'),
            ),
            gap,
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: museumAccent(context).withValues(alpha: .1),
                ),
                child: IconButton.filled(
                  tooltip: listening
                      ? t('Dinlemeyi bitir', 'Stop listening')
                      : t('Tekrar dene', 'Try again'),
                  padding: const EdgeInsets.all(24),
                  iconSize: 48,
                  onPressed: listening
                      ? () async {
                          manual = true;
                          await stt.stop();
                          end('');
                        }
                      : start,
                  icon: Icon(listening ? Icons.mic : Icons.replay),
                ),
              ),
            ),
            gap,
            Center(
              child: Text(
                listening
                    ? t('Dinliyorum…', 'Listening…')
                    : t('Metni kontrol et', 'Review text'),
              ),
            ),
            if (listening)
              Center(child: Text(t('Bitirmek için dokun', 'Tap to stop'))),
            gap,
            TextField(
              controller: field,
              focusNode: editFocus,
              readOnly: listening,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: t('Algılanan metin', 'Recognized request'),
                suffixIcon: listening
                    ? null
                    : IconButton(
                        tooltip: t('Düzenle', 'Edit'),
                        onPressed: editFocus.requestFocus,
                        icon: const Icon(Icons.edit_outlined),
                      ),
              ),
            ),
            if (info.isNotEmpty) Text(info),
            gap,
            ValueListenableBuilder(
              valueListenable: field,
              builder: (_, value, child) => FilledButton(
                onPressed: listening || value.text.trim().isEmpty
                    ? null
                    : () => Navigator.pop(context, value.text.trim()),
                child: Text(t('Onayla', 'Confirm')),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('İptal', 'Cancel')),
            ),
          ],
        ),
      ),
    ),
  );
}
