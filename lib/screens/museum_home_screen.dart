import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/demo_artworks.dart';
import '../models/artwork.dart' hide BeaconObservation, proximityForRssi;
import '../services/beacon_scanner.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/artwork_placeholder.dart';
import '../widgets/scan_status_card.dart';
import '../widgets/status_badge.dart';

/// Etkileşim modu — araştırma için iki farklı yaklaşımları destekler.
enum InteractionMode {
  /// Design A: BLE beacon otomatik olarak eseri önerir (yakınlık tabanlı).
  proximity,
  /// Design B: Kullanıcı manuel seçim yapar (QR, sesli, liste).
  manual,
}

class MuseumHomeScreen extends StatefulWidget {
  const MuseumHomeScreen({super.key});

  @override
  State<MuseumHomeScreen> createState() => _MuseumHomeScreenState();
}

class _MuseumHomeScreenState extends State<MuseumHomeScreen> {
  final _scanner = BeaconScanner();
  StreamSubscription<List<BeaconObservation>>? _subscription;
  StreamSubscription<String?>? _suggestionSubscription;
  List<BeaconObservation> _nearby = const [];
  bool _scanning = false;
  bool _showCollection = false;
  String? _scanMessage;

  /// Interaction modu: Design A (yakınlık tabanlı otomatik öneri) veya
  /// Design B (kullanıcı başlatılan manuel seçim).
  InteractionMode _interactionMode = InteractionMode.proximity;

  /// Şu anda önerilen artwork ID'si (suggestion akışından).
  String? _suggestedArtworkId;

  /// Şu anda önerilen beacon gözlemi.
  BeaconObservation? _suggestedBeacon;

