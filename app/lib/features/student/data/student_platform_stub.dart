// Neither browser nor dart:io: memory only, no events.
final Map<String, String> _memory = {};

Future<void> init() async {}
String? read(String key) => _memory[key];
void write(String key, String value) => _memory[key] = value;
void listen(void Function(String kind) onEvent) {}
void requestFullscreen() {}
Future<bool> isSplitScreen() async => false;
Future<String> lockExam() async => 'none';
Future<String> lockState() async => 'none';
Future<void> unlockExam() async {}
