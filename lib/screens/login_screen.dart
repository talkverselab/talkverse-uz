import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import 'home_shell_screen.dart';
import 'ui_lang_select_screen.dart';
import 'account_login_screen.dart';

/// 로그인/온보딩 — daydream 종이톤: 잉크 워드마크 + 둥근 인증 버튼.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  void _enter(BuildContext context) {
    // 처음이면 화면 언어부터 고른다(43개국 출시, 2026-12-03) — 고르면 이 함수로 돌아와 홈으로.
    if (!UiLang.chosen) {
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (c) => UiLangSelectScreen(onDone: () => _enter(c)),
      ));
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, a, secondary) => const HomeShellScreen(),
        transitionsBuilder: (context, a, secondary, child) =>
            FadeTransition(opacity: a, child: child),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // 첫 실행 순서 = 화면 언어 고르기 → 이 화면(uk 리뷰 12-08). 언어를 고르기 전이면 고르기 화면을 먼저 띄운다.
    if (!UiLang.chosen) {
      return UiLangSelectScreen(onDone: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const LoginScreen())));
    }
    return AccountLoginScreen(start: true, onEnter: () => _enter(context));
  }
}
