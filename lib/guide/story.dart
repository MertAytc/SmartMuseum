part of '../main.dart';

extension _Story on _Visit {
  Widget listen(String text, {bool answer = false}) => TextButton.icon(
    onPressed: () => say(text, answer: answer),
    icon: const Icon(Icons.headphones),
    label: Text(t('Dinle', 'Listen')),
  );
  Widget story(Work w) {
    final d = w.data[lang];
    final storyText = [
      d['summary'],
      if (expanded) d['details'],
      if (expanded && detailLevel == 2) ...d['categories'],
    ].join('\n\n');
    final labels = [
      t('Sanatçı', 'Artist information'),
      t('Eserin hikâyesi', 'Story behind the artwork'),
      t('Tarihsel arka plan', 'Historical background'),
      t('Sanatsal teknikler', 'Artistic techniques'),
      t('İlginç bilgiler', 'Interesting facts'),
    ];
    return ListView(
      key: ValueKey(w.id),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: [
        Semantics(
          label: '${w.title(lang)}. ${t('Görseli büyüt', 'Enlarge image')}',
          button: true,
          child: InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (ctx) => Dialog.fullscreen(
                backgroundColor: ink,
                child: SafeArea(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: InteractiveViewer(
                          maxScale: 5,
                          child: Image.asset(
                            w.image,
                            fit: BoxFit.contain,
                            semanticLabel: w.title(lang),
                          ),
                        ),
                      ),
                      const Positioned(
                        right: 8,
                        top: 8,
                        child: CloseButton(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            child: Stack(
              children: [
                _Exhibit(w.image),
                const Positioned(
                  right: 12,
                  bottom: 12,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 18,
                    child: Icon(Icons.zoom_in, color: ink),
                  ),
                ),
              ],
            ),
          ),
        ),
        gap,
        heading(w.title(lang)),
        const SizedBox(height: 6),
        Text(
          w.artist,
          style: TextStyle(
            color: museumAccent(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        gap,
        if (expanded)
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < 3; i++)
                ChoiceChip(
                  label: Text(
                    [
                      t('Kısa', 'Short'),
                      t('Orta', 'Medium'),
                      t('Uzun', 'Long'),
                    ][i],
                  ),
                  selected: detailLevel == i,
                  onSelected: (_) {
                    voice.stop();
                    detailLevel = i;
                    expanded = i > 0;
                    category = null;
                    refresh();
                  },
                ),
            ],
          ),
        gap,
        Text(d['summary'], style: const TextStyle(fontSize: 18, height: 1.55)),
        if (expanded) ...[
          const SizedBox(height: 8),
          Text(d['details'], style: const TextStyle(fontSize: 17, height: 1.5)),
        ],
        gap,
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: () => say(storyText),
              icon: const Icon(Icons.headphones),
              label: Text(t('Dinle', 'Listen')),
            ),
            TextButton.icon(
              onPressed: () {
                voice.stop();
                expanded = !expanded;
                detailLevel = expanded ? 2 : 0;
                refresh();
              },
              icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
              label: Text(
                expanded
                    ? t('Daha az', 'Show less')
                    : t('Daha fazla', 'Learn more'),
              ),
            ),
          ],
        ),
        gap,
        OutlinedButton.icon(
          onPressed: () {
            voice.pause();
            chat = true;
            refresh();
          },
          icon: const Icon(Icons.chat_bubble_outline),
          label: Text(t('Yapay zekâya sor', 'Ask AI')),
        ),
        if (expanded) ...[
          gap,
          if (detailLevel == 2)
            for (int i = 0; i < 5; i++)
              ExpansionTile(
                key: ValueKey('$i-${category == i}'),
                initiallyExpanded: category == i,
                leading: Icon(
                  const [
                    Icons.person_outline,
                    Icons.auto_stories_outlined,
                    Icons.history,
                    Icons.palette_outlined,
                    Icons.lightbulb_outline,
                  ][i],
                  color: museumAccent(context),
                ),
                title: Text(labels[i]),
                children: [
                  Text(d['categories'][i]),
                  listen(d['categories'][i]),
                ],
              ),
        ],
        TextButton(
          onPressed: qr,
          child: Text(
            t('Yanlış eser mi? Yeniden tara', 'Wrong artwork? Scan again'),
          ),
        ),
      ],
    );
  }

  Future<void> ask(String raw) async {
    final q = raw.trim();
    if (q.isEmpty || busy) return;
    final token = session;
    final work = current!;
    final language = lang;
    busy = true;
    question.text = q;
    refresh();
    const endpoint = String.fromEnvironment('MUSEUM_API');
    try {
      String result;
      if (endpoint.isEmpty && demo) {
        result =
            "${t('Simülasyon • Yerel özet', 'Simulation • Local summary')}\n${work.artist} — ${work.data[lang]['summary']}";
      } else {
        if (!endpoint.startsWith('https://')) throw StateError('endpoint');
        final response = await http
            .post(
              Uri.parse(endpoint),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'id': work.id,
                'language': lang,
                'question': q,
                'history': messages
                    .skip(messages.length > 6 ? messages.length - 6 : 0)
                    .toList(),
              }),
            )
            .timeout(const Duration(seconds: 25));
        if (response.statusCode != 200) throw StateError('service');
        result = jsonDecode(utf8.decode(response.bodyBytes))['answer'];
      }
      if (!mounted || token != session || language != lang) return;
      messages.addAll([
        {'role': 'user', 'content': q},
        {'role': 'assistant', 'content': result},
      ]);
      question.clear();
    } catch (_) {
      if (mounted && token == session) {
        notice(
          endpoint.isEmpty
              ? t('Sunucu ayarlanmamış.', 'Server not configured.')
              : t(
                  'Yanıt alınamadı. Yeniden gönder.',
                  'No response. Send again.',
                ),
        );
      }
    } finally {
      if (mounted && token == session) {
        busy = false;
        refresh();
      }
    }
  }

  Widget conversation() => Column(
    children: [
      Expanded(
        child: ListView(
          reverse: true,
          padding: const EdgeInsets.all(16),
          children: [
            if (busy)
              LinearProgressIndicator(
                semanticsLabel: t('Yanıt hazırlanıyor', 'Preparing answer'),
              ),
            for (final m in messages.reversed)
              Card(
                color: m['role'] == 'user'
                    ? Theme.of(context).colorScheme.secondaryContainer
                    : Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m['content']!),
                      if (m['role'] == 'assistant')
                        listen(m['content']!, answer: true),
                    ],
                  ),
                ),
              ),
            if (messages.isEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      picture(current!, width: 64, height: 76),
                      const SizedBox(width: 16),
                      Expanded(
                        child: heading(
                          t("Bu eseri keşfet", "Explore this artwork"),
                          22,
                        ),
                      ),
                    ],
                  ),
                  gap,
                  if (demo &&
                      const String.fromEnvironment('MUSEUM_API').isEmpty)
                    Text(
                      t(
                        'Simülasyon • Claude bağlı değil',
                        'Simulation • Claude offline',
                      ),
                    ),
                  for (final s in [
                    t('Bu eseri kim yaptı?', 'Who created this artwork?'),
                    t(
                      'Eserin hikâyesi nedir?',
                      'What is the story behind this artwork?',
                    ),
                    t(
                      'Bu eser neyi temsil ediyor?',
                      'What does this artwork represent?',
                    ),
                    t(
                      'Bu eser neden önemli?',
                      'Why is this artwork important?',
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        onPressed: () => ask(s),
                        child: Text(s),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
      Row(
        children: [
          IconButton(
            onPressed: busy ? null : microphone,
            icon: const Icon(Icons.mic),
            tooltip: t('Sesle sor', 'Speak'),
          ),
          Expanded(
            child: TextField(
              controller: question,
              enabled: !busy,
              onSubmitted: ask,
              decoration: InputDecoration(
                hintText: t('Sorunu yaz', 'Ask a question'),
              ),
            ),
          ),
          IconButton(
            onPressed: busy ? null : () => ask(question.text),
            icon: const Icon(Icons.send),
            tooltip: t('Gönder', 'Send'),
          ),
        ],
      ),
    ],
  );
}
