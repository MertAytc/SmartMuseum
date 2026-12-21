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
    final value = await Navigator.push<Work>(
      context,
      MaterialPageRoute(builder: (_) => Camera(lib, t)),
    );
    if (mounted && value != null) await choose(value);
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
      builder: (_) => Dictate(t, lang, current != null && !chat),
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
          refresh();
          if (wasPlaying) resume();
        case 6:
        case 7:
          expanded = true;
          category = i == 6 ? 0 : 2;
          refresh();
          say(current!.data[lang]['categories'][category]);
        default:
          notice(t('Komut tanınmadı', 'Unknown command'));
          if (wasPlaying) resume();
      }
      return;
    }
    if (widget.b) return;
    final matches = lib.works.where(
      (w) => w.matches(result, lang, exact: true),
    );
    if (matches.length == 1 &&
        await confirm(
          t('Aradığın eser bu mu?', 'Is this the artwork you mean?'),
          work: matches.first,
        )) {
      if (mounted) choose(matches.first);
      return;
    }
    if (!mounted) return;
    final next = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t('Başka bir yöntem dene', 'Try another method')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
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

class Camera extends StatefulWidget {
  final Collection lib;
  final Translate t;
  const Camera(this.lib, this.t, {super.key});
  @override
  State<Camera> createState() => _Camera();
}

class _Camera extends State<Camera> {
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
      title: Text(widget.t('Etiketteki QR kodu tara', 'Scan the label QR')),
    ),
    body: MobileScanner(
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
  );
}

class Dictate extends StatefulWidget {
  final Translate t;
  final String lang;
  final bool command;
  const Dictate(this.t, this.lang, this.command, {super.key});
  @override
  State<Dictate> createState() => _Dictate();
}

class _Dictate extends State<Dictate> {
  final stt = SpeechToText();
  final field = TextEditingController();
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
              if (widget.command && manual && field.text.isNotEmpty) {
                Navigator.pop(context, field.text);
              }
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
    field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      listening
          ? '${t("Dinliyorum", "Listening")} · $elapsed s'
          : t('Metni kontrol et', 'Review text'),
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: field, readOnly: listening, maxLines: 3),
          if (info.isNotEmpty) Text(info),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(t('İptal', 'Cancel')),
      ),
      if (listening)
        FilledButton.icon(
          onPressed: () async {
            manual = true;
            await stt.stop();
            end('');
          },
          icon: const Icon(Icons.stop),
          label: Text(t('Bitir', 'Finish')),
        )
      else ...[
        TextButton(onPressed: start, child: Text(t('Tekrar dene', 'Retry'))),
        FilledButton(
          onPressed: () {
            if (field.text.trim().isNotEmpty) {
              Navigator.pop(context, field.text.trim());
            }
          },
          child: Text(t('Onayla', 'Confirm')),
        ),
      ],
    ],
  );
}
