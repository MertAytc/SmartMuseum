class Artwork {
  const Artwork({
    required this.id,
    required this.title,
    required this.artist,
    required this.period,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final String artist;
  final String period;
  final String description;
  final String icon;
}

class BeaconObservation {
  const BeaconObservation({
    required this.id,
    required this.name,
    required this.rssi,
  });

  /// This is currently the scanner's device identifier for discovery only.
  /// Replace it with the stable ID from the tag's advertising payload before
  /// using it as a permanent artwork key.
  final String id;
  final String name;
  final int rssi;
}
