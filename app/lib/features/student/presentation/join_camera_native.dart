import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../data/join_qr_decoder.dart';

/// Camera preview that reports the first QR it reads ([onFound] gets its
/// text). Frames are analysed a few times per second; cameras without a
/// frame stream (Windows) take a photo every 1.5 s instead.
class JoinCamera extends StatefulWidget {
  const JoinCamera({super.key, required this.onFound});

  final ValueChanged<String> onFound;

  static const bool available = true;

  @override
  State<JoinCamera> createState() => _JoinCameraState();
}

enum _Issue { none, permissionDenied, noCamera }

class _JoinCameraState extends State<JoinCamera> with WidgetsBindingObserver {
  CameraController? _controller;
  _Issue _issue = _Issue.none;
  bool _busy = false;
  bool _found = false;
  DateTime _last = DateTime(0);
  Timer? _photoTimer;

  static const _interval = Duration(milliseconds: 350);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_init());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _release();
    super.dispose();
  }

  void _release() {
    _photoTimer?.cancel();
    _photoTimer = null;
    final c = _controller;
    _controller = null;
    if (c == null) return;
    unawaited(() async {
      try {
        if (c.value.isStreamingImages) await c.stopImageStream();
      } on CameraException {
        // Already stopped.
      }
      await c.dispose();
    }());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _release();
      if (mounted) setState(() {});
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      unawaited(_init());
    }
  }

  Future<void> _init() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _issue = _Issue.noCamera);
        return;
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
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
        _issue = _Issue.none;
      });
      if (controller.supportsImageStreaming()) {
        await controller.startImageStream(_onFrame);
      } else {
        _photoTimer = Timer.periodic(
          const Duration(milliseconds: 1500),
          (_) => _onPhoto(),
        );
      }
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(
        () => _issue = e.code.contains('AccessDenied')
            ? _Issue.permissionDenied
            : _Issue.noCamera,
      );
    } on Object {
      // No camera plugin on this platform (or in tests): type the address.
      if (mounted) setState(() => _issue = _Issue.noCamera);
    }
  }

  Future<void> _onFrame(CameraImage image) async {
    final now = DateTime.now();
    if (_busy || _found || now.difference(_last) < _interval) return;
    _busy = true;
    _last = now;
    try {
      final luma = image.planes.first;
      _report(
        await JoinQrDecoder.fromLuma(
          luma: luma.bytes,
          width: image.width,
          height: image.height,
          bytesPerRow: luma.bytesPerRow,
        ),
      );
    } finally {
      _busy = false;
    }
  }

  Future<void> _onPhoto() async {
    final c = _controller;
    if (c == null || _busy || _found) return;
    _busy = true;
    try {
      final photo = await c.takePicture();
      _report(await JoinQrDecoder.fromPhoto(await photo.readAsBytes()));
    } on CameraException {
      // Busy camera: next tick.
    } finally {
      _busy = false;
    }
  }

  void _report(String? text) {
    if (text == null || _found || !mounted) return;
    _found = true;
    widget.onFound(text);
    // Ready for another code if the caller rejected this one.
    Future<void>.delayed(const Duration(seconds: 2), () => _found = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final controller = _controller;
    final Widget child;
    if (_issue != _Issue.none) {
      child = AppEmptyState(
        icon: AppIcons.cameraOff,
        message: _issue == _Issue.permissionDenied
            ? l10n.scannerPermissionDenied
            : l10n.scannerNoCamera,
      );
    } else if (controller == null || !controller.value.isInitialized) {
      child = const AppLoadingView();
    } else {
      final preview = controller.value.previewSize;
      child = Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: preview?.height ?? 300,
              height: preview?.width ?? 400,
              child: CameraPreview(controller),
            ),
          ),
          IgnorePointer(
            child: Center(
              child: FractionallySizedBox(
                widthFactor: 0.6,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: c.azulClaro, width: 3),
                      borderRadius: BorderRadius.circular(AppRadii.card),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Semantics(
      label: l10n.studentScanQrHint,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: ColoredBox(
          color: c.scannerBg,
          child: AspectRatio(aspectRatio: 1, child: child),
        ),
      ),
    );
  }
}
