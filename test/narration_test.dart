import 'package:flutter_test/flutter_test.dart';
import 'package:smartmuseum/guide/narration.dart';

void main() {
  test('Turkish narration excludes citations and source list', () {
    expect(spokenText('**Van Gogh** ve Marie Ginoux. [1]\n\nKaynaklar\nhttps://example.org', 'tr'),
        'Van Gog ve Mari Jinu.');
    expect(spokenText('Van Gogh at [The Met](https://metmuseum.org).\nSources\nhttps://example.com', 'en'),
        'Van Gogh at The Met.');
  });

  test('seeking preserves paragraph boundaries and Turkish ordinals', () {
    const text = '19. yüzyıl. Paris.\n\nArles.';
    expect(sentenceStarts(text, 'tr'), [0, text.indexOf('Paris'), text.indexOf('Arles')]);
    expect(sentenceStarts('One? Two!', 'en'), [0, 5]);
  });

  test('selects the highest installed local quality or keeps system default', () {
    final voices = [
      {'locale': 'en-US', 'quality': 'premium', 'identifier': 'en'},
      {'locale': 'tr_TR', 'quality': 'enhanced', 'identifier': 'tr1'},
    ];
    expect(bestVoice(voices, 'tr-TR'), 'tr1');
    voices.add({'locale': 'tr-TR', 'quality': 'premium', 'identifier': 'tr2'});
    expect(bestVoice(voices, 'tr-TR'), 'tr2');
    expect(bestVoice([], 'tr-TR'), isNull);
  });
}
