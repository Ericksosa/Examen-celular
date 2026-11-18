import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../../live_session/domain/live_crypto.dart';
import '../../live_session/domain/live_protocol.dart';
import '../data/student_client.dart';

/// Student side of Modo Aula (web build served by the teacher's device).
/// No ads, no analytics, no advertising ids (CLAUDE.md rule 2).
class StudentApp extends StatelessWidget {
  const StudentApp({super.key, required this.client});

  final StudentClient client;

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => context.l10n.studentLiveBadge,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    debugShowCheckedModeBanner: false,
    home: ListenableBuilder(
      listenable: client,
      builder: (context, _) => StudentFlow(client: client),
    ),
  );
}

class StudentFlow extends StatelessWidget {
  const StudentFlow({super.key, required this.client});

  final StudentClient client;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (client.phase) {
      StudentPhase.connecting => _Status(
        client: client,
        message: l10n.studentConnecting,
        busy: true,
      ),
      StudentPhase.join => StudentJoinScreen(client: client),
      StudentPhase.waiting => _Status(
        client: client,
        message: l10n.studentWaitingJoin,
        busy: true,
      ),
      StudentPhase.reentry => _Status(
        client: client,
        message: l10n.studentWaitingReentry,
        icon: AppIcons.warning,
      ),
      StudentPhase.exam => StudentQuestionScreen(client: client),
      StudentPhase.done => _Status(
        client: client,
        message: l10n.studentDone,
        detail: l10n.studentDoneBody,
        icon: AppIcons.checkCircle,
      ),
      StudentPhase.kicked => _Status(
        client: client,
        message: l10n.studentKicked,
        icon: AppIcons.crossSquare,
      ),
    };
  }
}

/// Estudiante · Unirse (mocks/Estudiante · Unirse.png).
class StudentJoinScreen extends StatefulWidget {
  const StudentJoinScreen({super.key, required this.client});

  final StudentClient client;

  @override
  State<StudentJoinScreen> createState() => _StudentJoinScreenState();
}

