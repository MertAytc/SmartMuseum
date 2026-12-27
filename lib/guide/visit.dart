part of '../main.dart';

class _VisitScreen extends StatefulWidget {
  final bool b;
  final _App app;
  const _VisitScreen(this.b, this.app);
  @override
  State<_VisitScreen> createState() => _Visit();
}

class _Visit extends State<_VisitScreen> with WidgetsBindingObserver {
  _App get app => widget.app;
  String get lang => app.lang;
  Translate get t => app.t;
  String get key => widget.b ? 'B' : 'A';
  Collection get lib => app.library;
  late final signals = Signals(lib.config);
  final chatScroll = ScrollController();
  final clock = time.clock.stopwatch()..start();
  int get now => clock.elapsedMilliseconds;
  late final radio = RadioSession(
    lib,
    (s) {
      if (mounted) {
        if (s != RadioStatus.on) reset();
        setState(() => status = s);
      }
    },
    (id, r) {
      if (paused || scenario != 0 || background || r >= 0 || r < -127) return;
      final ms = now;
      if (demo) samples.putIfAbsent(id, _SignalHistory.new).add(r, ms);
      signals.add(id, r, ms);
    },
  );
  final samples = <String, _SignalHistory>{};
  bool debugging = false;
  late bool autoOpen = app.prefs.getBool('autoOpen') ?? false;
  static const manual = 4;
  late final powers = {
    for (final device in lib.config['devices'])
      device['artworkId'] as String: -85,
  };

  void openManual() {
    if (scenario != manual || paused) scan(sim: manual);
    setState(() => debugging = true);
  }

