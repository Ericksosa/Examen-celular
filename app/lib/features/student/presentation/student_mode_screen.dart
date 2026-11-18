import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../data/student_client.dart';
import '../data/student_platform.dart';
import 'join_camera.dart';
import 'student_app.dart';

/// Student mode inside the teacher's app (one app for both roles): read the
/// session QR or type the address, then the same screens as the web build
/// (Unirse → Pregunta). No ads, purchases or teacher data here (CLAUDE.md
/// rule 2): this screen and [StudentFlow] never build an ad slot.
class StudentModeScreen extends StatefulWidget {
  const StudentModeScreen({super.key, required this.onExit});

  /// Back to the teacher's welcome ("Soy maestro").
  final VoidCallback onExit;

  @override
  State<StudentModeScreen> createState() => _StudentModeScreenState();
}

class _StudentModeScreenState extends State<StudentModeScreen> {
  final _address = TextEditingController();
  StudentClient? _client;
  String? _error;

  @override
  void initState() {
    super.initState();
    StudentPlatform.init().then((_) {
      if (!mounted || _address.text.isNotEmpty) return;
      _address.text = StudentPlatform.read(StudentClient.lastAddressKey) ?? '';
    });
  }

  @override
  void dispose() {
    _address.dispose();
    _client?.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge).ignore();
    super.dispose();
  }

  /// [fromQr]: the QR must carry the session token; a typed address may not
  /// (it reconnects a student the teacher already approved).
  void _open(String text, {required bool fromQr}) {
    final l10n = context.l10n;
    final uri = StudentClient.parseAddress(text);
    if (uri == null || (fromQr && uri.fragment.isEmpty)) {
      setState(
        () =>
            _error = fromQr ? l10n.studentNotSessionQr : l10n.studentBadAddress,
      );
      return;
    }
    StudentPlatform.write(
      StudentClient.lastAddressKey,
      uri.hasPort ? '${uri.host}:${uri.port}' : uri.host,
    );
    setState(() {
      _error = null;
      _client = StudentClient.fromPage(uri, platform: 'app')..start();
    });
  }

  /// Leaving is only possible before the exam starts or after it ends.
  bool get _canLeave => switch (_client?.phase) {
    null ||
    StudentPhase.connecting ||
    StudentPhase.join ||
    StudentPhase.done ||
    StudentPhase.kicked => true,
    _ => false,
  };

  void _back() {
    final client = _client;
    if (client == null) {
      widget.onExit();
      return;
    }
    if (!_canLeave) return;
    client.dispose();
    setState(() => _client = null);
  }

  @override
  Widget build(BuildContext context) {
    final client = _client;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: client == null
          ? _connect(context)
          : ListenableBuilder(
              listenable: client,
              builder: (context, _) => StudentFlow(client: client),
            ),
    );
  }

  Widget _connect(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BlueHeader(
            title: l10n.studentJoinTitle,
            subtitle: l10n.studentJoinSubtitle,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      if (_error != null)
                        AppBanner(tone: AppTone.danger, message: _error!),
                      if (JoinCamera.available)
                        JoinCamera(onFound: (t) => _open(t, fromQr: true)),
                      if (JoinCamera.available)
                        Text(
                          l10n.studentTypeAddress,
                          style: t.label.copyWith(color: c.textMuted),
                        ),
                      AppTextField(
                        label: l10n.studentAddressLabel,
                        controller: _address,
                        hint: l10n.studentAddressHint,
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.go,
                        onSubmitted: (v) => _open(v, fromQr: false),
                        student: true,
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
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    flex: 10,
                    child: AppButton.text(
                      label: l10n.studentImTeacher,
                      onPressed: widget.onExit,
                    ),
                  ),
                  Expanded(
                    flex: 16,
                    child: AppButton(
                      label: l10n.studentConnect,
                      onPressed: () => _open(_address.text, fromQr: false),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
