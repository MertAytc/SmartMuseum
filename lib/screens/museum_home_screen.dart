import 'dart:async';

import 'package:flutter/material.dart';

import '../data/demo_artworks.dart';
import '../models/artwork.dart';
import '../services/beacon_scanner.dart';
import '../theme/app_colors.dart';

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

    // Örnek beacon -> eser eşlemesini kaydet. Gerçek kurumda bu değerler
    // etiketlerin advertising kimlikleriyle değiştirilmelidir.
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
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.lightTealCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.museum_outlined,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'SmartMuseum',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _showLanguageMenu(context),
            icon: const Icon(Icons.language, size: 18),
            label: const Text('TR'),
          ),
          const SizedBox(width: 10),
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
          NavigationDestination(icon: Icon(Icons.radar), label: 'Keşfet'),
          NavigationDestination(
            icon: Icon(Icons.collections_outlined),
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
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          'Müzeyi kendi ritminde keşfet',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Yakındaki eseri bul, kısa bilgiden başla; istersen oku veya dinle.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(height: 22),
        _buildScanCard(theme),
        const SizedBox(height: 16),
        if (strongest != null) _buildNearbyCard(theme, strongest, matched: matched),
        if (_scanMessage != null) _buildMessage(_scanMessage!),
        if (_nearby.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Tarama sonuçları', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          ..._nearby.map((beacon) => _buildBeaconRow(theme, beacon)),
        ],
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Örnek eser akışı', style: theme.textTheme.titleLarge),
            TextButton(
              onPressed: () => setState(() => _showCollection = true),
              child: const Text('Tümünü gör'),
            ),
          ],
        ),
        ...demoArtworks.take(2).map((artwork) => _artworkTile(artwork)),
        const SizedBox(height: 16),
        _buildAlternativeActions(theme),
        const SizedBox(height: 12),
        _buildPrototypeNote(),
      ],
    );
  }

  Widget _buildAlternativeActions(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              // QR tarama henüz prototipte yok; kullanıcıya net bilgi ver.
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'QR tarama sonraki prototip adımında eklenecek. '
                    'Listeden seçim yapabilirsiniz.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.qr_code_scanner, size: 20),
            label: const Text('QR ile eser seç'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.secondaryText,
              side: const BorderSide(color: AppColors.hairline),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _showCollection = true),
            icon: const Icon(Icons.list, size: 20),
            label: const Text('Listeden seç'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.secondaryText,
              side: const BorderSide(color: AppColors.hairline),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScanCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF173A50), AppColors.teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bluetooth_searching,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 9),
              Text(
                _scanning ? 'Beacon aranıyor' : 'Yakınındaki eserleri bul',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _scanning
                ? 'Telefon çevredeki BLE cihazlarını tarıyor.'
                : 'Eser yanındaki beacon’ı taramayı başlat.',
            style: const TextStyle(color: Color(0xFFD8E8E6), height: 1.4),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _toggleScan,
              icon: Icon(_scanning ? Icons.stop_circle_outlined : Icons.radar),
              label: Text(_scanning ? 'Taramayı durdur' : 'Beacon tara'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF173A50),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyCard(
    ThemeData theme,
    BeaconObservation beacon, {
    Artwork? matched,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.lightTealCard,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(Icons.sensors, color: AppColors.teal),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Yakında bir beacon var',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _proximityColor(beacon.proximity)
                                  .withValues(red: 1, green: 1, blue: 1, alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              beacon.proximityLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _proximityColor(beacon.proximity),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bu cihaz henüz bir eserle eşleştirilmedi. ID: ${beacon.id}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sinyal: ${beacon.rssi} dBm',
                        style: theme.textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (matched != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lightTealCard,
                  borderRadius: BorderRadius.circular(14),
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
                        const SizedBox(width: 8),
                        Text(
                          'Eşleşen eser: ${matched.title}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      matched.descriptionShort,
                      style: theme.textTheme.bodyMedium,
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
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.lightTealCard,
          child: Icon(
            hasMatch ? matchIconFor(matched) : Icons.bluetooth,
            color: AppColors.teal,
          ),
        ),
        title: Text(
          beacon.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${beacon.id}  ·  ${beacon.rssi} dBm  ·  ${beacon.proximityLabel}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: hasMatch
            ? const Icon(Icons.check_circle, color: AppColors.teal)
            : const Icon(Icons.chevron_right),
        onTap: hasMatch ? () => _showArtwork(matched) : null,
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

  Widget _buildMessage(String message) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.warmCreamNote,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(message, style: const TextStyle(color: Color(0xFF774A1C))),
  );

  Color _proximityColor(BeaconProximity p) {
    switch (p) {
      case BeaconProximity.immediate:
        return AppColors.success;
      case BeaconProximity.near:
        return AppColors.infoBlue;
      case BeaconProximity.far:
        return AppColors.warning;
      case BeaconProximity.unknown:
        return AppColors.neutral;
    }
  }

  Widget _buildCollection(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text('Müze eserleri', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Prototip kayıtları — müze içeriğiyle değiştirilecek.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 18),
        ...demoArtworks.map((artwork) => _artworkTile(artwork, expanded: true)),
        _buildPrototypeNote(),
      ],
    );
  }

  Widget _artworkTile(Artwork artwork, {bool expanded = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF3EEE4),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(artwork.icon, style: const TextStyle(fontSize: 23)),
        ),
        title: Text(
          artwork.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          expanded
              ? '${artwork.artist}\n${artwork.descriptionShort}'
              : artwork.period,
          maxLines: expanded ? 4 : 1,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: expanded,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showArtwork(artwork),
      ),
    );
  }

  Widget _buildPrototypeNote() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.lightTealCard,
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Text(
      'Bu sürüm başlangıç prototipidir. Beacon–eser kimlikleri ve doğrulanmış müze metinleri henüz eklenmedi.',
      style: TextStyle(color: Color(0xFF315A56), height: 1.4),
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
            ListTile(
              title: Text(
                'Uygulama dili',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const ListTile(leading: Icon(Icons.check), title: Text('Türkçe')),
            const ListTile(
              leading: Icon(Icons.language),
              title: Text('English — yakında'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
