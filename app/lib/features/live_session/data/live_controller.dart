import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../../core/database/app_database.dart';
import '../../exams/data/exam_versions_repository.dart';
import '../../exams/data/exams_repository.dart';
import '../../exams/domain/exam_enums.dart';
import '../../grading/data/submissions_repository.dart';
import '../../print/domain/sheet_qr_payload.dart' show ExamVersion;
import '../../question_bank/data/questions_repository.dart';
import '../../question_bank/domain/markup.dart';
import '../../question_bank/domain/question_draft.dart';
import '../domain/live_network.dart';
import '../domain/live_protocol.dart';
import '../domain/live_room.dart';
import '../server/live_server.dart';
import 'live_tables.dart';

/// Where the student web build lives inside the app (tool/build_student_web).
const String studentWebAssets = 'assets/student_web';

/// Reads a file of the bundled student web build.
Future<List<int>?> bundledStudentAsset(String path) async {
  try {
    // The build is stored flat: "canvaskit/x.wasm" -> "canvaskit__x.wasm".
    final flat = path.replaceAll('/', '__');
    final data = await rootBundle.load('$studentWebAssets/$flat');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } on Object {
    return null;
  }
}

/// A live exam on the teacher's device: builds each version's questions,
/// runs the [LiveServer] and stores answers (as `submissions`, origin
/// `live`) and integrity events. The panel listens to it.
class LiveController extends ChangeNotifier {
  LiveController._(
    this._db, {
    required this.exam,
    required this.groupName,
    required this.groupSubject,
    required this.sessionId,
    required this.addresses,
  });

  final AppDatabase _db;
  final Exam exam;
  final String groupName;
  final String groupSubject;
  final String sessionId;

  /// Private IPv4 addresses of this device; the first goes in the QR.
  final List<String> addresses;
  late final LiveServer server;
  Timer? _tick;
  Future<void> _writes = Future.value();
  DateTime? _tokenAt;

  LiveRoom get room => server.room;

  /// Address students type or scan.
  String get host =>
      '${addresses.isEmpty ? '127.0.0.1' : addresses[_address % addresses.length]}'
      ':${server.port}';
  int _address = 0;

  /// Shows the next address of this device (when it has several networks
  /// and the first one is not the classroom's).
  void nextAddress() {
    _address++;
    notifyListeners();
  }

  final DateTime _openedAt = DateTime.now();

  /// Nobody reached the server for a while: the network may isolate
  /// clients (VISION §6). The panel recommends a hotspot or a router.
  bool get maybeIsolated => LiveNetwork.maybeIsolated(
    open: DateTime.now().difference(_openedAt),
    hasAddress: addresses.isNotEmpty,
    visitors: server.visitors,
  );

  /// Code to type by hand with the address (rotates every minute).
  String get code => room.code;

  /// The token goes after "#": browsers never send it on the network.
  String get joinUrl => 'http://$host/s#${room.token}';

  /// 0..1: how much of the token's 10 s has passed.
  double get tokenAge {
    final at = _tokenAt ?? DateTime.now();
    return (DateTime.now().difference(at).inMilliseconds / 10000).clamp(0, 1);
  }

