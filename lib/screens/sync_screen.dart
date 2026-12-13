import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';
import '../services/content_sync.dart';

/// 시작 로딩 화면 — 그림(장면 컷·단어 그림)을 기기에 내려받는 동안 진행률을 보이고, 끝나면 다음 화면으로.
/// 외부 리뷰 12-13(lo 1e8a8ba 와 같게): 묻지 않고 받지 않는다 — 먼저 크기를 보여 주고 「지금 받기 / 나중에」. 「나중에」는 받기를 멈춘다.
class SyncScreen extends StatefulWidget {
  final Widget next;
  const SyncScreen({super.key, required this.next});

  /// 이번 실행에서 이미 지나갔는지 — 화면 언어를 바꾸면 앱을 처음부터 다시 그리는데, 그때 내려받기 화면이 또 나오지 않게(NOTICES 12-10 00:55).
  static bool passed = false;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _left = false;
  bool _started = false;

  void _start() {
    setState(() => _started = true);
    ContentSync.instance.download().then((_) {
      if (mounted && !_left) _go();
    });
  }

  void _later() {
    ContentSync.instance.cancel(); // 「나중에」 = 정말 멈춘다
    _go();
  }

  void _go() {
    if (_left) return;
    _left = true;
    SyncScreen.passed = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => widget.next,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final (n, mb) = ContentSync.instance.estimate;
    return Scaffold(
      backgroundColor: AppTheme.washed,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ValueListenableBuilder<SyncProgress>(
                valueListenable: ContentSync.instance.progress,
                builder: (context, p, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Text('우즈베크어 유니버스', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppTheme.ink, letterSpacing: -0.6)),
                  const SizedBox(height: 28),
                  Text(_started ? '그림 내려받는 중' : '그림 내려받기', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                  if (!_started) ...[
                    const SizedBox(height: 14),
                    Text('그림 $n장 · 약 ${mb}MB', textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                    const SizedBox(height: 6),
                    const Text('와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고 앱을 엽니다.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: AppTheme.ink2, height: 1.5)),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _start,
                      style: FilledButton.styleFrom(backgroundColor: AppTheme.langVi, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50), shape: const StadiumBorder()),
                      child: const Text('지금 받기', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: _later,
                      style: OutlinedButton.styleFrom(foregroundColor: AppTheme.ink, side: const BorderSide(color: AppTheme.line), shape: const StadiumBorder()),
                      child: const Text('나중에', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    const Text('처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: AppTheme.ink2, height: 1.5)),
                    const SizedBox(height: 22),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(value: p.total == 0 ? null : p.ratio, minHeight: 10, backgroundColor: AppTheme.card, color: AppTheme.langVi),
                    ),
                    const SizedBox(height: 10),
                    Text('${p.done} / ${p.total}   ·   그림 $n장 · 약 ${mb}MB', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
                    const SizedBox(height: 28),
                    OutlinedButton(
                      onPressed: _later,
                      style: OutlinedButton.styleFrom(foregroundColor: AppTheme.ink, side: const BorderSide(color: AppTheme.line), shape: const StadiumBorder()),
                      child: const Text('그만 받고 앱 열기', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
