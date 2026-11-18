import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/widgets/async_state.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../exams/data/exams_repository.dart';
import '../../subscription/domain/entitlements.dart';
import '../data/live_controller.dart';
import '../domain/live_protocol.dart';
import '../domain/live_room.dart';
import '../server/live_server.dart';

/// Modo Aula · Panel del maestro (mocks/Modo Aula · Panel del maestro
/// (PC).png): setup first (time, going back), then the live panel with the
/// rotating QR, approvals and the semaphore of every student.
class LivePanelScreen extends ConsumerStatefulWidget {
  const LivePanelScreen({super.key, required this.examId, this.controller});

  final String examId;

  /// An already running session (screenshots and tests).
  final LiveController? controller;

  @override
  ConsumerState<LivePanelScreen> createState() => _LivePanelScreenState();
}

class _LivePanelScreenState extends ConsumerState<LivePanelScreen>
    with WidgetsBindingObserver {
  static const List<int> _durations = [15, 30, 45, 60, 90];

  /// Seconds per question (null: no limit).
  static const List<int?> _perQuestion = [null, 30, 60, 120];

  int _minutes = 45;
  bool _allowBack = false;
  bool _appOnly = false;
  int? _secondsPerQuestion;
  bool _starting = false;
  String? _error;
  List<String>? _addresses;
  LiveController? _live;

  /// When the app left the screen during the exam, and for how long it was
  /// away the last time (shown as a warning when it comes back).
  DateTime? _awaySince;
  Duration? _wasAway;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _live = widget.controller;
    if (_live != null) _keepScreenOn(true);
    LiveServer.localAddresses().then((a) {
      if (mounted) setState(() => _addresses = a);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _live?.dispose();
    _keepScreenOn(false);
    super.dispose();
  }

  /// On phones the system may cut a server that is not on screen: warn the
  /// teacher when they come back. (Desktop keeps serving when minimized.)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final phone =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (_live == null || !phone) return;
    switch (state) {
      case AppLifecycleState.hidden ||
          AppLifecycleState.paused ||
          AppLifecycleState.detached:
        _awaySince ??= DateTime.now();
      case AppLifecycleState.resumed:
        final since = _awaySince;
        if (since != null) {
          setState(() {
            _wasAway = DateTime.now().difference(since);
            _awaySince = null;
          });
        }
      case AppLifecycleState.inactive:
        // A dialog or the notification shade: still on screen.
        break;
    }
  }

  /// The phone must not sleep while it serves the exam (Android and iOS
  /// may stop a server that goes to the background).
  static void _keepScreenOn(bool on) {
    try {
      (on ? WakelockPlus.enable() : WakelockPlus.disable()).ignore();
    } on Object {
      // Not available on this platform (tests): nothing to do.
    }
  }

  Future<void> _start() async {
    final l10n = context.l10n;
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      final live = await LiveController.start(
        db: ref.read(appDatabaseProvider),
        examId: widget.examId,
        duration: Duration(minutes: _minutes),
        allowBack: _allowBack && _secondsPerQuestion == null,
        appOnly: _appOnly,
        secondsPerQuestion: _secondsPerQuestion,
        trueLabel: l10n.questionTrue,
        falseLabel: l10n.questionFalse,
      );
      if (!mounted) {
        live.dispose();
        return;
      }
      _keepScreenOn(true);
      setState(() => _live = live);
    } on Object catch (e) {
      if (mounted) setState(() => _error = l10n.liveStartError('$e'));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _end() async {
    final l10n = context.l10n;
    final ok = await confirmDialog(
      context,
      message: l10n.liveEndConfirm,
      confirm: l10n.liveEnd,
    );
    final live = _live;
    if (!ok || live == null) return;
    await live.end();
    if (!mounted) return;
    setState(() => _live = null);
    _keepScreenOn(false);
    context.pushReplacement(AppRoutes.examResults(widget.examId));
  }

  @override
  Widget build(BuildContext context) {
    final live = _live;
    if (live == null) return _setup(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _end();
      },
      child: ListenableBuilder(
        listenable: live,
        builder: (context, _) => _Panel(
          live: live,
          wasAway: _wasAway,
          onDismissAway: () => setState(() => _wasAway = null),
          onEnd: _end,
          onExtend: () => live.server.extend(const Duration(minutes: 5)),
        ),
      ),
    );
  }

  Widget _setup(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final examAsync = ref.watch(examByIdProvider(widget.examId));
    final gate = asyncGate(
      context,
      examAsync,
      onRetry: () => ref.invalidate(examByIdProvider(widget.examId)),
    );
    if (gate != null) return gate;
    final exam = examAsync.value;
    final noNetwork = _addresses != null && _addresses!.isEmpty;
    return Scaffold(
      appBar: AppTopBar(title: l10n.liveSetupTitle, subtitle: exam?.title),
      bottomNavigationBar: AppFooterBar(
        children: [
          AppButton(
            label: _starting ? l10n.liveStarting : l10n.liveOpen,
            icon: AppIcons.wifi,
            onPressed: _starting || exam == null ? null : _start,
          ),
        ],
      ),
      body: AppListBody(
        children: [
          const SizedBox(height: AppSpacing.s4),
          Text(l10n.liveSetupBody, style: t.body.copyWith(color: c.text)),
          const SizedBox(height: AppSpacing.s16),
          if (noNetwork) ...[
            AppBanner(tone: AppTone.warning, message: l10n.liveNoNetwork),
            const SizedBox(height: AppSpacing.s16),
          ],
          if (_error != null) ...[
            AppBanner(tone: AppTone.danger, message: _error!),
            const SizedBox(height: AppSpacing.s16),
          ],
          AppFieldLabel(l10n.liveDuration),
          const SizedBox(height: AppSpacing.s8),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final m in _durations)
                AppSegmentPill(
                  label: l10n.liveMinutes(m),
                  height: 40,
                  selected: _minutes == m,
                  onTap: () => setState(() => _minutes = m),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          AppFieldLabel(l10n.livePerQuestion),
          const SizedBox(height: AppSpacing.s8),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final s in _perQuestion)
                AppSegmentPill(
                  label: switch (s) {
                    null => l10n.livePerQuestionNone,
                    < 60 => l10n.liveSeconds(s),
                    _ => l10n.liveMinutesShort(s ~/ 60),
                  },
                  height: 40,
                  selected: _secondsPerQuestion == s,
                  onTap: () => setState(() => _secondsPerQuestion = s),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                AppSwitchRow(
                  title: l10n.liveAllowBack,
                  detail: _secondsPerQuestion == null
                      ? l10n.liveAllowBackDetail
                      : l10n.livePerQuestionNoBack,
                  value: _allowBack && _secondsPerQuestion == null,
                  onChanged: _secondsPerQuestion == null
                      ? (v) => setState(() => _allowBack = v)
                      : null,
                ),
                AppSwitchRow(
                  title: l10n.liveAppOnly,
                  detail: l10n.liveAppOnlyDetail,
                  value: _appOnly,
                  onChanged: (v) => setState(() => _appOnly = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          AppBanner(message: l10n.liveKeepOpen),
        ],
      ),
    );
  }
}

String _ago(BuildContext context, Duration d) {
  final l10n = context.l10n;
  return d.inSeconds < 60
      ? l10n.liveSeconds(d.inSeconds)
      : l10n.liveMinutesShort(d.inMinutes);
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.live,
    required this.onEnd,
    required this.onExtend,
    this.wasAway,
    this.onDismissAway,
  });

  final LiveController live;

  /// The app was in the background this long (warning until dismissed).
  final Duration? wasAway;
  final VoidCallback? onDismissAway;
  final VoidCallback onEnd;
  final VoidCallback onExtend;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final room = live.room;
    final now = DateTime.now();
    final inRoom = room.inRoom;
    final lights = [for (final s in inRoom) room.light(s, now).$1];
    int count(LiveLight l) => lights.where((x) => x == l).length;

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _QrCard(live: live),
        if (room.pending.isNotEmpty) _PendingCard(live: live, now: now),
        if (live.maybeIsolated)
          Semantics(
            liveRegion: true,
            child: AppBanner(
              tone: AppTone.warning,
              title: context.l10n.liveIsolationTitle,
              message: context.l10n.liveIsolationBody,
            ),
          )
        else
          _NetworkNote(),
      ],
    );
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _Counts(
          green: count(LiveLight.green),
          yellow: count(LiveLight.yellow),
          red: count(LiveLight.red),
        ),
        _Grid(live: live, now: now),
      ],
    );

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(live: live, onEnd: onEnd, onExtend: onExtend),
          if (wasAway case final away?)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                16,
                AppSpacing.gutter,
                0,
              ),
              child: Semantics(
                liveRegion: true,
                child: AppBanner(
                  tone: AppTone.warning,
                  title: context.l10n.liveWasAway(_ago(context, away)),
                  message: context.l10n.liveWasAwayBody,
                  action: AppButton.text(
                    label: context.l10n.ok,
                    onPressed: onDismissAway,
                  ),
                ),
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= AppSizes.expandedMin;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 44 : AppSpacing.gutter,
                    wide ? 38 : 16,
                    wide ? 44 : AppSpacing.gutter,
                    24,
                  ),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 40,
                          children: [
                            SizedBox(width: 360, child: left),
                            Expanded(child: right),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [left, right],
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.live,
    required this.onEnd,
    required this.onExtend,
  });

  final LiveController live;
  final VoidCallback onEnd;
  final VoidCallback onExtend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final left = live.remaining;
    final clock =
        '${left.inMinutes.toString().padLeft(2, '0')}:'
        '${(left.inSeconds % 60).toString().padLeft(2, '0')}';
    final details = [
      if (live.groupSubject.isNotEmpty) live.groupSubject,
      if (live.groupName.isNotEmpty) live.groupName,
      live.room.allowBack ? l10n.liveRulesBack : l10n.liveRules,
    ].join(' · ');

    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(
            color: c.azulClaro,
            shape: const StadiumBorder(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                StatusDot(color: c.azulProfundo),
                Text(
                  l10n.liveBadge,
                  style: t.caption.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.azulProfundo,
                  ),
                ),
              ],
            ),
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            live.exam.title,
            style: t.hero.copyWith(color: c.onBrand, fontSize: 30),
          ),
        ),
        Text(details, style: t.bodySmall.copyWith(color: c.onBrandMuted)),
      ],
    );
    final actions = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: false,
              child: Text(
                clock,
                style: t.numberOf(58).copyWith(color: c.azulClaro, height: 1),
              ),
            ),
            Text(
              l10n.liveRemaining,
              style: t.bodySmall.copyWith(color: c.onBrandMuted),
            ),
          ],
        ),
        OutlinedButton(
          onPressed: onExtend,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: c.onBrand,
            side: BorderSide(color: c.onBrandMuted.withValues(alpha: 0.6)),
            minimumSize: const Size(0, 56),
            padding: const EdgeInsets.symmetric(horizontal: 22),
            shape: const StadiumBorder(),
            textStyle: t.label.copyWith(fontWeight: FontWeight.w700),
          ),
          child: Text(l10n.liveAddTime),
        ),
        FilledButton(
          onPressed: onEnd,
          style: FilledButton.styleFrom(
            backgroundColor: c.danger,
            foregroundColor: c.onDanger,
            minimumSize: const Size(0, 56),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            shape: const StadiumBorder(),
            textStyle: t.label.copyWith(fontWeight: FontWeight.w700),
          ),
          child: Text(l10n.liveEnd),
        ),
      ],
    );
    return ColoredBox(
      color: c.brand,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 22),
          child: LayoutBuilder(
            builder: (context, box) => box.maxWidth >= 760
                ? Row(
                    children: [
                      Expanded(child: title),
                      actions,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [title, actions],
                  ),
          ),
        ),
      ),
    );
  }
}

