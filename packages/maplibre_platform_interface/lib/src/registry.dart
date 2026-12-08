import 'package:flutter/foundation.dart';
import 'package:maplibre_platform_interface/maplibre_platform_interface.dart';

/// Registers style types on a registry builder, given as the raw handle of a
/// `mln_registry_builder` of the C library.
///
/// {@category Style}
typedef RegistryBuilderCallback = void Function(int builder);

/// The registry of style types that maps use: the source types, layer types
/// and expression functions that their styles can name.
///
/// Set [onBuild] to add types of your own to the built-in ones, such as a
/// source type whose tiles native code makes. Set it before the first map or
/// [OfflineManager] starts:
///
/// ```dart
/// void main() {
///   MapLibreRegistry.onBuild = (builder) {
///     // Native code registers its source types on the builder, through the
///     // C library's `mln_registry_builder_register_source_type`.
///     registerTileSources(builder);
///   };
///   runApp(const MyApp());
/// }
/// ```
///
/// Not on web, where [onBuild] is never called.
///
/// {@category Style}
abstract final class MapLibreRegistry {
  static RegistryBuilderCallback? _onBuild;
  static var _built = false;

  /// Registers style types on the registry that every map and the
  /// [OfflineManager] share, or null for the built-in types only. Defaults to
  /// null.
  ///
  /// It is called once, when the first map or [OfflineManager] starts, with
  /// a registry builder that already has the built-in types. The builder is
  /// valid only during the call, and native code must register on it before
  /// the call returns. When it throws, the map or [OfflineManager] fails to
  /// start, and the next one to start calls it again with a new builder.
  ///
  /// The registry can't change once it is built, so setting a different
  /// callback after that throws a [StateError]. Not on web, where it is never
  /// called.
  static RegistryBuilderCallback? get onBuild => _onBuild;

  static set onBuild(RegistryBuilderCallback? value) {
    if (value == _onBuild) return;
    if (_built) {
      throw StateError(
        'MapLibreRegistry.onBuild was set after the first map or '
        'OfflineManager started. Set it before.',
      );
    }
    _onBuild = value;
  }

  /// Whether the registry that maps share is built, after which [onBuild]
  /// can't change.
  static bool get isBuilt => _built;

  /// Records that the registry that maps share is built. Platforms call it
  /// once, after calling [onBuild] if it is set.
  static void markBuilt() => _built = true;

  /// Restores the defaults: no callback, and a registry that is yet to be
  /// built.
  @visibleForTesting
  static void reset() {
    _onBuild = null;
    _built = false;
  }
}
