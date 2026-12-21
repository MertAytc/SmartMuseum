> Arşiv • Önceki prototip notları. Güncel sürüm için [kurulum rehberine](SETUP.md) bakın.

# SmartMuseum

SmartMuseum is a Flutter prototype for a museum guide. Visitors can discover a nearby BLE device, select an artwork, and choose how much information they want to read. Optional audio and museum-approved content are planned next.

## Current prototype

- Flutter mobile app scaffold for Android and iOS.
- BLE scan screen using `flutter_blue_plus`.
- Scan results show the device name, temporary scanner ID, and RSSI.
- Three placeholder artwork records demonstrate the detail-level flow.
- No Estimote Cloud, LLM, translation, or UWB ranging integration is configured yet.

## Run locally

```sh
flutter pub get
flutter run
```

Run on a real phone with Bluetooth enabled. Emulators do not reliably reproduce beacon scanning. On Android, grant Bluetooth scan/connect permissions when prompted. iOS will prompt for Bluetooth access.

## Next integration steps

1. Identify each tag's stable advertised identifier and confirm its advertising format.
2. Replace the temporary scan identifier with the stable ID from the beacon payload.
3. Map each stable ID to a museum-approved artwork record.
4. Evaluate BLE proximity with the tags in the actual gallery; do not treat RSSI as precise distance.
5. Add optional text-to-speech and translated content only after the first beacon-to-artwork flow works.

The current artwork records and copy are placeholders, not verified museum information.
