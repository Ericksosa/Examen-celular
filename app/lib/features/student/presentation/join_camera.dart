// The camera QR reader uses OpenCV through dart:ffi, which does not exist on
// web: there the student types the address (or uses the web build served by
// the teacher).
export 'join_camera_web.dart' if (dart.library.io) 'join_camera_native.dart';