/// White card with corner brackets, the rotating QR and the address.
class _QrCard extends StatelessWidget {
  const _QrCard({required this.live});

  final LiveController live;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: CustomPaint(
        painter: _Brackets(c.text),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
          child: Column(
            spacing: 14,
            children: [
              Text(
                l10n.liveScanToJoin,
                style: t.section.copyWith(fontSize: 22, color: c.text),
              ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(6),
                child: AppQrCode(
                  data: live.joinUrl,
                  size: 220,
                  semanticLabel: l10n.liveScanToJoin,
                ),
              ),
              // Typed entry (no camera): the address and the short code.
              Text(
                l10n.liveTypeCode,
                textAlign: TextAlign.center,
                style: t.bodySmall.copyWith(color: c.textMuted),
              ),
              Tooltip(
                message: l10n.liveOtherAddress,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: live.addresses.length > 1 ? live.nextAddress : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      live.host,
                      style: t.numberOf(22).copyWith(color: c.text),
                    ),
                  ),
                ),
              ),
              Semantics(
                label:
                    '${l10n.studentCodeLabel}: ${live.code.split('').join(' ')}',
                excludeSemantics: true,
                child: SelectableText(
                  '${live.code.substring(0, 3)} ${live.code.substring(3)}',
                  style: t
                      .numberOf(34)
                      .copyWith(color: c.primary, letterSpacing: 4),
                ),
              ),
              Text(
                l10n.liveCodeNote,
                textAlign: TextAlign.center,
                style: t.bodySmall.copyWith(color: c.textMuted),
              ),
              Text(
                l10n.liveQrNote,
                textAlign: TextAlign.center,
                style: t.bodySmall.copyWith(color: c.textMuted),
              ),
              AppProgressBar(
                value: live.tokenAge,
                semanticLabel: l10n.liveQrNote,
                semanticValue: '',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Brackets extends CustomPainter {
  _Brackets(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    const l = 34.0;
    final w = size.width;
    final h = size.height;
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, l)
          ..lineTo(0, 0)
          ..lineTo(l, 0),
        p,
      )
      ..drawPath(
        Path()
          ..moveTo(w - l, 0)
          ..lineTo(w, 0)
          ..lineTo(w, l),
        p,
      )
      ..drawPath(
        Path()
          ..moveTo(0, h - l)
          ..lineTo(0, h)
          ..lineTo(l, h),
        p,
      )
      ..drawPath(
        Path()
          ..moveTo(w - l, h)
          ..lineTo(w, h)
          ..lineTo(w, h - l),
        p,
      );
  }

