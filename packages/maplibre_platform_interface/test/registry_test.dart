import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_platform_interface/maplibre_platform_interface.dart';

void main() {
  tearDown(MapLibreRegistry.reset);

  void register(int builder) {}

  test('takes a callback until the registry is built', () {
    MapLibreRegistry.onBuild = register;
    expect(MapLibreRegistry.onBuild, register);
    MapLibreRegistry.onBuild = null;
    expect(MapLibreRegistry.onBuild, isNull);
  });

  test('refuses a different callback once the registry is built', () {
    MapLibreRegistry.onBuild = register;
    MapLibreRegistry.markBuilt();
    expect(MapLibreRegistry.isBuilt, isTrue);
    // Setting the same callback again changes nothing.
    MapLibreRegistry.onBuild = register;
    expect(() => MapLibreRegistry.onBuild = null, throwsStateError);
    expect(() => MapLibreRegistry.onBuild = (_) {}, throwsStateError);
    expect(MapLibreRegistry.onBuild, register);
  });
}
