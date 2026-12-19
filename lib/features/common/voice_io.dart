import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// The phone's own speech recognition and voice, behind one small class so
/// tests can swap it. Everything fails quietly: a phone without Google
/// speech still has the typing box and the recorder.
class VoiceIO {
  final SpeechToText _stt = SpeechToText();
  FlutterTts? _tts;
  bool? _available;
  String? _urduLocale;

  /// True when on-device speech recognition works on this phone.
  Future<bool> init() async {
    if (_available != null) return _available!;
    try {
      _available = await _stt.initialize(onError: (_) {}, onStatus: (_) {}).timeout(const Duration(seconds: 5));
      if (_available!) {
        final locales = await _stt.locales();
        _urduLocale = locales.map((l) => l.localeId).where((id) => id.toLowerCase().startsWith('ur')).firstOrNull;
      }
    } catch (_) {
      _available = false;
    }
    return _available!;
  }

  /// Listens until the speaker pauses. [onWords] gets the words so far and
  /// whether they are final.
  Future<void> listen({required String language, required void Function(String words, bool done) onWords}) async {
    if (!await init()) return;
    final localeId = language == 'ur' ? (_urduLocale ?? 'ur_PK') : 'en_US';
    try {
      await _stt.listen(
        onResult: (SpeechRecognitionResult r) => onWords(r.recognizedWords, r.finalResult),
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
    } catch (_) {}
  }

  bool get isListening => _stt.isListening;

  Future<void> stop() async {
    try {
      await _stt.stop();
    } catch (_) {}
  }

  /// Reads [text] aloud in Urdu or English. Quiet if the phone has no voice.
  Future<void> speak(String text, {required String language}) async {
    if (text.trim().isEmpty) return;
    try {
      const wait = Duration(seconds: 3);
      final tts = _tts ??= FlutterTts();
      await tts.setLanguage(language == 'ur' ? 'ur-PK' : 'en-US').timeout(wait);
      await tts.setSpeechRate(0.45).timeout(wait);
      await tts.speak(text.replaceAll(RegExp(r'[✂✓▶📦🗓💸⚠→•➕🟢🔴☕🧍✖↩💵]'), ' ')).timeout(wait);
    } catch (_) {}
  }

  Future<void> quiet() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}

/// Swap in tests with a fake.
final voiceIoProvider = Provider<VoiceIO>((ref) => VoiceIO());
