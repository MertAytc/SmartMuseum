import 'package:flutter_test/flutter_test.dart';

import 'package:smartmuseum/models/artwork.dart';

void main() {
  test('proximityForRssi returns immediate for strong signal', () {
    expect(proximityForRssi(-50), BeaconProximity.immediate);
    expect(proximityForRssi(-55), BeaconProximity.immediate);
  });

  test('proximityForRssi returns near for medium-strong signal', () {
    expect(proximityForRssi(-56), BeaconProximity.near);
    expect(proximityForRssi(-65), BeaconProximity.near);
    expect(proximityForRssi(-70), BeaconProximity.near);
  });

  test('proximityForRssi returns far for weak signal', () {
    expect(proximityForRssi(-71), BeaconProximity.far);
    expect(proximityForRssi(-80), BeaconProximity.far);
    expect(proximityForRssi(-85), BeaconProximity.far);
  });

  test('proximityForRssi returns unknown for very weak signal', () {
    expect(proximityForRssi(-86), BeaconProximity.unknown);
    expect(proximityForRssi(-100), BeaconProximity.unknown);
  });
}