  @override
  bool shouldRepaint(_Brackets old) => old.color != color;
}

class _PendingCard extends ConsumerWidget {
  const _PendingCard({required this.live, required this.now});

  final LiveController live;
  final DateTime now;

  /// Free plan: up to `maxStudentsPerExam` students in the room; a new
  /// entry beyond that opens the plans (re-entries are always allowed).
  void _approve(BuildContext context, WidgetRef ref, LiveStudent s) {
    final max = ref.read(entitlementsProvider).maxStudentsPerExam;
    final admitted = live.room.inRoom.length;
    if (!s.wantsReentry && max != null && admitted >= max) {
      context.push(
        AppRoutes.plans,
        extra: context.l10n.plansReasonStudents(max),
      );
      return;
    }
    live.server.approve(s.roster.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final pending = live.room.pending;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.livePendingTitle(pending.length),
              style: t.section.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: c.text,
              ),
            ),
          ),
          for (final s in pending)
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          s.roster.name,
                          style: t.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                        Text(
                          s.wantsReentry
                              ? l10n.livePendingReentry(
                                  s.roster.listNumber,
                                  _ago(context, now.difference(s.since)),
                                )
                              : l10n.livePendingJoin(
                                  s.roster.listNumber,
                                  (s.platform == 'app'
                                          ? l10n.livePlatformApp
                                          : l10n.livePlatformWeb)
                                      .toLowerCase(),
                                ),
                          style: t.bodySmall.copyWith(
                            fontWeight: s.wantsReentry
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: s.wantsReentry
                                ? c.onWarningContainer
                                : c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppCircleIconButton(
                  icon: AppIcons.close,
                  bordered: true,
                  tooltip: l10n.liveReject,
                  onPressed: () =>
                      live.server.reject(s.roster.id, kick: s.wantsReentry),
                ),
                AppButton(
                  compact: true,
                  label: s.wantsReentry ? l10n.liveAllow : l10n.liveApprove,
                  onPressed: () => _approve(context, ref, s),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _NetworkNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        AppIcon(AppIcons.wifi, size: 18, color: c.textMuted),
        Expanded(
          child: Text(
            context.l10n.liveNetworkNote,
            style: context.type.bodySmall.copyWith(color: c.textMuted),
          ),
        ),
      ],
    );
  }
}