  Duration get remaining {
    final d = room.endsAt.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  static Future<LiveController> start({
    required AppDatabase db,
    required String examId,
    required Duration duration,
    required bool allowBack,
    bool appOnly = false,
    int? secondsPerQuestion,
    required String trueLabel,
    required String falseLabel,
    StudentAsset? asset = bundledStudentAsset,
    int port = 8080,
  }) async {
    final exams = ExamsRepository(db);
    final exam = (await exams.getExam(examId))!;
    final items = await exams.getItems(examId);
    final plans = await ExamVersionsRepository(db).sync(examId);
    final group = await (db.select(
      db.groups,
    )..where((g) => g.id.equals(exam.groupId))).getSingleOrNull();
    final students =
        await (db.select(db.students)..where(
              (s) => s.groupId.equals(exam.groupId) & s.deletedAt.isNull(),
            ))
            .get();

    final byId = {for (final i in items) i.examQuestion.id: i};
    final questions = <ExamVersion, List<LiveQuestion>>{
      for (final p in plans)
        p.version: [
          for (final id in p.questionOrder)
            () {
              final d = QuestionsRepository.toDraft(byId[id]!.question);
              final text = {
                for (final o in d.options)
                  o.id: d.type == QuestionType.trueFalse
                      ? (o.id == TrueFalseIds.trueId ? trueLabel : falseLabel)
                      : Markup.plain(o.text),
              };
              return LiveQuestion(
                stem: Markup.plain(d.stem),
                options: [for (final o in p.optionOrders[id]!) text[o] ?? ''],
              );
            }(),
        ],
    };

    final session = await db
        .into(db.liveSessions)
        .insertReturning(
          LiveSessionsCompanion.insert(
            examId: examId,
            durationSeconds: duration.inSeconds,
            allowBack: Value(allowBack),
          ),
        );
    final controller = LiveController._(
      db,
      exam: exam,
      groupName: group?.name ?? '',
      groupSubject: group?.subjectArea ?? '',
      sessionId: session.id,
      addresses: await LiveServer.localAddresses(),
    );
    final room = LiveRoom(
      roster: [
        for (final s in students)
          RosterStudent(id: s.id, name: s.name, listNumber: s.listNumber),
      ],
      versionCount: plans.length,
      questionCount: items.length,
      duration: duration,
      startedAt: session.startedAt,
      allowBack: allowBack,
      appOnly: appOnly,
      secondsPerQuestion: secondsPerQuestion,
    );
    controller.server = LiveServer(
      room: room,
      asset: asset,
      info: {
        'title': exam.title,
        'group': group?.name ?? '',
        'questions': items.length,
        'minutes': duration.inMinutes,
      },
      questionsFor: (v) => questions[v] ?? const [],
      onAnswers: controller._saveAnswers,
      onEvent: controller._logEvent,
      onChange: controller._changed,
      classroomAddresses: controller.addresses,
    );
    await controller.server.start(port: port);
    controller._tokenAt = DateTime.now();
    var lastToken = room.token;
    controller._tick = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (room.token != lastToken) {
        lastToken = room.token;
        controller._tokenAt = DateTime.now();
      }
      controller.notifyListeners();
    });
    if (exam.status == ExamStatus.draft) {
      await exams.setStatus(examId, ExamStatus.ready);
    }
    return controller;
  }

  void _changed() => notifyListeners();

  void _saveAnswers(LiveStudent s) {
    final answers = [...s.answers];
    _writes = _writes.then(
      (_) => SubmissionsRepository(_db).saveLive(
        examId: exam.id,
        version: s.version,
        studentId: s.roster.id,
        answers: answers,
      ),
    );
  }

  void _logEvent(LiveStudent s, String kind) {
    _writes = _writes.then(
      (_) => _db
          .into(_db.integrityEvents)
          .insert(
            IntegrityEventsCompanion.insert(
              sessionId: sessionId,
              studentId: Value(s.roster.id),
              kind: kind,
            ),
          ),
    );
  }

  /// Ends the exam: students are told, answers are already saved.
  Future<void> end() async {
    server.end();
    for (final s in room.students.values) {
      if (s.answered > 0) _saveAnswers(s);
    }
    await _writes;
    await (_db.update(
      _db.liveSessions,
    )..where((l) => l.id.equals(sessionId))).write(
      LiveSessionsCompanion(
        status: const Value(LiveSessionStatus.ended),
        endedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await ExamsRepository(_db).setStatus(exam.id, ExamStatus.graded);
    // Let the "ended" message reach everyone before closing.
    await Future<void>.delayed(const Duration(seconds: 1));
    await _shutdown();
  }

  Future<void> _shutdown() async {
    _tick?.cancel();
    _tick = null;
    await server.stop();
  }

  @override
  void dispose() {
    unawaited(_shutdown());
    super.dispose();
  }
}