class _StudentJoinScreenState extends State<StudentJoinScreen> {
  late final _name = TextEditingController(text: widget.client.name);
  late final _number = TextEditingController(
    text: widget.client.listNumber > 0 ? '${widget.client.listNumber}' : '',
  );
  final _code = TextEditingController();
  String? _numberError;
  String? _codeError;

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    _code.dispose();
    super.dispose();
  }

  void _join() {
    final l10n = context.l10n;
    final n = int.tryParse(_number.text.trim());
    final needsCode = widget.client.needsCode;
    final code = LiveCipher.normalizeCode(_code.text);
    setState(() {
      _numberError = n == null || n <= 0 ? l10n.studentNeedListNumber : null;
      _codeError = needsCode && code.length != LiveCode.length
          ? l10n.studentNeedCode
          : null;
    });
    if (_numberError != null || _codeError != null) return;
    widget.client.join(
      name: _name.text,
      listNumber: n!,
      code: needsCode ? code : null,
    );
  }

  String? _errorText(String? code) {
    final l10n = context.l10n;
    return switch (code) {
      LiveError.expiredToken =>
        widget.client.needsCode
            ? l10n.studentEnterCode
            : l10n.studentErrorExpired,
      StudentClient.codeRejected => l10n.studentErrorCode,
      LiveError.unknownStudent => l10n.studentErrorUnknown,
      LiveError.sessionClosed => l10n.studentErrorClosed,
      LiveError.otherNetwork => l10n.studentErrorOtherNetwork,
      LiveError.appOnly => l10n.studentErrorAppOnly,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final info = widget.client.info;
    final error = _errorText(widget.client.error);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BlueTop(client: widget.client),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (error != null) ...[
                        AppBanner(tone: AppTone.danger, message: error),
                        const SizedBox(height: 16),
                      ],
                      // No QR (typed address) or it expired: the code
                      // shown on the teacher's panel.
                      if (widget.client.needsCode) ...[
                        AppTextField(
                          label: l10n.studentCodeLabel,
                          controller: _code,
                          helper: l10n.studentCodeHelper,
                          errorText: _codeError,
                          student: true,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(8),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      AppTextField(
                        label: l10n.studentName,
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [LengthLimitingTextInputFormatter(60)],
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: l10n.studentListNumber,
                        controller: _number,
                        helper: l10n.studentListNumberHelper,
                        errorText: _numberError,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        onSubmitted: (_) => _join(),
                      ),
                      const SizedBox(height: 40),
                      for (final rule in [
                        l10n.studentRuleApproval,
                        l10n.studentRuleLeave,
                        l10n.studentRuleNoAds,
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 14,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: c.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  rule,
                                  style: t.body.copyWith(color: c.text),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: AppButton(
                label: l10n.studentJoin,
                onPressed:
                    (widget.client.needsCode
                        ? widget.client.canUseCode
                        : widget.client.connected && info.isNotEmpty)
                    ? _join
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Blue top of Unirse: dots, network, "Examen en vivo", title and numbers.
class _BlueTop extends StatelessWidget {
  const _BlueTop({required this.client});

  final StudentClient client;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final info = client.info;
    final number = t.numberOf(20).copyWith(color: c.onBrand);
    final unit = t.body.copyWith(color: c.onBrandMuted);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.brand,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.header),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: Row(
                      spacing: 3,
                      children: [
                        for (var i = 0; i < 4; i++)
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == 2 ? c.azulClaro : null,
                              border: i == 2
                                  ? null
                                  : Border.all(color: c.onBrandMuted, width: 2),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  AppIcon(
                    AppIcons.wifi,
                    size: 18,
                    color: client.connected ? c.azulClaro : c.onBrandMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    client.connected
                        ? l10n.studentClassNetwork
                        : l10n.studentConnecting,
                    style: t.caption.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.azulClaro,
                    ),
                  ),
                ],
              ),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: c.azulClaro,
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      StatusDot(color: c.azulProfundo),
                      Text(
                        l10n.studentLiveBadge,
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
                  '${info['title'] ?? ''}',
                  style: t.hero.copyWith(fontSize: 34, color: c.onBrand),
                ),
              ),
              if (info.isNotEmpty)
                Wrap(
                  spacing: 18,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${info['questions'] ?? ''} ',
                            style: number,
                          ),
                          TextSpan(
                            text: l10n.studentQuestionsCount,
                            style: unit,
                          ),
                        ],
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${info['minutes'] ?? ''} ',
                            style: number,
                          ),
                          TextSpan(text: l10n.studentMinutes, style: unit),
                        ],
                      ),
                    ),
                    Text('${info['group'] ?? ''}', style: unit),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Estudiante · Pregunta (mocks/Estudiante · Pregunta.png).
class StudentQuestionScreen extends StatelessWidget {
  const StudentQuestionScreen({super.key, required this.client});

  final StudentClient client;