  @override
  void initState() {
    super.initState();

    for (final entry in demoBeaconToArtwork.entries) {
      _scanner.registerBeacon(entry.key, entry.value);
    }

    _subscription = _scanner.observations.listen(
      (items) {
        if (mounted) setState(() => _nearby = items);
      },
      onError: (Object error) {
        if (mounted) setState(() => _scanMessage = error.toString());
      },
    );

    _suggestionSubscription = _scanner.suggestedArtwork.listen(
      (artworkId) {
        if (!mounted) return;
        setState(() {
          _suggestedArtworkId = artworkId;
          if (artworkId != null) {
            _suggestedBeacon = _nearby.firstWhere(
              (b) => b.artworkId == artworkId,
              orElse: () => _nearby.first,
            );
          } else {
            _suggestedBeacon = null;
          }
        });
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _suggestionSubscription?.cancel();
    _scanner.dispose();
    super.dispose();
  }

  void _showInteractionModeMenu() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        title: Text(
          'Etkileşim modu',
          style: AppTheme.styleScreenTitle.copyWith(fontSize: 20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.bluetooth, color: AppColors.primaryTeal),
              title: const Text('Otomatik Beacon Önerisi'),
              subtitle: const Text('Yakındaki eseri otomatik önerir'),
              trailing: _interactionMode == InteractionMode.proximity
                  ? const Icon(Icons.check, color: AppColors.primaryTeal)
                  : null,
              onTap: () {
                setState(() => _interactionMode = InteractionMode.proximity);
                Navigator.of(dialogContext).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.list, color: AppColors.deepTeal),
              title: const Text('Manuel Seçim'),
              subtitle: const Text('QR, sesli veya listeden seçin'),
              trailing: _interactionMode == InteractionMode.manual
                  ? const Icon(Icons.check, color: AppColors.deepTeal)
                  : null,
              onTap: () {
                setState(() => _interactionMode = InteractionMode.manual);
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleScan() async {
    if (_scanning) {
      await _scanner.stop();
      if (mounted) {
        setState(() {
          _scanning = false;
          _suggestedArtworkId = null;
          _suggestedBeacon = null;
          _scanner.setActiveArtworkLock(null);
        });
      }
      return;
    }

    setState(() {
      _scanning = true;
      _scanMessage = null;
      _nearby = const [];
      _suggestedArtworkId = null;
      _suggestedBeacon = null;
    });
    try {
      await _scanner.start();
      await Future<void>.delayed(const Duration(seconds: 12));
      if (mounted) setState(() => _scanning = false);
    } catch (error) {
      if (mounted) {
        setState(() {
          _scanning = false;
          final message = error.toString();
          _scanMessage = message.replaceFirst('BeaconScannerException: ', '');
        });
      }
    }
  }

  /// Kullanıcı beacon önerisini kabul ettiğinde çağrılır.
  void _acceptSuggestion() {
    if (_suggestedArtworkId == null || _suggestedBeacon == null) return;

    final artwork = demoArtworks.firstWhere(
      (a) => a.id == _suggestedArtworkId,
      orElse: () => demoArtworks.first,
    );

    // Aktif artwork kilidi koy (Midas Touch önleme).
    _scanner.setActiveArtworkLock(_suggestedArtworkId);

    if (mounted) {
      setState(() {
        _suggestedArtworkId = null;
        _suggestedBeacon = null;
      });
    }

    Navigator.of(context).pushNamed(
      '/verification',
      arguments: artwork,
    );
  }

  /// Kullanıcı beacon önerisini reddettiğinde çağrılır.
  void _dismissSuggestion() {
    if (_suggestedBeacon == null) return;

    _scanner.dismissBeacon(_suggestedBeacon!.id);

    if (mounted) {
      setState(() {
        _suggestedArtworkId = null;
        _suggestedBeacon = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.softTeal,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.museum_outlined,
                color: AppColors.primaryTeal,
                size: 20,
              ),
            ),
            const SizedBox(width: AppTheme.spaceSm),
            const Text(
              'SmartMuseum',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _showLanguageMenu(context),
            icon: const Icon(Icons.language, size: 18),
            label: const Text('TR'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.mutedText,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          IconButton(
            onPressed: _showInteractionModeMenu,
            icon: const Icon(Icons.tune, size: 20),
            color: AppColors.mutedText,
            tooltip: 'Etkileşim modu',
          ),
          const SizedBox(width: AppTheme.spaceSm),
        ],
      ),
      body: SafeArea(
        child: _showCollection ? _buildCollection(theme) : _buildDiscover(theme),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _showCollection ? 1 : 0,
        onDestinationSelected: (index) =>
            setState(() => _showCollection = index == 1),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.radar_outlined),
            selectedIcon: Icon(Icons.radar),
            label: 'Keşfet',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_outlined),
            selectedIcon: Icon(Icons.collections),
            label: 'Eserler',
          ),
        ],
      ),
    );
  }

  Widget _buildDiscover(ThemeData theme) {
    if (_interactionMode == InteractionMode.manual) {
      return _buildDiscoverManual(theme);
    }
    return _buildDiscoverProximity(theme);
  }