  RadioStatus status = RadioStatus.starting;
  Timer? timer, pilotTimer;
  PilotTrial? pilot;
  List<String> nearby = [];
  bool collapsed = false,
      paused = false,
      expanded = false,
      chat = false,
      busy = false,
      rejected = false;
  int until = 0, scenario = 0, session = 0;
  Work? current;
  int detailLevel = 0;
  int? category;
  final search = TextEditingController(), question = TextEditingController();
  final messages = <Map<String, String>>[];
  late double scale = app.prefs.getDouble('size$key') ?? 1,
      rate = app.prefs.getDouble('speed$key') ?? .5;
  final voice = Speaker();
  String? previousLanguage;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Localizations.localeOf(context);
    if (previousLanguage != null && previousLanguage != lang) {
      voice.stop();
      session++;
      messages.clear();
      question.clear();
      busy = false;
    }
    previousLanguage = lang;
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    voice.changed = refresh;
    if (widget.b) {
      radio.start();
      timer = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
    }
  }

  void tick() {
    if (paused) return;
    if (debugging) refresh();
    if (scenario != 0) {
      final ms = now;
      void emit(String id, int power) {
        samples.putIfAbsent(id, _SignalHistory.new).add(power, ms);
        signals.add(id, power, ms);
      }

      if (scenario == manual) {
        powers.forEach(emit);
      } else if (scenario == 1 || scenario == 2) {
        emit(lib.beaconWorks[1].id, -54);
        if (scenario == 2) emit(lib.beaconWorks[0].id, -56);
      }
    }
    final ranked = signals.candidates(now);
    final canOpen =
        pilot == null &&
        autoOpen &&
        !debugging &&
        !switching &&
        !background &&
        voice.text.isEmpty &&
        !voice.playing &&
        !chat &&
        !busy &&
        (!browsing || current != null) &&
        ModalRoute.of(context)?.isCurrent == true;
    final next = canOpen && ranked.length == 1 && ranked.single != current?.id
        ? ranked.single
        : null;
    final live = signals.rank(now, mature: false);
    final stable = signals.stableLeader(
      canOpen &&
              current != null &&
              live.length == 1 &&
              live.single != current?.id
          ? live.single
          : null,
    );
    if (next != null &&
        live.length == 1 &&
        live.single == next &&
        (current == null || stable)) {
      choose(lib.works.firstWhere((w) => w.id == next));
      return;
    }
    final ids = ranked.where((id) => id != current?.id).toList();
    if (current != null &&
        ranked.contains(current?.id) &&
        selectedGroup != null &&
        setEquals(selectedGroup, ranked.toSet())) {
      ids.clear();
    }
    final trial = pilot;
    if (trial != null &&
        !browsing &&
        !chat &&
        ModalRoute.of(context)?.isCurrent == true) {
      trial.observe(now - trial.started, ids);
    }
    if (!listEquals(ids, nearby)) {
      if (ids.length == 1) {
        until = now + 5000;
        collapsed = false;
      }
      nearby = ids;
      refresh();
    }
    if (ids.length > 1 && collapsed && current == null) {
      collapsed = false;
      refresh();
    }
    if (ids.length == 1 && !collapsed && now >= until) {
      collapsed = true;
      refresh();
    }
  }

  void reset() {
    samples.clear();
    signals.clear();
    selectedGroup = null;
    nearby = [];
    collapsed = false;
    rejected = false;
  }

  Future<void> scan({int sim = 0, bool pause = false}) async {
    reset();
    scenario = sim;
    paused = pause;
    status = pause
        ? RadioStatus.paused
        : sim > 0
        ? RadioStatus.simulation
        : RadioStatus.starting;
    refresh();
    await radio.stop();
    if (mounted && !paused && scenario == 0) await radio.start();
  }

  bool background = false;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      finishPilot(cancelled: true);
      background = true;
      voice.pause();
      if (widget.b) {
        reset();
        radio.stop();
        timer?.cancel();
        timer = null;
      }
    }
    if (state == AppLifecycleState.resumed && background) {
      background = false;
      if (widget.b) {
        timer = Timer.periodic(
          const Duration(milliseconds: 250),
          (_) => tick(),
        );
        if (!paused) scan(sim: scenario);
      }
    }
  }

  @override
  void dispose() {
    finishPilot(cancelled: true);
    pilotTimer?.cancel();
    chatScroll.dispose();
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    if (widget.b) radio.stop();
    voice.changed = null;
    voice.stop();
    question.dispose();
    search.dispose();
    super.dispose();
  }

  void notice(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<bool> confirm(String title, {Work? work}) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: work == null
              ? null
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      picture(
                        work,
                        height: 160,
                        width: null,
                        fit: BoxFit.contain,
                      ),
                      Text(work.title(lang)),
                    ],
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(
                work == null ? t('Burada kal', 'Stay here') : t('Hayır', 'No'),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(
                work == null
                    ? t('Durdur ve geç', 'Stop & switch')
                    : t('Evet', 'Yes'),
              ),
            ),
          ],
        ),
      ) ??
      false;
  bool switching = false;
  Future<void> choose(Work? work) async {
    if (switching || work == current) return;
    switching = true;
    try {
      if (voice.playing &&
          !await confirm(
            t(
              'Anlatımı durdurup devam etmek ister misin?',
              'Stop narration and continue?',
            ),
          )) {
        return;
      }
      if (!mounted) return;
      session++;
      voice.stop();
      messages.clear();
      question.clear();
      busy = false;
      current = work;
      final trial = pilot;
      if (work != null && trial != null && trial.task == 'access') {
        if (work.id == trial.target) {
          finishPilot(opened: true);
        } else {
          trial.wrong++;
        }
      }
      selectedGroup = null;
      detailLevel = 0;
      expanded = false;
      chat = false;
      rejected = false;
      category = null;
      search.clear();
      if (widget.b) tick();
      refresh();
    } finally {
      switching = false;
    }
  }

  void back() {
    if (chat) {
      if (voice.answer) voice.stop();
      chat = false;
      refresh();
    } else if (current != null) {
      if (widget.b) signals.reject([current!.id], now);
      choose(null);
    } else if (browsing) {
      setState(() {
        browsing = false;
        search.clear();
      });
    } else {
      Navigator.pop(context);
    }
  }

  Set<String>? selectedGroup;
  Future<void> selectNearby(Work work) async {
    final group = signals.candidates(now).toSet();
    await choose(work);
    if (!mounted || current != work) return;
    selectedGroup = group;
    signals.stableLeader(null);
    tick();
    refresh();
  }

  Future<void> reviewArtwork(Work work) async {
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => _ArtworkReview(work, t, app)),
    );
    if (mounted && confirmed == true) await choose(work);
  }

  Widget tile(Work w, {bool fromSuggestion = false}) => Card(
    color: museumPanel(context),
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => fromSuggestion ? selectNearby(w) : choose(w),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            picture(
              w,
              height: fromSuggestion ? 64 : 96,
              width: fromSuggestion ? 52 : 80,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (lib.ordered(lang).indexOf(w) + 1).toString().padLeft(
                      2,
                      '0',
                    ),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: museumAccent(context),
                      letterSpacing: 2,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  heading(w.title(lang), fromSuggestion ? 17 : 20),
                  const SizedBox(height: 4),
                  Text(w.artist, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: museumAccent(context),
              size: 16,
            ),
          ],
        ),
      ),
    ),
  );
  bool browsing = false;

  Widget catalog() {
    final found = lib.ordered(lang).where((w) => w.matches(search.text, lang));
    return ListView(
      key: ValueKey(browsing),
      padding: const EdgeInsets.all(20),
      children: [
        if (!browsing) ...[
          heading(t('Eser seç', 'Choose an artwork'), 32),
          gap,
          Text(
            t('Nasıl keşfetmek istersin?', 'How would you like to explore?'),
          ),
          gap,
          const _Exhibit('assets/met-436535.jpg', landscape: true),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: qr,
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(t('QR kodu tara', 'Scan QR code')),
          ),
          gap,
          OutlinedButton.icon(
            onPressed: microphone,
            icon: const Icon(Icons.mic_none),
            label: Text(t('Bas ve konuş', 'Press to speak')),
          ),
          gap,
          OutlinedButton.icon(
            onPressed: () => setState(() => browsing = true),
            icon: const Icon(Icons.format_list_bulleted),
            label: Text(t('Listeden seç', 'Select from list')),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, color: museumAccent(context), size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  t(
                    'Mikrofon yalnızca dokunduğunda açılır.',
                    'The microphone starts only when you tap.',
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ] else ...[
          heading(t('Koleksiyon', 'Collection'), 28),
          Text(t('${found.length} eser', '${found.length} artworks')),
          gap,
          TextField(
            controller: search,
            onChanged: (_) => refresh(),
            decoration: InputDecoration(
              hintText: t('Eser veya sanatçı ara', 'Search artwork or artist'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: search.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        search.clear();
                        refresh();
                      },
                      icon: const Icon(Icons.clear),
                      tooltip: t('Temizle', 'Clear'),
                    ),
            ),
          ),
          gap,
          if (found.isEmpty)
            Text(
              t(
                'Eser bulunamadı. Aramayı temizleyin.',
                'No matches. Clear the search.',
              ),
            ),
          ...found.map(tile),
        ],
      ],
    );
  }

  String get scanMessage => switch (status) {
    RadioStatus.on => t(
      'Bluetooth açık · Eserler taranıyor',
      'Bluetooth on · Scanning',
    ),
    RadioStatus.paused => t('Tarama duraklatıldı', 'Scanning paused'),
    RadioStatus.off => t(
      'Bluetooth’u açıp tekrar dene',
      'Turn Bluetooth on and retry',
    ),
    RadioStatus.denied => t(
      'Yakındaki cihazlar ve hassas konum izinlerini kontrol et',
      'Check Nearby devices and precise location permissions',
    ),
    RadioStatus.missing => t(
      'Beacon kimlikleri henüz tanımlanmadı. QR ile devam edebilirsin.',
      'Beacon IDs not configured yet. You can use QR.',
    ),
    RadioStatus.failed => t('Tarama başlatılamadı', 'Scanning failed'),
    RadioStatus.starting => t(
      'Bluetooth kontrol ediliyor',
      'Checking Bluetooth',
    ),
    RadioStatus.simulation => t(
      'Simülasyon · Fiziksel sinyal yok',
      'Simulation · No physical signals',
    ),
  };
  Widget radar() {
    final msg = scanMessage;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        heading(t('Yakındaki eserler', 'Nearby artworks'), 30), gap,
        const _Exhibit('assets/met-435809.jpg', landscape: true),
        const SizedBox(height: 24),
        Semantics(
          liveRegion: true,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: museumAccent(context).withValues(alpha: .12),
                child: Icon(
                  paused ? Icons.pause : Icons.sensors,
                  color: museumAccent(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  msg,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        gap,
        if (status == RadioStatus.starting && !showDevelopmentControls)
          const LinearProgressIndicator(),
        if (status == RadioStatus.on || scenario > 0)
          Text(
            t(
              'Bir eserin yanında 3 saniye bekle. Birden fazla eşleşme varsa listeden seç.',
              'Stay near a work for 3 seconds. If several match, choose from the list.',
            ),
            style: const TextStyle(height: 1.5),
          ),
        if ([RadioStatus.denied, RadioStatus.off].contains(status))
          TextButton(
            onPressed: openAppSettings,
            child: Text(t('Ayarları aç', 'Open settings')),
          ),
        if (![
          RadioStatus.on,
          RadioStatus.starting,
          RadioStatus.paused,
        ].contains(status))
          OutlinedButton(
            onPressed: () => scan(),
            child: Text(t('Gerçek taramayı dene', 'Retry live scan')),
          ),
        // Geliştirme ve sinyal simülasyonu kontrolleri geçici olarak gizli.
        if (demo && showDevelopmentControls) ...[
          gap,
          const Divider(),
          Text(
            t(
              'Geliştirme • Sinyal simülasyonu',
              'Development • Signal simulation',
            ),
          ),
          Wrap(
            spacing: 6,
            children: [
              for (int i = 1; i <= 3; i++)
                ChoiceChip(
                  label: Text(
                    [
                      t('Tek eser', 'Single'),
                      t('İki aday', 'Two candidates'),
                      t('Uzaklaş', 'Leave'),
                    ][i - 1],
                  ),
                  selected: scenario == i,
                  onSelected: (_) => scan(sim: i),
                ),
              ActionChip(
                label: Text(t('Sinyalleri ayarla', 'Adjust signals')),
                onPressed: openManual,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget suggestion() {
    final works = nearby
        .map((id) => lib.works.firstWhere((w) => w.id == id))
        .toList();
    if (collapsed) {
      return FilledButton.icon(
        onPressed: () {
          collapsed = false;
          until = now + 5000;
          refresh();
        },
        icon: const Icon(Icons.sensors),
        label: Text('${works.length} ${t("öneri", "nearby")}'),
      );
    }
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .42,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              if (works.length == 1) ...[
                Row(
                  children: [
                    picture(works.first, height: 70, width: 60),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          heading(works.first.title(lang), 20),
                          Text(
                            t(
                              'Bu eserle ilgileniyor musun?',
                              'Interested in this artwork?',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                FilledButton(
                  onPressed: () => selectNearby(works.first),
                  child: Text(t('Evet, aç', 'Yes, open')),
                ),
              ] else ...[
                Text(
                  t('Yakındaki eserlerden seç', 'Choose a nearby work'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                ...works.map((w) => tile(w, fromSuggestion: true)),
              ],
              TextButton(
                onPressed: () {
                  signals.reject(nearby, now);
                  rejected = true;
                  tick();
                },
                child: Text(
                  works.length == 1
                      ? t('Hayır, kapat', 'No, dismiss')
                      : t('Hiçbiri', 'None of these'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> settings() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => StatefulBuilder(
        builder: (c, update) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                heading(t('Ayarlar', 'Settings')),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(c);
                    pilotMenu();
                  },
                  icon: const Icon(Icons.science_outlined),
                  label: Text(
                    pilot == null
                        ? t('Pilot ölçümü', 'Pilot study')
                        : t('Deneme sürüyor', 'Trial active'),
                  ),
                ),
                if (widget.b)
                  SwitchListTile(
                    title: Text(
                      t(
                        'Tek eşleşmeyi otomatik aç',
                        'Auto-open a single match',
                      ),
                    ),
                    subtitle: Text(
                      t(
                        'Dinlerken geçiş için onay istenir.',
                        'You’ll be asked before switching during audio.',
                      ),
                    ),
                    value: autoOpen,
                    onChanged: (v) {
                      autoOpen = v;
                      app.prefs.setBool('autoOpen', v);
                      update(() {});
                      refresh();
                    },
                  ),
                SwitchListTile(
                  title: Text(t('Koyu tema', 'Dark theme')),
                  value: app.dark,
                  onChanged: (v) {
                    app.setDark(v);
                    update(() {});
                    refresh();
                  },
                ),
                gap,
                Wrap(
                  spacing: 8,
                  children: [
                    for (final code in ['tr', 'en'])
                      ChoiceChip(
                        label: Text(code == 'tr' ? 'Türkçe' : 'English'),
                        selected: lang == code,
                        onSelected: (_) {
                          voice.stop();
                          app.language(code);
                          refresh();
                          update(() {});
                        },
                      ),
                  ],
                ),
                gap,
                Text(t('Yazı boyutu', 'Text size')),
                Slider(
                  value: scale,
                  min: .9,
                  max: 1.4,
                  divisions: 5,
                  onChanged: (v) {
                    scale = v;
                    app.prefs.setDouble('size$key', v);
                    refresh();
                    update(() {});
                  },
                ),
                Text(t('Anlatım hızı', 'Narration speed')),
                Slider(
                  value: rate,
                  min: .3,
                  max: .7,
                  divisions: 4,
                  onChanged: (v) {
                    rate = v;
                    app.prefs.setDouble('speed$key', v);
                    refresh();
                    update(() {});
                  },
                ),
                if (widget.b &&
                    demo &&
                    showDevelopmentControls &&
                    current != null) ...[
                  Text(t('Sinyal simülasyonu', 'Signal simulation')),
                  Wrap(
                    children: [
                      for (int i = 1; i <= 3; i++)
                        TextButton(
                          onPressed: () {
                            Navigator.pop(c);
                            scan(sim: i);
                          },
                          child: Text(
                            [
                              t('Tek eser', 'Single'),
                              t('İki aday', 'Two candidates'),
                              t('Uzaklaş', 'Leave'),
                            ][i - 1],
                          ),
                        ),
                    ],
                  ),
                ],
                FilledButton(
                  onPressed: () => Navigator.pop(c),
                  child: Text(t('Bitti', 'Done')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (demo && debugging) return beaconDebug();
    final media = MediaQuery.of(context);
    final manualAccess =
        !widget.b ||
        current != null ||
        browsing ||
        [RadioStatus.denied, RadioStatus.off].contains(status);
    return MediaQuery(
      data: media.copyWith(
        textScaler: TextScaler.linear(media.textScaler.scale(16) / 16 * scale),
      ),
      child: PopScope(
        canPop: current == null && !browsing,
        onPopInvokedWithResult: (ok, _) {
          if (!ok) back();
        },
        child: Scaffold(
          appBar: AppBar(
            leading: BackButton(onPressed: back),
            title: chat
                ? Text(
                    current!.title(lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                : const _MuseumBrand(),
            actions: [
              _languageMenu(app),
              if (demo &&
                  showDevelopmentControls &&
                  widget.b &&
                  current == null)
                IconButton(
                  tooltip: 'Beacon Debug',
                  icon: const Icon(Icons.bug_report_outlined),
                  onPressed: () {
                    setState(() => debugging = true);
                  },
                ),
              if (widget.b)
                IconButton(
                  onPressed: () => scan(sim: scenario, pause: !paused),
                  icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                  tooltip: paused
                      ? t('Taramayı sürdür', 'Resume scan')
                      : t('Taramayı duraklat', 'Pause scan'),
                ),
              IconButton(
                onPressed: settings,
                icon: const Icon(Icons.tune),
                tooltip: t('Ayarlar', 'Settings'),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Column(
                        children: [
                          Expanded(
                            child: current == null
                                ? (widget.b && !browsing ? radar() : catalog())
                                : chat
                                ? conversation()
                                : story(current!),
                          ),
                          if (voice.text.isNotEmpty && (!chat || voice.answer))
                            audioBar(),
                          if ((!browsing || current != null) &&
                              nearby.isNotEmpty &&
                              !(nearby.length == 1 &&
                                  nearby.first == current?.id) &&
                              !chat)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Semantics(
                                liveRegion: true,
                                child: suggestion(),
                              ),
                            ),
                          if (!chat &&
                              (current != null || widget.b || browsing))
                            DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border(
                                  top: BorderSide(
                                    color: Theme.of(context).dividerColor,
                                  ),
                                ),
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: Wrap(
                                  alignment: WrapAlignment.spaceEvenly,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (manualAccess &&
                                        widget.b &&
                                        current == null &&
                                        !browsing)
                                      TextButton.icon(
                                        onPressed: () =>
                                            setState(() => browsing = true),
                                        icon: const Icon(Icons.list),
                                        label: Text(t("Liste", "List")),
                                      ),
                                    if (manualAccess)
                                      TextButton.icon(
                                        onPressed: microphone,
                                        icon: const Icon(Icons.mic_none),
                                        label: Text(
                                          current == null
                                              ? t(
                                                  'Eser adını söyle',
                                                  'Speak title',
                                                )
                                              : t(
                                                  'Sesli komut',
                                                  'Voice command',
                                                ),
                                        ),
                                      ),
                                    TextButton.icon(
                                      onPressed: qr,
                                      icon: const Icon(Icons.qr_code_scanner),
                                      label: Text(t('QR Tara', 'Scan QR')),
                                    ),
                                    if (rejected)
                                      TextButton(
                                        onPressed: () {
                                          reset();
                                          refresh();
                                        },
                                        child: Text(t('Tekrar dene', 'Retry')),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
