import 'dart:convert';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../account/locks.dart';
import '../core/app_prefs.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../data/models/dialogue.dart';
import '../data/repositories/dialogue_repository.dart';
import '../services/script_sync.dart';
import 'episode_screen.dart';

/// 회화 — 단계(L1~L4) → 주제(도메인) → 편. 단계는 절벽구간(2026-12-02 확정)이고 편 파일의 `cliff` 로 나뉜다.
/// L1 챗으로 갈 수 있는 교두보 · L2 친구를 만들 수 있는 교두보 · L3 일상 회화 가능 · L4 원하는 분야의 이야기 가능.
class DialogueLevel {
  final String code, title, sub, emoji;
  final DialogueRepository repo;
  const DialogueLevel(this.code, this.title, this.sub, this.emoji, this.repo);

  static final all = [
    DialogueLevel('L1', 'L1 · 챗으로 갈 수 있는 교두보', '짧은 채팅 · 한 편 8줄', '🌱', DialogueRepository.fresh),
    DialogueLevel('L2', 'L2 · 친구를 만들 수 있는 교두보', '친구와의 긴 대화', '💬', DialogueRepository.fresh),
    DialogueLevel('L3', 'L3 · 일상 회화 가능', '카페·가게·길·회사의 장면 회화', '☕', DialogueRepository.fresh),
    DialogueLevel('L4', 'L4 · 원하는 분야의 이야기', '여행·생활·연애·친구·일 주제별 회화', '🧭', DialogueRepository.fresh),
  ];
}

/// 주제 다섯 개(사용자 2026-12-02 「우리가 먼저 정한 5개 도메인으로 주제목록」): 여행 · 생활 · 연애 · 친구·문화 · 일·공부.
/// 편의 주제 = 편 파일 폴더 이름(옛 챗 대화는 topic)이고, 여기서 다섯 주제 가운데 하나로 묶는다.
/// 기본값은 아래 표, 서버 원고 `domains_uz.json` 의 `domains` 가 있으면 그것을 쓴다(새 빌드 없이 이름·순서·묶음을 바꿈).
class Domains {
  static List<String> order = ['travel', 'life', 'love', 'friends', 'work'];
  static Map<String, String> label = {'travel': '여행', 'life': '생활', 'love': '연애', 'friends': '친구·문화', 'work': '일·공부'};
  static Map<String, String> emoji = {'travel': '🧳', 'life': '🏠', 'love': '💗', 'friends': '☕', 'work': '💼'};
  static Map<String, String> merge = {
    'culture': 'friends', 'chat': 'friends', 'study': 'work',
    '언어교류앱': 'friends', '채팅': 'friends', '약속': 'love', '직장': 'work',
  };
  static int? _loadedRev; // 읽었을 때의 원고 번호 — 서버 원고가 늦게 오면 다시 읽는다

  static String of(String raw) => merge[raw] ?? raw;

  static Future<void> ensure() async {
    if (_loadedRev == DialogueRepository.revision.value) return;
    _loadedRev = DialogueRepository.revision.value;
    try {
      final j = (jsonDecode(await ScriptSync.instance.load('domains_uz.json')) as Map<String, dynamic>)['domains'] as Map<String, dynamic>?;
      if (j == null) return;
      final list = (j['list'] as List).cast<Map<String, dynamic>>();
      order = [for (final d in list) d['key'] as String];
      label = {for (final d in list) d['key'] as String: d['label'] as String};
      emoji = {for (final d in list) d['key'] as String: d['emoji'] as String? ?? '💬'};
      merge = {for (final e in (j['merge'] as Map<String, dynamic>).entries) e.key: e.value as String};
    } catch (_) {}
  }
}

/// 주제 목록 한 줄 — 회화 편과 그 저장소.
class DomainItem {
  final Dialogue dialogue;
  final DialogueRepository repo;
  const DomainItem(this.dialogue, this.repo);
}

/// 레벨의 주제 → 편 목록.
Future<Map<String, List<DomainItem>>> loadDomains(DialogueLevel lv) async {
  await Domains.ensure();
  final list = (await lv.repo.load()).where((d) => d.cliff == lv.code);
  final by = <String, List<DomainItem>>{};
  for (final d in list) {
    final key = d.essential ? kEssential : Domains.of(d.domain.isNotEmpty ? d.domain : d.topic);
    by.putIfAbsent(key, () => []).add(DomainItem(d, lv.repo));
  }
  final keys = by.keys.toList()
    ..sort((a, b) {
      if (a == kEssential || b == kEssential) return a == kEssential ? (b == kEssential ? 0 : -1) : 1; // 필수 회화는 늘 맨 위
      final ia = Domains.order.indexOf(a), ib = Domains.order.indexOf(b);
      if (ia >= 0 || ib >= 0) return (ia < 0 ? 99 : ia).compareTo(ib < 0 ? 99 : ib);
      return by[b]!.length.compareTo(by[a]!.length);
    });
  return {for (final k in keys) k: by[k]!};
}

/// 「토크버스 필수 회화」 묶음의 주제 키 — 편 파일에 series 가 있는 편이 모인다(vi·ko 와 같은 이름).
const kEssential = 'essential';

