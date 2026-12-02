import 'package:flutter_tts/flutter_tts.dart';

/// 朗讀一段話。英文課用英語語音，方便練聽力。
class ReadAloud {
  final FlutterTts _tts = FlutterTts();
  String? activeId;
  void Function()? onChange;

  ReadAloud() {
    _tts.setCompletionHandler(() {
      activeId = null;
      onChange?.call();
    });
  }

  Future<void> toggle({
    required String id,
    required String text,
    required bool english,
  }) async {
    final spoken = text.trim();
    if (spoken.isEmpty) return;
    if (activeId == id) {
      await stop();
      return;
    }
    await _tts.stop();
    await _tts.setLanguage(english ? 'en-US' : 'zh-TW');
    await _tts.setSpeechRate(0.42);
    activeId = id;
    onChange?.call();
    await _tts.speak(spoken);
  }

  Future<void> stop() async {
    await _tts.stop();
    if (activeId == null) return;
    activeId = null;
    onChange?.call();
  }

  Future<void> dispose() async {
    onChange = null;
    await _tts.stop();
  }
}

/// 從中英夾雜的句子裡抽出可以聽的英文。
String spokenEnglish(String text) {
  final pattern = RegExp(
    r"[A-Za-z][A-Za-z0-9'’\-]*([ \t]+[A-Za-z0-9'’\-]+)*[?.!]?",
  );
  final parts = <String>[];
  for (final match in pattern.allMatches(text)) {
    final value = match.group(0)!.trim();
    if (!RegExp(r'[A-Za-z]{2,}').hasMatch(value)) continue;
    parts.add(value);
  }
  return parts.join('. ');
}

bool looksEnglish(String text) {
  final letters = RegExp(r'[A-Za-z]').allMatches(text).length;
  final han = RegExp(r'[\u4e00-\u9fff]').allMatches(text).length;
  return letters >= 3 && letters > han;
}

/// 題目要朗讀的內容：先唸題幹裡的英文，再把英文選項唸成 A、B、C、D。
String listeningScript(String prompt, List<String> options) {
  final parts = <String>[];
  final question = spokenEnglish(prompt);
  if (question.isNotEmpty) parts.add(question);
  for (var i = 0; i < options.length; i++) {
    final option = options[i].trim();
    if (!looksEnglish(option)) continue;
    parts.add('${String.fromCharCode(65 + i)}. $option');
  }
  return parts.join('. ');
}
