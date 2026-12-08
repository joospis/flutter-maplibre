import 'dart:ffi';

import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_native/src/database.dart';
import 'package:maplibre_native_ffi/maplibre_native_ffi.dart' as mln;
// The raw C function, to check the builder that the callback gets.
import 'package:maplibre_native_ffi/src/internal/c/maplibre_native_c.g.dart'
    as c;
import 'package:maplibre_platform_interface/maplibre_platform_interface.dart';

/// Builds the shared registry on the C library, without a map.
void main() {
  tearDown(MapLibreRegistry.reset);

  test('uses the default registry without a callback', () {
    expect(sharedRegistry(), isNull);
    expect(MapLibreRegistry.isBuilt, isTrue);
  });

  test('builds the registry once, with the built-ins', () {
    final statuses = <int>[];
    MapLibreRegistry.onBuild = (builder) {
      // The built-ins are registered already, so registering them again
      // fails, which also shows that the handle is a live builder.
      statuses.add(c.mln_registry_builder_register_builtins(builder, nullptr));
    };
    final registry = sharedRegistry();
    expect(registry, isNotNull);
    expect(statuses, [c.MLN_STATUS_ALREADY_EXISTS]);
    expect(sharedRegistry(), same(registry));
    expect(statuses, hasLength(1));
  });

  test('builds again after a callback that throws', () {
    var calls = 0;
    MapLibreRegistry.onBuild = (_) {
      calls++;
      if (calls == 1) throw StateError('registration failed');
    };
    expect(sharedRegistry, throwsStateError);
    expect(MapLibreRegistry.isBuilt, isFalse);
    expect(sharedRegistry(), isNotNull);
    expect(calls, 2);
  });

  test('creates runtimes and maps on the shared registry', () async {
    MapLibreRegistry.onBuild = (_) {};
    final runtime = mln.RuntimeHandle.create(
      options: mln.RuntimeOptions(registry: sharedRegistry()),
    );
    final map = runtime.createMap(
      const mln.MapOptions(
        initialExtent: mln.LogicalExtent(
          width: 256,
          height: 256,
          scaleFactor: 1,
        ),
      ),
    );
    await map.ready;
    await map.setStyleJson({
      'version': 8,
      'sources': <String, Object?>{},
      'layers': <Object?>[],
    });
    await map.release();
    await runtime.release();
  });
}
