import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  TtsService() {
    _init();
  }

  Future<void> _init() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.4);
    await _tts.setPitch(1.1);
    _initialized = true;
  }

  Future<void> speakWord(String word) async {
    if (!_initialized) await _init();
    await _tts.stop();
    await _tts.speak(word);
  }

  Future<void> speakIpa(String ipaText) async {
    if (!_initialized) await _init();
    final clean = ipaText.replaceAll('/', '');
    await _tts.stop();
    await _tts.speak(clean);
  }

  Future<void> speakChunk(String text) async {
    if (!_initialized) await _init();
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> setRate(double rate) async {
    await _tts.setSpeechRate(rate);
  }

  void dispose() {
    _tts.stop();
  }
}
