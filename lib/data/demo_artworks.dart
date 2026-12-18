import '../models/artwork.dart';

/// Placeholder records for the first UI draft. Replace with museum-approved
/// content and artwork-to-beacon mappings before a user study.
const demoArtworks = <Artwork>[
  Artwork(
    id: 'artwork-1',
    title: 'Eser A',
    artist: 'Müze içeriği eklenecek',
    period: 'Koleksiyon kaydı bekleniyor',
    description:
        'Bu alana müze tarafından doğrulanmış kısa eser açıklaması gelecek.',
    icon: '🖼️',
  ),
  Artwork(
    id: 'artwork-2',
    title: 'Eser B',
    artist: 'Müze içeriği eklenecek',
    period: 'Koleksiyon kaydı bekleniyor',
    description:
        'Ziyaretçi kısa bilgiden isterse daha ayrıntılı anlatıma geçebilecek.',
    icon: '🏺',
  ),
  Artwork(
    id: 'artwork-3',
    title: 'Eser C',
    artist: 'Müze içeriği eklenecek',
    period: 'Koleksiyon kaydı bekleniyor',
    description: 'Metin temel içerik olacak; sesli anlatım kullanıcı başlatınca oynatılacak.',
    icon: '🗿',
  ),
];
