// The scanner uses OpenCV through dart:ffi, which does not exist on web.
// Native builds get the real screens; web gets a "not available" page, so
// the student web build never compiles OpenCV.
export 'scanner_routes_web.dart'
    if (dart.library.io) 'scanner_routes_native.dart';
