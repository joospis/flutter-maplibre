import 'dart:async';

import 'package:maplibre_native_ffi/maplibre_native_ffi.dart';

/// Called with every runtime that the plugin creates, for maps and for the
/// offline manager, before anything uses the runtime. The runtime waits for
/// the returned future.
///
/// Set it before the first map or offline manager is created, for example to
/// set a resource provider on every runtime.
///
/// Mossbed patch until custom resource loading lands upstream
/// (https://github.com/maplibre/flutter-maplibre/issues/610).
FutureOr<void> Function(RuntimeHandle runtime)? onRuntimeCreated;