  static String shortName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length < 2) return name.trim();
    return '${parts.first} ${parts[1].characters.first}.';
  }

  Future<void> _submit(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await confirmDialog(
      context,
      message: l10n.studentSubmitConfirm(
        client.answeredCount,
        client.questions.length,
      ),
      confirm: l10n.studentSubmit,
    );
    if (ok) client.submit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final total = client.questions.length;
    if (total == 0) {
      return _Status(client: client, message: l10n.studentConnecting);
    }
    final i = client.current;
    final q = client.questions[i];
    final last = i == total - 1;
    // With a limit per question, the clock shows that one.
    final left = client.clockRemaining;
    final clock =
        '${left.inMinutes.toString().padLeft(2, '0')}:'
        '${(left.inSeconds % 60).toString().padLeft(2, '0')}';
    if (client.remaining == Duration.zero &&
        client.phase == StudentPhase.exam) {
      WidgetsBinding.instance.addPostFrameCallback((_) => client.submit());
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.studentWho(
                            shortName(client.name),
                            client.listNumber,
                          ),
                          style: t.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                      if (!client.connected) ...[
                        AppIcon(AppIcons.wifi, size: 18, color: c.warning),
                        const SizedBox(width: 8),
                      ],
                      DecoratedBox(
                        decoration: ShapeDecoration(
                          color: c.azulProfundo,
                          shape: const StadiumBorder(),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              AppIcon(
                                AppIcons.timer,
                                size: 18,
                                color: c.azulClaro,
                              ),
                              Text(
                                clock,
                                style: t
                                    .numberOf(16)
                                    .copyWith(color: c.azulClaro),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!client.connected)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: AppBanner(
                      tone: AppTone.warning,
                      message: l10n.studentDisconnected,
                    ),
                  ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    children: [
                      Semantics(
                        label: '${i + 1} / $total',
                        excludeSemantics: true,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${i + 1}'.padLeft(2, '0'),
                                style: t
                                    .numberOf(64)
                                    .copyWith(color: c.text, height: 1),
                              ),
                              TextSpan(
                                text: '  / $total',
                                style: t
                                    .numberOf(22)
                                    .copyWith(color: c.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ExcludeSemantics(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (var k = 0; k < total; k++)
                              Container(
                                width: k == i ? 16 : 11,
                                height: k == i ? 16 : 11,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: k == i
                                      ? c.azulClaro
                                      : (client.answers[k] != null
                                            ? c.primary
                                            : null),
                                  border: k == i
                                      ? Border.all(
                                          color: c.azulProfundo,
                                          width: 2,
                                        )
                                      : (client.answers[k] != null
                                            ? null
                                            : Border.all(
                                                color: c.outline,
                                                width: 1.2,
                                              )),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Semantics(
                        header: true,
                        child: Text(
                          q.stem,
                          style: t.examQuestion.copyWith(color: c.text),
                        ),
                      ),
                      const SizedBox(height: 22),
                      for (final (j, o) in q.options.indexed) ...[
                        AnswerOption(
                          letter: String.fromCharCode(65 + j),
                          selected: client.answers[i] == j,
                          onTap: () => client.choose(j),
                          child: Text(o),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      if (client.saved && client.answers[i] != null)
                        Row(
                          spacing: 8,
                          children: [
                            AppIcon(
                              AppIcons.check,
                              size: 18,
                              color: c.success,
                              strokeWidth: 2.5,
                            ),
                            Text(
                              l10n.studentSaved,
                              style: t.bodySmall.copyWith(
                                fontWeight: FontWeight.w700,
                                color: c.success,
                              ),
                            ),
                          ],
                        ),
                      Row(
                        spacing: 10,
                        children: [
                          if (client.allowBack && i > 0)
                            Expanded(
                              flex: 10,
                              child: AppButton.outline(
                                label: l10n.studentPrevious,
                                onPressed: client.previous,
                              ),
                            ),
                          Expanded(
                            flex: 16,
                            child: AppButton(
                              label: last
                                  ? l10n.studentSubmit
                                  : l10n.studentNext,
                              onPressed: last
                                  ? () => _submit(context)
                                  : client.next,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Simple state screen: connecting, waiting, done…
class _Status extends StatelessWidget {
  const _Status({
    required this.client,
    required this.message,
    this.detail,
    this.icon,
    this.busy = false,
  });

  final StudentClient client;
  final String message;
  final String? detail;
  final AppIconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 18,
                children: [
                  if (busy)
                    const CircularProgressIndicator()
                  else if (icon != null)
                    AppIcon(icon!, size: 56, color: c.primary),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: t.section.copyWith(color: c.text),
                  ),
                  if (detail != null)
                    Text(
                      detail!,
                      textAlign: TextAlign.center,
                      style: t.body.copyWith(color: c.textMuted),
                    ),
                  if (!client.connected &&
                      client.phase != StudentPhase.done &&
                      client.phase != StudentPhase.connecting)
                    AppBanner(
                      tone: AppTone.warning,
                      message: context.l10n.studentDisconnected,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
