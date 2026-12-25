import 'package:flutter/material.dart';

import '../core/theme.dart';

/// 켤 때 준비(서버 원고·그림 목록)를 기다리는 동안 바로 보이는 첫 화면 — 빈 로고에 멈춰 보이지 않게(사용자 승인 2026-12-25).
/// 화면 언어를 아직 모를 수 있어 글자는 배우는 언어 이름만. main 이 준비 전에 혼자 띄우기도 하므로 테마·MaterialApp 없이도 그려져야 한다.
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});

  @override
  Widget build(BuildContext context) => const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: AppTheme.washed,
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Oʻzbekcha', style: TextStyle(inherit: false, fontSize: 36, fontWeight: FontWeight.w800, color: AppTheme.ink, textBaseline: TextBaseline.alphabetic)),
              SizedBox(height: 24),
              SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: AppTheme.accent)),
            ]),
          ),
        ),
      );
}