String domainLabel(String key) => key == kEssential ? '토크버스 필수 회화' : Domains.label[key] ?? key;
String domainEmoji(String key) => key == kEssential ? '⭐' : Domains.emoji[key] ?? '💬';

/// 필수 회화 편 카드의 붉은 뱃지.
class EssentialBadge extends StatelessWidget {
  const EssentialBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 3),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
        decoration: BoxDecoration(color: const Color(0xFFD64545), borderRadius: BorderRadius.circular(6)),
        child: const Text('★ 필수', style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800)),
      );
}

AppBar _bar(BuildContext context, String title, {String? sub}) => AppBar(
      backgroundColor: AppTheme.washed,
      foregroundColor: AppTheme.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 0,
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(title, style: const TextStyle(color: AppTheme.ink, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
        if (sub != null) Text(sub, style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
      ]),
    );

BoxDecoration _card() => BoxDecoration(
      color: AppTheme.paper,
      borderRadius: BorderRadius.circular(AppTheme.rLg),
      border: Border.all(color: AppTheme.line),
      boxShadow: AppTheme.shadow,
    );

/// 레벨 안 — 주제(도메인) 목록.
class DialogueLevelScreen extends StatelessWidget {
  final DialogueLevel level;
  const DialogueLevelScreen({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.washed,
      appBar: _bar(context, level.title, sub: level.sub),
      body: ValueListenableBuilder<int>(
        valueListenable: DialogueRepository.revision, // 서버 원고가 늦게 오면 목록을 다시 읽는다
        builder: (context, _, _) => FutureBuilder<Map<String, List<DomainItem>>>(
          future: loadDomains(level),
          builder: (context, snap) {
            final by = snap.data;
            if (by == null) return const Center(child: CircularProgressIndicator());
            return ValueListenableBuilder<Set<String>>(
              valueListenable: AppPrefs.doneEpisodes,
              builder: (context, done, _) => ListView(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)),
                children: [
                  for (final e in by.entries)
                    _DomainRow(
                      domain: e.key,
                      items: e.value,
                      done: e.value.where((x) => done.contains('${x.repo.key}:${x.dialogue.ref}')).length,
                      onTap: () => openPane(context, (_) => DialogueDomainScreen(level: level, domain: e.key)),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DomainRow extends StatelessWidget {
  final String domain;
  final List<DomainItem> items;
  final int done;
  final VoidCallback onTap;
  const _DomainRow({required this.domain, required this.items, required this.done, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: _card(),
        child: Material(
          color: Colors.transparent,
          child: ListTile(
            key: ValueKey('dlg-domain-$domain'),
            onTap: onTap,
            leading: Text(domainEmoji(domain), style: const TextStyle(fontSize: 26)),
            title: Text(domainLabel(domain), style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppTheme.ink)),
            subtitle: Text(done > 0 ? '${items.length}편 · 들은 편 $done' : '${items.length}편', style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
            trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.muted),
          ),
        ),
      ),
    );
  }
}

/// 주제의 편 목록.
class DialogueDomainScreen extends StatelessWidget {
  final DialogueLevel level;
  final String domain;
  const DialogueDomainScreen({super.key, required this.level, required this.domain});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.washed,
      appBar: _bar(context, '${domainEmoji(domain)} ${UiLang.tr(domainLabel(domain))}'.trim(), sub: level.title),
      body: ValueListenableBuilder<int>(
        valueListenable: DialogueRepository.revision, // 서버 원고가 늦게 오면 목록을 다시 읽는다
        builder: (context, _, _) => FutureBuilder<Map<String, List<DomainItem>>>(
          future: loadDomains(level),
          builder: (context, snap) {
            final by = snap.data;
            if (by == null) return const Center(child: CircularProgressIndicator());
            final items = by[domain] ?? const <DomainItem>[];
            return ValueListenableBuilder<Set<String>>(
              valueListenable: AppPrefs.doneEpisodes,
              builder: (context, done, _) => ListView.separated(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final it = items[i];
                  final d = it.dialogue;
                  final repo = it.repo;
                  final isDone = done.contains('${repo.key}:${d.ref}');
                  return Container(
                    decoration: _card(),
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        // 편 화면 = 만화책 읽기형 리더 — 전체 화면
                        onTap: () => openFull(context, (_) => EpisodeScreen(dialogue: d, repository: repo, emoji: '🌟')),
                        leading: const Text('🌟', style: TextStyle(fontSize: 22)),
                        title: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                          if (d.essential) const EssentialBadge(),
                          Text(d.title, maxLines: d.essential ? 2 : 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                        ]),
                        subtitle: Text(AppPrefs.fill(d.scene.isNotEmpty ? d.scene : d.lines.first.vi),
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: AppTheme.muted, height: 1.3)),
                        trailing: Locks.episode(repo, d)
                            ? const Icon(Icons.lock_rounded, color: AppTheme.muted)
                            : isDone
                                ? const Icon(Icons.check_circle_rounded, color: AppTheme.langVi)
                                : Text('${d.lines.length}줄', style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
