// Keep display text intact. Only the spoken copy gets pronunciation hints.
String spokenText(String raw, String lang) {
  var s = raw.replaceAll('\r\n', '\n')
      .split(RegExp(r'^\s*(?:#{1,6} )?\**(?:Kaynaklar|Sources)\**:?\s*$',
          multiLine: true, caseSensitive: false)).first
      .replaceAllMapped(RegExp(r'\[([^\]]+)\]\(https?://[^)]+\)'), (m) => m[1]!)
      .replaceAll(RegExp(r'(?:https?://|www\.)\S+|\[\d+\]', caseSensitive: false), '')
      .replaceAll(RegExp(r'^\s*(?:#{1,6}|[-+•*])\s+', multiLine: true), '')
      .replaceAll(RegExp(r'[*_~\x60]'), '')
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .replaceAllMapped(RegExp(r' +([.,!?])'), (m) => m[1]!)
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
  if (lang == 'tr') {
    s = s.replaceAll(RegExp(r'Vincent van Gogh', caseSensitive: false), 'Vinsent Van Gog')
        .replaceAll(RegExp(r'van Gogh', caseSensitive: false), 'Van Gog')
        .replaceAll('Marie Ginoux', 'Mari Jinu');
  }
  return s;
}

List<int> sentenceStarts(String text, String lang) {
  final starts = [0];
  for (final m in RegExp(r'[.!?…]+[”"]?\s+|\n+').allMatches(text)) {
    if (m.end == text.length) continue;
    // Turkish ordinals, e.g. "19. yüzyıl", are not sentence endings.
    if (lang == 'tr' && m.start > 0 && text[m.start] == '.' &&
        RegExp(r'\d').hasMatch(text[m.start - 1]) &&
        RegExp(r'[a-zçğıöşü]').hasMatch(text[m.end])) continue;
    starts.add(m.end);
  }
  return starts;
}

String? bestVoice(Iterable<dynamic> voices, String locale) {
  String? id;
  var best = 0;
  for (final v in voices.whereType<Map>()) {
    if (v['locale'].toString().replaceAll('_', '-').toLowerCase() !=
        locale.toLowerCase()) continue;
    final quality = v['quality'].toString().toLowerCase();
    final score = quality == 'premium' ? 2 : quality == 'enhanced' ? 1 : 0;
    final candidate = v['identifier'];
    if (score > best && candidate is String && candidate.isNotEmpty) {
      id = candidate;
      best = score;
    }
  }
  return id;
}
