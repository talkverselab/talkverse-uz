import 'package:flutter/material.dart' hide Text;
import 'package:flutter_tts/flutter_tts.dart';

import 'tr_text.dart';

import 'app_prefs.dart';

/// 화자 성별 — 오디오는 남/여 따로 보관. R1은 모두 여성.
enum Gender { female, male }

/// 발음 재생 — 기기의 우즈베크어 음성(uz-UZ)으로 읽는다. 회화 녹음은 services/dialogue_audio.dart 가 따로 다룬다.
class SpeechService {
  SpeechService._();
  static final SpeechService instance = SpeechService._();

  final FlutterTts _tts = FlutterTts();
  bool _ttsReady = false;

  /// 기기에 우즈베크어 음성이 있는지(없으면 다른 언어 음성으로 엉뚱하게 읽으므로 소리를 내지 않고 알린다).
  bool _ttsOk = true;

  static const noVoice = '이 기기에는 우즈베크어 음성이 없어 소리를 낼 수 없어요. 글과 뜻으로 익혀 주세요.';

  Future<bool> _initTts() async {
    if (!_ttsReady) {
      try {
        final ok = await _tts.isLanguageAvailable('uz-UZ');
        _ttsOk = ok == true || ok == 1;
      } catch (_) {
        _ttsOk = true;
      }
      if (_ttsOk) {
        await _tts.setLanguage('uz-UZ');
        await _tts.setSpeechRate(0.45);
        await _tts.setPitch(1.0);
      }
      _ttsReady = true;
    }
    if (!_ttsOk) {
      AppPrefs.messengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(noVoice)));
    }
    return _ttsOk;
  }

  /// 우즈베크어 글을 읽는다.
  Future<void> speak(String vi, {Gender gender = Gender.female}) async {
    if (!await _initTts()) return;
    await _tts.stop();
    await _tts.speak(vi);
  }

  /// 문장을 재생하고 **끝날 때까지** 기다린다(순차 재생용). [rate] 1.0 = 보통.
  /// awaitSpeakCompletion 으로 끝을 안다. 20초 넘으면 포기.
  Future<void> speakAndWait(String vi,
      {Gender gender = Gender.female, double rate = 1.0}) async {
    if (!await _initTts()) {
      await Future<void>.delayed(const Duration(milliseconds: 600)); // 차례 재생이 몰아치지 않게
      return;
    }
    await _tts.stop();
    await _tts.setSpeechRate(0.45 * rate);
    await _tts.awaitSpeakCompletion(true);
    await _tts.speak(vi).timeout(const Duration(seconds: 20), onTimeout: () => 0);
    await _tts.setSpeechRate(0.45);
    await _tts.awaitSpeakCompletion(false);
  }

  Future<void> stop() async {
    if (_ttsReady) await _tts.stop();
  }
}
