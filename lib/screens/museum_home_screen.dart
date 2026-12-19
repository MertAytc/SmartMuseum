import 'dart:async';

import 'package:flutter/material.dart';

import '../data/demo_artworks.dart';
import '../models/artwork.dart';
import '../services/beacon_scanner.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/scan_status_card.dart';
import '../widgets/status_badge.dart';

class MuseumHomeScreen extends StatefulWidget {
  const MuseumHomeScreen({super.key});

  @override
  State<MuseumHomeScreen> createState() => _MuseumHomeScreenState();
}

class _MuseumHomeScreenState extends State<MuseumHomeScreen> {
  final _scanner = BeaconScanner();
  StreamSubscription<List<BeaconObservation>>? _subscription;
  List<BeaconObservation> _nearby = const [];
  bool _scanning = false;
  bool _showCollection = false;
  String? _scanMessage;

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
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _scanner.dispose();
    super.dispose();
  }

  Future<void> _toggleScan() async {
    if (_scanning) {
      await _scanner.stop();
      if (mounted) setState(() => _scanning = false);
      return;
    }

    setState(() {
      _scanning = true;
      _scanMessage = null;
      _nearby = const [];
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
                color: AppColors.lightTealCard,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.museum_outlined,
                color: AppColors.teal,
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
              foregroundColor: AppColors.secondaryText,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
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
    final strongest = _nearby.isEmpty ? null : _nearby.first;
    final matched = strongest != null && strongest.artworkId != null
        ? demoArtworks.firstWhere(
            (a) => a.id == strongest.artworkId,
            orElse: () => demoArtworks.first,
          )
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceLg,
          AppTheme.spaceLg, AppTheme.spaceXl),
      children: [
        // Başlık ve kısa açıklama
        Text(
          'Müzeyi kendi ritminde keşfet',
          style: AppTheme.styleHeadline,
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          'Yakındaki eseri bul, kısa bilgiden başla; istersen oku veya dinle.',
          style: AppTheme.styleBodySmall.copyWith(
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

        // Yakındaki beacon önerisi
        if (strongest != null)
          _buildNearbyRecommendation(theme, strongest, matched: matched),

        if (_scanMessage != null) ...[
          const SizedBox(height: AppTheme.spaceMd),
          _buildInfoBanner(_scanMessage!),
        ],

        if (_nearby.isNotEmpty) ...[
          const SizedBox(height: AppTheme.spaceLg),
          Text('Yakındaki cihazlar', style: AppTheme.styleTitle),
          const SizedBox(height: AppTheme.spaceSm),
          ..._nearby.map((beacon) => _buildBeaconRow(theme, beacon)),
        ] else if (_scanning == false && _nearby.isEmpty && _scanMessage == null) ...[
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
            Text('Örnek eser akışı', style: AppTheme.styleTitle),
            TextButton(
              onPressed: () => setState(() => _showCollection = true),
              child: const Text('Tümünü gör'),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        ...demoArtworks.take(2).map((artwork) => _artworkTile(artwork)),
        const SizedBox(height: AppTheme.spaceMd),
        _buildPrototypeNote(),
      ],
    );
  }

  Widget _buildAlternativeActions(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            variant: ButtonVariant.outline,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'QR tarama sonraki prototip adımında eklenecek. '
                    'Listeden seçim yapabilirsiniz.',
                  ),
                ),
              );
            },
            child: const Text('QR ile eser seç'),
            icon: const Icon(Icons.qr_code_scanner, size: 20),
          ),
        ),
        const SizedBox(width: AppTheme.spaceSm),
        Expanded(
          child: AppButton(
            variant: ButtonVariant.outline,
            onPressed: () => setState(() => _showCollection = true),
            child: const Text('Listeden seç'),
            icon: const Icon(Icons.list, size: 20),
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
                    color: AppColors.lightTealCard,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.sensors,
                    color: AppColors.teal,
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
                            style: AppTheme.styleTitle.copyWith(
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
                        style: AppTheme.styleBodySmall.copyWith(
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
                  color: AppColors.lightTealCard,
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
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: AppTheme.spaceXs),
                        Text(
                          'Eşleşen eser: ${matched.title}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spaceXs),
                    Text(
                      matched.descriptionShort,
                      style: AppTheme.styleBodySmall,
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
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.lightTealCard,
            child: Icon(
              hasMatch ? matchIconFor(matched) : Icons.bluetooth,
              color: AppColors.teal,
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
                    color: AppColors.ink,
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
              color: AppColors.teal,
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
        color: AppColors.lightTealCard,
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
            style: AppTheme.styleTitle.copyWith(fontSize: 17),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            'Beacon taramayı başlatarak yakınındaki eserleri keşfedebilirsiniz. '
            'Eğer beacon bulunamazsa, listeden eser seçebilir veya QR ile seçim yapabilirsiniz.',
            style: AppTheme.styleBodySmall.copyWith(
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
        Text('Müze eserleri', style: AppTheme.styleHeadline),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          'Prototip kayıtları — müze içeriğiyle değiştirilecek.',
          style: AppTheme.styleBodySmall.copyWith(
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
          style: AppTheme.styleBodySmall,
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
      color: AppColors.lightTealCard,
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
              leading: const Icon(Icons.check, color: AppColors.teal),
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
