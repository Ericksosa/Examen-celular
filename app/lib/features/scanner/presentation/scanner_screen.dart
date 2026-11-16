import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../data/sheet_scan_service.dart';
import '../domain/sheet_read_result.dart';

enum _CameraIssue { none, permissionDenied, noCamera }

/// Live camera view. Watches preview frames for the 4 corner markers and
/// captures a full-resolution photo once they are stable; the photo is read
/// in an isolate and shown in the review screen. Manual capture as fallback.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with WidgetsBindingObserver {
  /// Consecutive analysed frames with all 4 markers before auto-capture.
  static const int _stableFramesNeeded = 3;

  /// Minimum gap between analysed preview frames (~5 fps).
  static const Duration _frameInterval = Duration(milliseconds: 200);

  CameraController? _controller;
  _CameraIssue _issue = _CameraIssue.none;
  bool _analysing = false;
  bool _capturing = false;
  int _markersInView = 0;
  int _stableFrames = 0;
  DateTime _lastFrame = DateTime.fromMillisecondsSinceEpoch(0);

  /// Read once: camera callbacks can still arrive while the widget is being
  /// torn down, when `ref` is no longer usable.
  late final SheetScanService _scanService;

  @override
  void initState() {
    super.initState();
    _scanService = ref.read(sheetScanServiceProvider);
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    _controller = null;
    unawaited(_releaseCamera(controller));
    super.dispose();
  }

  static Future<void> _releaseCamera(CameraController? c) async {
    if (c == null) return;
    if (c.value.isStreamingImages) {
      try {
        await c.stopImageStream();
      } on CameraException {
        // Already stopping; dispose below still releases the camera.
      }
    }
    await c.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (state == AppLifecycleState.inactive) {
      _controller = null;
      if (mounted) setState(() {});
      unawaited(_releaseCamera(controller));
    } else if (state == AppLifecycleState.resumed && controller == null) {
      unawaited(_initCamera());
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _issue = _CameraIssue.noCamera);
        return;
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.veryHigh,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _issue = _CameraIssue.none;
      });
      await _startStream();
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(
        () => _issue = e.code.contains('AccessDenied')
            ? _CameraIssue.permissionDenied
            : _CameraIssue.noCamera,
      );
    }
  }

  Future<void> _startStream() async {
    final c = _controller;
    if (c == null || c.value.isStreamingImages) return;
    _stableFrames = 0;
    // Not every platform streams frames (e.g. Windows): manual capture only.
    if (c.supportsImageStreaming()) {
      await c.startImageStream(_onFrame);
    }
  }

  Future<void> _stopStream() async {
    final c = _controller;
    if (c != null && c.value.isStreamingImages) await c.stopImageStream();
  }

  Future<void> _onFrame(CameraImage image) async {
    final now = DateTime.now();
    if (!mounted ||
        _analysing ||
        _capturing ||
        now.difference(_lastFrame) < _frameInterval) {
      return;
    }
    _analysing = true;
    _lastFrame = now;
    try {
      final luma = image.planes.first;
      final count = await _scanService.countMarkers(
        luma: luma.bytes,
        width: image.width,
        height: image.height,
        bytesPerRow: luma.bytesPerRow,
      );
      if (!mounted) return;
      _stableFrames = count >= 4 ? _stableFrames + 1 : 0;
      setState(() => _markersInView = count);
      if (_stableFrames >= _stableFramesNeeded) unawaited(_capture());
    } finally {
      _analysing = false;
    }
  }

  Future<void> _capture() async {
    final c = _controller;
    if (c == null || _capturing) return;
    setState(() => _capturing = true);
    SheetReadResult? result;
    try {
      await _stopStream();
      final photo = await c.takePicture();
      result = await _scanService.readPhoto(await photo.readAsBytes());
    } on CameraException {
      result = null;
    }
    if (!mounted) return;
    setState(() => _capturing = false);

    if (result != null && result.isOk) {
      await context.push(AppRoutes.scanReview, extra: result);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.scanErrorSheetNotFound)),
      );
    }
    if (mounted) await _startStream();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = _controller;

    final Widget body;
    if (_issue != _CameraIssue.none) {
      body = _Message(
        icon: Icons.no_photography_outlined,
        text: _issue == _CameraIssue.permissionDenied
            ? l10n.scannerPermissionDenied
            : l10n.scannerNoCamera,
      );
    } else if (controller == null || !controller.value.isInitialized) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = Stack(
        fit: StackFit.expand,
        children: [
          Center(child: CameraPreview(controller)),
          IgnorePointer(child: CustomPaint(painter: _FramePainter())),
          Positioned(
            left: 16,
            right: 16,
            top: 16,
            child: _Banner(text: l10n.scannerHint, markers: _markersInView),
          ),
          if (_capturing)
            ColoredBox(
              color: Colors.black54,
              child: _Message(
                icon: null,
                text: l10n.scannerProcessing,
                light: true,
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.scannerTitle)),
      body: body,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: controller != null && !_capturing
          ? FloatingActionButton.extended(
              onPressed: _capture,
              icon: const Icon(Icons.camera_alt),
              label: Text(l10n.scannerCapture),
            )
          : null,
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.markers});

  final String text;
  final int markers;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(child: Text(text)),
            const SizedBox(width: 12),
            for (var i = 0; i < 4; i++)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.crop_square,
                  size: 18,
                  color: i < markers ? scheme.primary : scheme.outlineVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.light = false});

  final IconData? icon;
  final String text;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(color: light ? Colors.white : null);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon, size: 48)
            else
              const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center, style: style),
          ],
        ),
      ),
    );
  }
}

/// Letter-proportioned framing guide.
class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const ratio = 215.9 / 279.4;
    var h = size.height * 0.8;
    var w = h * ratio;
    if (w > size.width * 0.9) {
      w = size.width * 0.9;
      h = w / ratio;
    }
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: w,
      height: h,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(12)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white70,
    );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => false;
}
