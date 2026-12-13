import 'package:flutter/material.dart';

import 'embed.dart';

/// 단독 앱 — 초기화·화면은 embed.dart(통합 앱 Talkverse 와 같은 두 함수).
void main() async {
  try {
    await embedInit();
  } catch (e) {
    debugPrint('embedInit: $e'); // 준비 중 오류가 나도 앱은 뜬다(외부 리뷰 12-13)
  }
  runApp(embedApp());
}
