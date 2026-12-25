import 'package:flutter/material.dart';

import 'embed.dart';
import 'screens/boot_screen.dart';

/// 단독 앱 — 초기화·화면은 embed.dart(통합 앱 Talkverse 와 같은 두 함수).
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BootScreen()); // 준비보다 먼저 그린다(12-25)
  try {
    await embedInit();
  } catch (e) {
    debugPrint('embedInit: $e'); // 준비 중 오류가 나도 앱은 뜬다(외부 리뷰 12-13)
  }
  runApp(embedApp());
}
