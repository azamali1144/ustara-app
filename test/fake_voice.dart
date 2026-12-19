import 'package:ustara/features/common/voice_io.dart';

/// No microphone in tests: typing goes through the same agent.
class FakeVoiceIO extends VoiceIO {
  final spoken = <String>[];
  @override
  Future<bool> init() async => false;
  @override
  Future<void> speak(String text, {required String language}) async => spoken.add(text);
  @override
  Future<void> stop() async {}
  @override
  Future<void> quiet() async {}
}
