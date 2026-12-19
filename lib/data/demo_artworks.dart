import '../models/artwork.dart';

/// Placeholder records for the first UI draft.
///
/// Bu kayıtlar açıkça örnek ("örnek içerik") olarak işaretlenmiştir.
/// Gerçek müze içeriği sağlanmadan önce `verifiedSource: false` kalmalı ve
/// metinler "Müze içeriği eklenecek" şeklinde durmalıdır.
///
/// `beaconId` alanları, gerçek Estimote FG1.1 etiketlerinin advertising
/// payload'ındaki sabit kimlikleriyle değiştirilmelidir. Bilinmeyen kimlikler
/// için sahte eşleme oluşturulmamalıdır.
const demoArtworks = <Artwork>[
  Artwork(
    id: 'artwork-1',
    title: 'Eser A',
    artist: 'Müze içeriği eklenecek',
    period: 'Koleksiyon kaydı bekleniyor',
    descriptionShort:
        'Bu alana müze tarafından doğrulanmış kısa eser açıklaması gelecek.',
    descriptionMedium:
        'Eser A hakkında daha ayrıntılı bilgi müze tarafından sağlanacak. '
        'Ziyaretçi isterse orta uzunluktaki açıklamayı okuyabilecek.',
    descriptionLong:
        'Eser A için kapsamlı müze kaydı henüz mevcut değil. '
        'Bu metin, gerçek içerik gelene kadar geçici bir yer tutucudur.',
    image: '',
    icon: '🖼️',
    availableLanguages: ['tr'],
    verifiedSource: false,
    beaconId: 'beacon-demo-1',
  ),
  Artwork(
    id: 'artwork-2',
    artist: 'Müze içeriği eklenecek',
    period: 'Koleksiyon kaydı bekleniyor',
    title: 'Eser B',
    descriptionShort:
        'Ziyaretçi kısa bilgiden isterse daha ayrıntılı anlatıma geçebilecek.',
    descriptionMedium:
        'Eser B hakkında orta uzunluktaki açıklama müze içeriğiyle doldurulacak.',
    descriptionLong:
        'Eser B için uzun açıklama, müze tarafından doğrulanmış metinle '
        'değiştirilecek. Şu anki metin örnek içerdir.',
    image: '',
    icon: '🏺',
    availableLanguages: ['tr'],
    verifiedSource: false,
    beaconId: 'beacon-demo-2',
  ),
  Artwork(
    id: 'artwork-3',
    title: 'Eser C',
    artist: 'Müze içeriği eklenecek',
    period: 'Koleksiyon kaydı bekleniyor',
    descriptionShort:
        'Metin temel içerik olacak; sesli anlatım kullanıcı başlatınca oynatılacak.',
    descriptionMedium:
        'Eser C için orta uzunluktaki açıklama, müze içeriğiyle değiştirilecek.',
    descriptionLong:
        'Eser C için kapsamlı açıklama, müze tarafından doğrulanacak. '
        'Sesli anlatım kullanıcı isteği üzerine başlatılacaktır.',
    image: '',
    icon: '🗿',
    availableLanguages: ['tr'],
    verifiedSource: false,
    beaconId: 'beacon-demo-3',
  ),
];

/// Örnek beacon -> eser eşlemesi. Gerçek kurulumda bu değerler etiketlerin
/// advertising kimlikleriyle değiştirilmelidir. Bilinmeyen kimlikler için
/// buraya sahte giriş eklenmemelidir.
const demoBeaconToArtwork = {
  'beacon-demo-1': 'artwork-1',
  'beacon-demo-2': 'artwork-2',
  'beacon-demo-3': 'artwork-3',
};

/// Demo modu etkin mi? Gerçek cihazla doğrulama yapılmadan bu değerleri
/// üretimde kullanmayın.
const bool demoMode = true;
