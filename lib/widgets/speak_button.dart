import 'package:flutter/material.dart';

import '../core/speech_service.dart';
import '../core/theme.dart';

/// 작은 발음 듣기 버튼 — 우즈베크어 문장을 탭하면 기기 음성으로 재생.
class SpeakButton extends StatelessWidget {
  final String vi;
  final double size;
  const SpeakButton(this.vi, {super.key, this.size = 30});

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: () => SpeechService.instance.speak(vi),
      radius: size * 0.72,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.sky,
        ),
        child: Icon(Icons.volume_up_rounded,
            size: size * 0.6, color: AppTheme.ink2),
      ),
    );
  }
}
