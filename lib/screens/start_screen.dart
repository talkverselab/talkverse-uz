import 'package:flutter/material.dart';

import '../core/embed_env.dart';
import '../core/ui_lang.dart';
import 'home_shell_screen.dart';
import 'ui_lang_select_screen.dart';

/// 첫 화면 갈림길 — 전 언어 공통 첫 실행 흐름(12-08 사용자 확정, NOTICES):
/// (처음 켤 때) 내용 내려받기 → 화면 언어 고르기(기본 = 기기 언어) → 홈. 두 번째부터는 바로 홈.
/// 앱 이름+로그인 단추 화면은 두지 않는다 — 로그인은 「설정 및 프로필」에서만(선택).
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (Embed.embedded || UiLang.chosen) return const HomeShellScreen();
    return UiLangSelectScreen(
      onDone: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const HomeShellScreen())),
    );
  }
}