  /// Design A — Yakınlık tabanlı otomatik öneri.
  Widget _buildDiscoverProximity(ThemeData theme) {
    final strongest = _nearby.isEmpty ? null : _nearby.first;

    // Diğer beacon'lar (önerilen hariç)
    final otherBeacons = _suggestedArtworkId == null
        ? _nearby
        : _nearby.where((b) => b.artworkId != _suggestedArtworkId).toList();

    // Suggestion varsa onu göster, değilse strongest beacon'ı.
    final suggestionArtwork = _suggestedArtworkId != null
        ? demoArtworks.firstWhere(
            (a) => a.id == _suggestedArtworkId,
            orElse: () => demoArtworks.first,
          )
        : null;
    final suggestionBeacon = _suggestedBeacon;

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceLg,
          AppTheme.spaceLg, AppTheme.spaceXl),
      children: [
        // Başlık ve kısa açıklama
        Text(
          'Discover nearby art',
          style: AppTheme.styleDisplay,
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          'Move closer to an artwork to discover its story.',
          style: AppTheme.styleSupporting.copyWith(
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(height: AppTheme.spaceXl),

        // Tarama kartı
        ScanStatusCard(
          isScanning: _scanning,
          onPressed: _toggleScan,
          message: _scanMessage,
        ),
        const SizedBox(height: AppTheme.spaceLg),

        // Yakındaki beacon önerisi (suggestion varsa ön plan göster)
        if (suggestionArtwork != null && suggestionBeacon != null)
          _buildNearbyRecommendationPreview(
            theme,
            suggestionArtwork,
            suggestionBeacon,
            onAccept: _acceptSuggestion,
            onDismiss: _dismissSuggestion,
          )
        else if (strongest != null)
          _buildNearbyRecommendation(theme, strongest,
              matched: demoArtworks.firstWhere(
                (a) => a.id == strongest.artworkId,
                orElse: () => demoArtworks.first,
              )),

        if (_scanMessage != null) ...[
          const SizedBox(height: AppTheme.spaceMd),
          _buildInfoBanner(_scanMessage!),
        ],

        if (otherBeacons.isNotEmpty) ...[
          const SizedBox(height: AppTheme.spaceLg),
          Text('Diğer yakındaki cihazlar', style: AppTheme.styleScreenTitle),
          const SizedBox(height: AppTheme.spaceSm),
          ...otherBeacons.map((beacon) => _buildBeaconRow(theme, beacon)),
        ] else if (_scanning == false &&
            _nearby.isEmpty &&
            _scanMessage == null &&
            _suggestedArtworkId == null) ...[
          const SizedBox(height: AppTheme.spaceLg),
          _buildEmptyState(),
        ],

        const SizedBox(height: AppTheme.spaceXl),

        // Alternatifler (düşük görsel ağırlık)
        _buildAlternativeActions(theme),
        const SizedBox(height: AppTheme.spaceLg),

        // Örnek eser akışı
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Artworks', style: AppTheme.styleScreenTitle),
            TextButton(
              onPressed: () => setState(() => _showCollection = true),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        ...demoArtworks.take(2).map((artwork) => _artworkTile(artwork)),
        const SizedBox(height: AppTheme.spaceMd),
      ],
    );
  }

  /// Yakındaki beacon önerisi preview kartı (suggestion durumunda gösterilir).
  Widget _buildNearbyRecommendationPreview(
    ThemeData theme,
    Artwork artwork,
    BeaconObservation beacon, {
    required VoidCallback onAccept,
    required VoidCallback onDismiss,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.softTeal,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.sensors,
                    color: AppColors.primaryTeal,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Yakında bir beacon var',
                            style: AppTheme.styleScreenTitle.copyWith(
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceSm),
                          StatusBadge(
                            label: beacon.proximityLabel,
                            status: _proximityBadgeStatus(beacon.proximity),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        'Bu cihaz şu esere eşleşiyor:',
                        style: AppTheme.styleSupporting.copyWith(
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Center(
              child: Column(
                children: [
                  ArtworkPlaceholder(
                    size: 80,
                    emoji: artwork.icon,
                    label: 'Artwork image',
                  ),
                  const SizedBox(height: AppTheme.spaceMd),
                  Text(
                    artwork.title,
                    style: AppTheme.styleArtworkTitle.copyWith(fontSize: 20),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    artwork.artist,
                    style: AppTheme.styleArtworkArtist,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    variant: ButtonVariant.outline,
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close),
                    child: const Text('Reddet'),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: AppButton(
                    variant: ButtonVariant.primary,
                    onPressed: onAccept,
                    icon: const Icon(Icons.check_circle),
                    child: const Text('Kabul et'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Design B — Kullanıcı başlatılan manuel seçim.
  Widget _buildDiscoverManual(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceLg,
          AppTheme.spaceLg, AppTheme.spaceXl),
      children: [
        // Başlık ve kısa açıklama
        Text(
          'Choose an artwork',
          style: AppTheme.styleDisplay,
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          'Select how you would like to explore the museum.',
          style: AppTheme.styleSupporting.copyWith(
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(height: AppTheme.spaceXxl),

        // Üç büyük seçenek
        _buildOptionCard(
          theme,
          icon: Icons.qr_code_scanner,
          title: 'Scan QR Code',
          subtitle: 'Align the artwork QR code within the frame.',
          onPressed: () => Navigator.of(context).pushNamed('/qr'),
        ),
        const SizedBox(height: AppTheme.spaceMd),
        _buildOptionCard(
          theme,
          icon: Icons.mic,
          title: 'Press to Speak',
          subtitle: 'Ask about an artwork using your voice.',
          onPressed: () => Navigator.of(context).pushNamed('/qa'),
        ),
        const SizedBox(height: AppTheme.spaceMd),
        _buildOptionCard(
          theme,
          icon: Icons.list,
          title: 'Choose from List',
          subtitle: 'Browse all artworks in the collection.',
          onPressed: () => setState(() => _showCollection = true),
        ),
        const SizedBox(height: AppTheme.spaceXxl),

        // Örnek eser akışı (alt kısımda, düşük ağırlık)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Collection', style: AppTheme.styleScreenTitle),
            TextButton(
              onPressed: () => setState(() => _showCollection = true),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        ...demoArtworks.map((artwork) => _artworkTile(artwork)),
        const SizedBox(height: AppTheme.spaceMd),
      ],
    );
  }

  /// Tek bir seçim seçeneği kartı (Design B).
  Widget _buildOptionCard(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onPressed,
  }) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.softTeal,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: AppColors.primaryTeal, size: 26),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkNavy,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceXs),
                    Text(
                      subtitle,
                      style: AppTheme.styleSupporting,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.mutedText),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlternativeActions(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            variant: ButtonVariant.outline,
            onPressed: () {
              Navigator.of(context).pushNamed('/qr');
            },
            icon: const Icon(Icons.qr_code_scanner, size: 20),
            child: const Text('QR ile eser seç'),
          ),
        ),
        const SizedBox(width: AppTheme.spaceSm),
        Expanded(
          child: AppButton(
            variant: ButtonVariant.outline,
            onPressed: () => setState(() => _showCollection = true),
            icon: const Icon(Icons.list, size: 20),
            child: const Text('Listeden seç'),
          ),
        ),
      ],
    );
  }

  Widget _buildNearbyRecommendation(
    ThemeData theme,
    BeaconObservation beacon, {
    Artwork? matched,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.softTeal,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.sensors,
                    color: AppColors.primaryTeal,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Yakında bir beacon var',
                            style: AppTheme.styleScreenTitle.copyWith(
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceSm),
                          StatusBadge(
                            label: beacon.proximityLabel,
                            status: _proximityBadgeStatus(beacon.proximity),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        'Bu cihaz henüz bir eserle eşleştirilmedi.',
                        style: AppTheme.styleSupporting.copyWith(
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        'ID: ${beacon.id}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedText,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (matched != null) ...[
              const SizedBox(height: AppTheme.spaceLg),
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
                          Icons.article,
                          size: 16,
                          color: AppColors.primaryTeal,
                        ),
                        const SizedBox(width: AppTheme.spaceXs),
                        Text(
                          'Eşleşen eser: ${matched.title}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spaceXs),
                    Text(
                      matched.descriptionShort,
                      style: AppTheme.styleSupporting,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.warmCreamNote,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFF774A1C),
          fontSize: 14,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildBeaconRow(ThemeData theme, BeaconObservation beacon) {
    final matched = demoArtworks.firstWhere(
      (a) => a.id == beacon.artworkId,
      orElse: () => Artwork(
        id: '',
        title: '',
        artist: '',
        period: '',
        descriptionShort: '',
        descriptionMedium: '',
        descriptionLong: '',
        image: '',
        availableLanguages: const [],
        verifiedSource: false,
        icon: '❓',
      ),
    );
    final hasMatch = beacon.artworkId != null && matched.id.isNotEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceSm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceMd,
        vertical: AppTheme.spaceXs,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.softTeal,
            child: Icon(
              hasMatch ? matchIconFor(matched) : Icons.bluetooth,
              color: AppColors.primaryTeal,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  beacon.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${beacon.id}  ·  ${beacon.proximityLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          if (hasMatch)
            const Icon(
              Icons.check_circle,
              color: AppColors.primaryTeal,
              size: 20,
            )
          else
            const Icon(
              Icons.chevron_right,
              color: AppColors.mutedText,
              size: 18,
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.softTeal,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Column(
        children: [
          Icon(
            Icons.bluetooth,
            size: 48,
            color: AppColors.neutral,
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Text(
            'Henüz hiç beacon algılanmadı.',
            style: AppTheme.styleScreenTitle.copyWith(fontSize: 17),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            'Beacon taramayı başlatarak yakınındaki eserleri keşfedebilirsiniz. '
            'Eğer beacon bulunamazsa, listeden eser seçebilir veya QR ile seçim yapabilirsiniz.',
            style: AppTheme.styleSupporting.copyWith(
              color: AppColors.mutedText,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData matchIconFor(Artwork artwork) {
    switch (artwork.icon) {
      case '🖼️':
        return Icons.image;
      case '🏺':
        return Icons.art_track;
      case '🗿':
        return Icons.article;
      default:
        return Icons.article;
    }
  }

  BadgeStatus _proximityBadgeStatus(BeaconProximity p) {
    switch (p) {
      case BeaconProximity.immediate:
        return BadgeStatus.success;
      case BeaconProximity.near:
        return BadgeStatus.info;
      case BeaconProximity.far:
        return BadgeStatus.warning;
      case BeaconProximity.unknown:
        return BadgeStatus.neutral;
    }
  }

  Widget _buildCollection(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      children: [
        Text('Müze eserleri', style: AppTheme.styleDisplay),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          'Prototip kayıtları — müze içeriğiyle değiştirilecek.',
          style: AppTheme.styleSupporting.copyWith(
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(height: AppTheme.spaceLg),
        ...demoArtworks.map(
          (artwork) => _artworkTile(artwork, expanded: true),
        ),
        const SizedBox(height: AppTheme.spaceMd),
        _buildPrototypeNote(),
      ],
    );
  }

  Widget _artworkTile(Artwork artwork, {bool expanded = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMd,
          vertical: AppTheme.spaceXs,
        ),
        leading: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF3EEE4),
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
          child: Text(artwork.icon, style: const TextStyle(fontSize: 24)),
        ),
        title: Text(
          artwork.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          expanded
              ? '${artwork.artist}\n${artwork.descriptionShort}'
              : artwork.period,
          maxLines: expanded ? 3 : 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.styleSupporting,
        ),
        isThreeLine: expanded,
        trailing: const Icon(Icons.chevron_right, color: AppColors.mutedText),
        onTap: () => _showArtwork(artwork),
      ),
    );
  }

  Widget _buildPrototypeNote() => Container(
    padding: const EdgeInsets.all(AppTheme.spaceMd),
    decoration: BoxDecoration(
      color: AppColors.softTeal,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
    ),
    child: const Text(
      'Bu sürüm başlangıç prototipidir. Beacon–eser kimlikleri ve doğrulanmış '
      'müze metinleri henüz eklenmedi.',
      style: TextStyle(
        color: Color(0xFF315A56),
        fontSize: 13,
        height: 1.5,
      ),
    ),
  );

  void _showArtwork(Artwork artwork) {
    Navigator.of(context).pushNamed(
      '/verification',
      arguments: artwork,
    );
  }

  void _showLanguageMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              child: Text(
                'Uygulama dili',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.check, color: AppColors.primaryTeal),
              title: const Text('Türkçe'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('English — yakında'),
              onTap: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: AppTheme.spaceMd),
          ],
        ),
      ),
    );
  }
}
