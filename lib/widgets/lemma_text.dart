import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';
import '../data/models/dialogue.dart';
import '../services/art_service.dart';
import 'lemma_chips.dart' show showWordSheet;

/// 우즈베크어 문장. [lemmas](편 파일의 낱말 표시)가 있으면 그 낱말에 밑줄을 긋고, 누르면 단어 창이 뜬다. 없으면 그냥 글.
class LemmaText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final int? maxLines;
  final List<Lemma> lemmas;
  const LemmaText({super.key, required this.text, required this.style, this.textAlign = TextAlign.start, this.maxLines, this.lemmas = const []});

  // oʻ·gʻ 의 ʻ(U+02BB)와 ʼ(U+02BC)는 글자(Lm)라 \p{L} 에 든다
  static final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);

  /// 문장 속 레마 자리. 띄어 쓴 조각마다 한 칸(복합어도 줄바꿈되게). 앞에서부터 차례로 찾는다.
  List<({int start, int end, String base})> _ranges() {
    final low = text.toLowerCase();
    final out = <({int start, int end, String base})>[];
    var from = 0;
    bool edge(int i) => i < 0 || i >= low.length || !_letter.hasMatch(low[i]);
    for (final l in lemmas) {
      final sf = l.surface.toLowerCase();
      if (sf.isEmpty) continue;
      var i = low.indexOf(sf, from);
      while (i >= 0 && !(edge(i - 1) && edge(i + sf.length))) {
        i = low.indexOf(sf, i + 1);
      }
      if (i < 0) continue;
      var p = i;
      for (final part in sf.split(' ')) {
        out.add((start: p, end: p + part.length, base: l.base));
        p += part.length + 1;
      }
      from = i + sf.length;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var at = 0;
    for (final r in _ranges()) {
      if (r.start < at) continue;
      spans.add(TextSpan(text: text.substring(at, r.start)));
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: _LemmaToken(token: text.substring(r.start, r.end), base: r.base, style: style),
      ));
      at = r.end;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(TextSpan(style: style, children: spans), textAlign: textAlign, maxLines: maxLines, overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis);
  }
}

/// 레마 한 조각. 단어장에 있으면 밑줄 색이 진하다.
class _LemmaToken extends StatelessWidget {
  final String token, base;
  final TextStyle style;
  const _LemmaToken({required this.token, required this.base, required this.style});

  @override
  Widget build(BuildContext context) => FutureBuilder<WordArt?>(
        future: ArtService.instance.word(base),
        builder: (context, s) {
          final w = s.data;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: w == null ? null : () => showWordSheet(context, w),
            child: Text(token,
                style: style.copyWith(decoration: TextDecoration.underline, decorationColor: w == null ? AppTheme.line : AppTheme.accent, decorationThickness: 1.5)),
          );
        },
      );
}
