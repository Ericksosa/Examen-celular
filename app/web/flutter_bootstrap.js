{{flutter_js}}
{{flutter_build_config}}

// The student web build is served from the teacher's device with no internet.
// All app text uses the bundled NotoSans font; point the engine's fallback-font
// lookup at a local path so it never contacts fonts.gstatic.com.
_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: 'assets/fallback_fonts/',
  },
});
