import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../exams/domain/exam_enums.dart';
import '../../grading/data/submissions_repository.dart';
import '../domain/bubble_classifier.dart';
import '../../../core/widgets/design_system.dart';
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

  /// QR of the last sheet handled: the same sheet still in front of the
  /// camera is not read again.
  String? _lastQr;
  bool _torch = false;

  /// Torch only where the camera plugin supports it (phones).
  bool get _canTorch =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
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

  Future<void> _toggleTorch() async {
    final c = _controller;
    if (c == null) return;
    try {
      await c.setFlashMode(_torch ? FlashMode.off : FlashMode.torch);
      if (mounted) setState(() => _torch = !_torch);
    } on CameraException {
      // No torch on this camera: nothing to do.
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

    if (result != null && result.isOk && result.qr?.encode() == _lastQr) {
      // Same sheet still there: wait for the next one.
      await Future<void>.delayed(const Duration(milliseconds: 800));
    } else if (result != null && result.isOk) {
      await _save(result);
      _lastQr = result.qr?.encode();
    } else {
      showAppMessage(context, context.l10n.scanErrorSheetNotFound);
    }
    if (mounted) await _startStream();
  }

  /// Grades and stores the sheet. Doubtful marks go through Revisión first;
  /// leaving it without finishing discards the sheet.
  Future<void> _save(SheetReadResult result) async {
    final qr = result.qr;
    if (qr == null) return;
    final doubtful = [
      for (final (i, a) in result.answers.indexed)
        if (a.isDoubtful) i,
    ];
    List<int?>? answers = [
      for (final a in result.answers)
        a.state == QuestionState.multiple ? null : a.selected,
    ];
    if (doubtful.isNotEmpty) {
      answers = await context.push<List<int?>>(
        AppRoutes.scanReview,
        extra: result,
      );
    }
    if (answers == null || !mounted) return;
    final repo = ref.read(submissionsRepositoryProvider);
    final l10n = context.l10n;

    // Already corrected: ask before replacing it.
    final before = await repo.alreadyScanned(qr);
    if (before != null && mounted) {
      final ok = await confirmDialog(
        context,
        message: l10n.scanAlreadyScanned(
          before.studentName ?? l10n.resultsExtraSheet,
          ExamScoring.format(before.grade),
        ),
        confirm: l10n.scanReplace,
      );
      if (!ok || !mounted) return;
    }

    // Blank extra sheet: whose is it?
    String? assignTo;
    if (qr.studentId.startsWith('extra-') && mounted) {
      final students = await repo.studentsToAssign(qr.examId);
      if (!mounted) return;
      if (students.isNotEmpty) {
        final picked = await showChoiceSheet<String>(
          context,
          title: l10n.scanWhoseSheet,
          selected: null,
          options: [
            for (final s in students) (s.id, '${s.listNumber} · ${s.name}'),
          ],
        );
        if (picked == null || !mounted) return;
        assignTo = picked.value;
      }
    }

    final saved = await repo.saveScan(
      qr: qr,
      answers: answers,
      doubtful: doubtful,
      assignTo: assignTo,
      image: result.sheetJpeg,
    );
    if (!mounted) return;
    final grade = ExamScoring.format(saved.grade);
    final scale = ExamScoring.format(saved.scale);
    final message = switch (saved.error) {
      SaveScanError.examNotFound => l10n.scanExamNotFound,
      SaveScanError.versionNotPrinted => l10n.scanVersionNotPrinted,
      null =>
        saved.studentName == null
            ? l10n.scanSavedExtra(grade, scale)
            : l10n.scanSaved(saved.studentName!, grade, scale),
    };
    showAppMessage(
      context,
      saved.replaced ? l10n.scanReplaced(message) : message,
    );
  }

  @override
  Widget build(BuildContext context) {
    // The scanner always uses its dark theme (DESIGN.md §6).
    return Theme(
      data: AppTheme.dark(),
      child: Builder(builder: _buildDark),
    );
  }

  Widget _buildDark(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final controller = _controller;
    final ready =
        _issue == _CameraIssue.none &&
        controller != null &&
        controller.value.isInitialized;

    final Widget viewfinder;
    if (_issue != _CameraIssue.none) {
      viewfinder = AppEmptyState(
        icon: AppIcons.cameraOff,
        message: _issue == _CameraIssue.permissionDenied
            ? l10n.scannerPermissionDenied
            : l10n.scannerNoCamera,
      );
    } else if (!ready) {
      viewfinder = const AppLoadingView();
    } else {
      viewfinder = Stack(
        fit: StackFit.expand,
        children: [
          Center(child: CameraPreview(controller)),
          const IgnorePointer(child: _SheetGuide()),
          if (_capturing)
            ColoredBox(
              color: c.scannerBg.withValues(alpha: 0.8),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: c.azulClaro),
                    const SizedBox(height: AppSpacing.s16),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        l10n.scannerProcessing,
                        style: t.section.copyWith(color: c.onBrand),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: c.scannerBg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  spacing: AppSpacing.s12,
                  children: [
                    AppCircleIconButton(
                      icon: AppIcons.close,
                      tooltip: l10n.scannerClose,
                      onBrand: true,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.scannerTitle,
                              style: t.appBarTitle.copyWith(
                                color: c.onBrand,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            l10n.scannerSubtitle,
                            style: t.bodySmall.copyWith(
                              fontSize: 13,
                              color: c.onBrandMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (ready && _canTorch)
                      AppCircleIconButton(
                        icon: AppIcons.flash,
                        tooltip: l10n.scannerFlash,
                        onBrand: true,
                        onPressed: _toggleTorch,
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: ColoredBox(
                      color: c.scannerViewfinder,
                      child: Column(
                        children: [
                          Expanded(child: viewfinder),
                          if (ready)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                24,
                              ),
                              child: Column(
                                spacing: AppSpacing.s8,
                                children: [
                                  Text(
                                    l10n.scannerHint,
                                    textAlign: TextAlign.center,
                                    style: t.label.copyWith(color: c.onBrand),
                                  ),
                                  _MarkerDots(count: _markersInView),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              AppContent(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(2, 20, 2, 16),
                  child: AppButton.light(
                    label: l10n.scannerCapture,
                    icon: AppIcons.scan,
                    expand: true,
                    onPressed: ready && !_capturing ? _capture : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How many of the 4 corner markers are in view: one dot per corner.
class _MarkerDots extends StatelessWidget {
  const _MarkerDots({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      label: context.l10n.scannerMarkers(count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 4; i++)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.s4),
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < count ? c.azulClaro : Colors.transparent,
                  border: Border.all(
                    color: c.azulClaro,
                    width: AppSizes.border,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Letter-proportioned framing guide: the sheet's scan corners in azulClaro.
class _SheetGuide extends StatelessWidget {
  const _SheetGuide();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const ratio = 215.9 / 279.4;
        var h = constraints.maxHeight * 0.86;
        var w = h * ratio;
        if (w > constraints.maxWidth * 0.9) {
          w = constraints.maxWidth * 0.9;
          h = w / ratio;
        }
        return Center(
          child: SizedBox(
            width: w,
            height: h,
            child: const ScanCorners(
              color: ScanCornerColor.azulClaro,
              length: 40,
              stroke: 4,
              inset: 0,
              child: SizedBox.expand(),
            ),
          ),
        );
      },
    );
  }
}