class _Counts extends StatelessWidget {
  const _Counts({required this.green, required this.yellow, required this.red});

  final int green;
  final int yellow;
  final int red;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    Widget item(int n, String label, AppIconData icon, Color color) =>
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$n', style: t.numberOf(52).copyWith(color: color)),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  AppIcon(icon, size: 18, color: color),
                  Text(
                    label,
                    style: t.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
    return Wrap(
      spacing: 44,
      runSpacing: 12,
      children: [
        item(green, l10n.liveCountGreen, AppIcons.checkCircle, c.success),
        item(yellow, l10n.liveCountYellow, AppIcons.warning, c.warning),
        item(red, l10n.liveCountRed, AppIcons.crossSquare, c.danger),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.live, required this.now});

  final LiveController live;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final room = live.room;
    final students = room.inRoom;
    if (students.isEmpty) {
      return AppCard(
        child: Text(
          l10n.liveNobodyYet,
          style: t.body.copyWith(color: c.textMuted),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final cols = (box.maxWidth / 230).floor().clamp(1, 4);
        const gap = 16.0;
        final w = (box.maxWidth - gap * (cols - 1)) / cols;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final s in students)
                  SizedBox(
                    width: w,
                    child: _StudentCard(student: s, room: room, now: now),
                  ),
              ],
            ),
            Text(
              l10n.liveGridNote(students.length, room.roster.length),
              style: t.bodySmall.copyWith(color: c.textMuted),
            ),
          ],
        );
      },
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard({
    required this.student,
    required this.room,
    required this.now,
  });

  final LiveStudent student;
  final LiveRoom room;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final s = student;
    final (light, issue, since) = room.light(s, now);
    // PLAN 2.7: when the native lock failed, the card says so ("App sin
    // bloqueo"); the semaphore keeps working the same.
    final platform = s.platform != 'app'
        ? l10n.livePlatformWeb
        : s.lock == null || s.lock == LiveLock.on
        ? l10n.livePlatformApp
        : l10n.livePlatformAppNoLock;
    final ago = _ago(context, since);
    final (detail, color, bg, icon) = switch (light) {
      LiveLight.green => (
        s.status == LiveStatus.done
            ? l10n.liveSubmitted(platform)
            : l10n.liveProgress(platform, s.answered, s.questionCount),
        c.success,
        c.surface,
        AppIcons.checkCircle,
      ),
      LiveLight.yellow => (
        issue == LiveIssue.noSignal
            ? l10n.liveNoSignal(ago)
            : l10n.liveLeftAgo(ago),
        c.warning,
        c.warningContainer,
        AppIcons.warning,
      ),
      LiveLight.red => (
        issue == LiveIssue.noSignal
            ? l10n.liveNoSignal(ago)
            : l10n.liveChangedApp(ago),
        c.danger,
        c.dangerContainer,
        AppIcons.crossSquare,
      ),
    };
    final alert = light != LiveLight.green;
    final progress = s.status == LiveStatus.done
        ? 1.0
        : (s.questionCount == 0 ? 0.0 : s.answered / s.questionCount);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: alert ? color : c.outlineSubtle,
            width: alert ? 2.5 : AppSizes.borderThin,
          ),
          boxShadow: alert ? null : AppShadows.card(c),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Row(
              spacing: 12,
              children: [
                CodeBubble('${s.roster.listNumber}'),
                Expanded(
                  child: Text(
                    s.roster.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.body.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
                AppIcon(icon, size: 24, color: color),
              ],
            ),
            Text(
              detail,
              style: t.bodySmall.copyWith(
                fontSize: 15,
                fontWeight: alert ? FontWeight.w700 : FontWeight.w400,
                color: alert
                    ? (light == LiveLight.red ? c.danger : c.onWarningContainer)
                    : c.textMuted,
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.full),
              child: SizedBox(
                height: 7,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: c.surfaceVariant),
                    FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: progress.clamp(0, 1),
                      child: ColoredBox(color: color),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
