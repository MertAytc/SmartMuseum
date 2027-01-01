part of '../main.dart';

extension _Story on _Visit {
  Widget listen(String text, {bool answer = false}) => TextButton.icon(
    onPressed: () => say(text, answer: answer),
    icon: const Icon(Icons.headphones),
    label: Text(t('Dinle', 'Listen')),
  );
  Widget story(Work w) {
    final d = w.data[lang];
    final storyText = [d['summary'], if (expanded) d['details']].join('\n\n');
    final labels = [
      t('Sanatçı', 'Artist information'),
      t('Yakından bak', 'Look closer'),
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
          "${w.artist}  ·  ${d['date']}",
          style: TextStyle(
            color: museumAccent(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        gap,
        Text(d['summary'], style: const TextStyle(fontSize: 18, height: 1.55)),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          alignment: Alignment.topCenter,
          child: expanded
              ? Container(
                  margin: const EdgeInsets.only(top: 16),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(width: 3, color: museumAccent(context)),
                    ),
                  ),
                  padding: const EdgeInsets.only(left: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: heading(
                          t('Eserin hikâyesi', 'Behind the artwork'),
                          22,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        d['details'],
                        style: const TextStyle(fontSize: 17, height: 1.55),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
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
                expanded = !expanded;
                category = null;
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
          label: Text(
            const String.fromEnvironment('MUSEUM_API').isEmpty
                ? t('Soru sor', 'Ask a question')
                : t('Yapay zekâya sor', 'Ask AI'),
          ),
        ),
        if (expanded) ...[
          gap,
          for (int i = 0; i < 5; i++)
            ExpansionTile(
              key: ValueKey('$i-${category == i}'),
              initiallyExpanded: category == i,
              onExpansionChanged: (open) {
                category = open ? i : null;
                refresh();
              },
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    d['categories'][i],
                    style: const TextStyle(height: 1.5, fontSize: 16),
                  ),
                ),
                listen(d['categories'][i]),
              ],
            ),
          gap,
          Text(
            t(
              'Kaynak · The Metropolitan Museum of Art',
              'Source · The Metropolitan Museum of Art',
            ),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          SelectableText(
            w.data['source'],
            style: Theme.of(context).textTheme.bodySmall,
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

  Future<String?> requestCode() async {
    var code = '';
    return showDialog<String>(
      context: context,
      builder: (dialog) {
        return AlertDialog(
          title: Text(t('SmartMuseum erişim kodu', 'SmartMuseum access code')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t(
                  'Soru, eser bilgisi ve son mesajlar Claude’a gönderilir. Müze kodunu gir. API anahtarı kullanma.',
                  'Your question, artwork and recent messages go to Claude. Enter the museum code. Never enter an API key.',
                )),
                TextField(
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (value) => code = value.trim(),
                  decoration: InputDecoration(labelText: t('Erişim kodu', 'Access code')),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(t('İptal', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, code),
              child: Text(t('Gönder', 'Send')),
            ),
          ],
        );
      },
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
      if (endpoint.isNotEmpty && app.accessCode == null) {
        final code = await requestCode();
        if (!mounted || token != session || code == null) return;
        if (code.startsWith('sk-ant-') ||
            !RegExp(r'^[!-~]{16,256}$').hasMatch(code)) {
          notice(t('Müze erişim kodunu kontrol et.', 'Check your museum code.'));
          return;
        }
        app.accessCode = code;
      }
      String result;
      try {
        if (endpoint.isEmpty) {
          result = work.offlineAnswer(language, q);
        } else {
          if (!endpoint.startsWith('https://')) throw StateError('endpoint');
          final response = await http
              .post(
                Uri.parse(endpoint),
                headers: {
                  'Content-Type': 'application/json',
                  'Authorization': 'Bearer ${app.accessCode}',
                },
                body: jsonEncode({
                  'id': work.id,
                  'language': lang,
                  'question': q,
                  'history': messages
                      .skip(messages.length > 6 ? messages.length - 6 : 0)
                      .toList(),
                }),
              )
              .timeout(const Duration(seconds: 95));
          if (!mounted || token != session || language != lang) return;
          if (response.statusCode == 401) {
            app.accessCode = null;
            notice(t('Kod geçersiz. Tekrar gönder.', 'Invalid code. Send again.'));
            return;
          }
          if (response.statusCode == 429) {
            notice(t('Soru sınırına ulaşıldı. Daha sonra dene.',
                'Question limit reached. Try again later.'));
            return;
          }
          if (response.statusCode != 200) throw StateError('service');
          result = jsonDecode(utf8.decode(response.bodyBytes))['answer'];
        }
      } catch (_) {
        result =
            "${t('Sunucuya ulaşılamadı · Çevrimdışı rehber', 'Service unavailable · Offline guide')}\n${work.offlineAnswer(language, q)}";
      }
      if (!mounted || token != session || language != lang) return;
      messages.addAll([
        {'role': 'user', 'content': q},
        {'role': 'assistant', 'content': result},
      ]);
      question.clear();
      if (chatScroll.hasClients) chatScroll.jumpTo(0);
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
          controller: chatScroll,
          reverse: true,
          padding: const EdgeInsets.all(16),
          children: [
            if (busy)
              LinearProgressIndicator(
                semanticsLabel: t('Yanıt hazırlanıyor', 'Preparing answer'),
              ),
            if (messages.isNotEmpty && !busy)
              Align(
                alignment: Alignment.centerLeft,
                child: PopupMenuButton<String>(
                  tooltip: t('Hazır sorular', 'Suggested questions'),
                  onSelected: ask,
                  itemBuilder: (_) => [
                    for (final prompt in current!.prompts(lang))
                      PopupMenuItem(value: prompt, child: Text(prompt)),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.chat_bubble_outline),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            t('Hazır sorular', 'Suggested questions'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            for (final m in messages.reversed)
              Card(
                color: m['role'] == 'user'
                    ? Theme.of(context).colorScheme.secondaryContainer
                    : museumPanel(context),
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
                  if (const String.fromEnvironment('MUSEUM_API').isEmpty)
                    Text(
                      t(
                        'Çevrimdışı rehber · Hazır sorulardan birini seç veya yaz.',
                        'Offline guide · Choose or type a listed question.',
                      ),
                    ),
                  for (final s in current!.prompts(lang))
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
