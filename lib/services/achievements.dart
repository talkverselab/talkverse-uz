
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_prefs.dart';
import '../core/embed_env.dart';
import '../data/repositories/dialogue_repository.dart';

/// 한 갈래의 달성률 — 한 것 / 전체.
class AchArea {
  final String key, emoji, title, unit;
  final int done, total;
  const AchArea(this.key, this.emoji, this.title, this.done, this.total, this.unit);
  double get rate => total <= 0 ? 0 : (done / total).clamp(0, 1).toDouble();
  int get pct => (rate * 100).round();
  bool get complete => total > 0 && done >= total;
}

class AchBadge {
  final String id, emoji, title, how;
  final bool earned;
  const AchBadge(this.id, this.emoji, this.title, this.how, this.earned);
}

class AchSnapshot {
  final List<AchArea> areas;
  final List<AchBadge> badges;
  final int streak, studyDays;
  const AchSnapshot(this.areas, this.badges, this.streak, this.studyDays);
  AchArea? area(String key) {
    for (final a in areas) {
      if (a.key == key) return a;
    }
    return null;
  }

  int get earned => badges.where((b) => b.earned).length;

  /// 전체 달성률 — 갈래마다 같은 무게.
  int get overall => areas.isEmpty ? 0 : (areas.fold<double>(0, (s, a) => s + a.rate) / areas.length * 100).round();
}

/// 달성률과 배지(사용자 2026-12-03 「많은 부분에 달성률」 「배지를 한 20개」).
/// 기록은 저마다의 저장소(회화·말하기)를 그대로 읽는다.
class Achieve {
  Achieve._();

  /// 기록이 바뀔 때마다 오른다 — 화면이 이걸 듣고 다시 그린다.
  static final ValueNotifier<int> tick = ValueNotifier<int>(0);

  static String _k(String area) => pk('ach_$area');
  static String get _kDays => pk('ach_days');

  static Future<Set<String>> marks(String area) async => {...?(await SharedPreferences.getInstance()).getStringList(_k(area))};

  static Future<void> mark(String area, String id) async {
    final p = await SharedPreferences.getInstance();
    final s = {...?p.getStringList(_k(area))};
    if (s.add(id)) await p.setStringList(_k(area), s.toList());
    await touch();
  }

  static String _day(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 오늘 공부했음을 적는다 — 어떤 연습이든 한 번 하면 부른다.
  static Future<void> touch({DateTime? now}) async {
    final p = await SharedPreferences.getInstance();
    final s = {...?p.getStringList(_kDays)};
    if (s.add(_day(now ?? DateTime.now()))) await p.setStringList(_kDays, s.toList());
    tick.value++;
  }

  /// 오늘(또는 어제)까지 이어진 날 수.
  static int streakOf(Set<String> days, DateTime now) {
    var d = DateTime(now.year, now.month, now.day);
    if (!days.contains(_day(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (days.contains(_day(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  static Future<T> _safe<T>(Future<T> Function() f, T fallback) async {
    try {
      return await f();
    } catch (_) {
      return fallback;
    }
  }

  static (String, Future<AchSnapshot>)? _cache;

  /// 같은 기록 상태에서는 한 번만 계산한다(줄마다 동그라미가 같은 것을 읽는다).
  static Future<AchSnapshot> cached() {
    final k = '${tick.value}:${AppPrefs.regionKey}:${AppPrefs.doneEpisodes.value.length}:${DialogueRepository.revision.value}';
    if (_cache?.$1 == k) return _cache!.$2;
    final f = snapshot();
    _cache = (k, f);
    return f;
  }

  static Future<AchSnapshot> snapshot({DateTime? now}) async {
    final p = await SharedPreferences.getInstance();
    // 회화 — 끝까지 본 편(레벨별)
    final done = AppPrefs.doneEpisodes.value;
    final byLv = <String, List<bool>>{};
    final seen = <String>{};
    for (final repo in DialogueRepository.all) {
      for (final d in await _safe(() => repo.load(), const [])) {
        if (!seen.add(d.ref as String)) continue;
        byLv.putIfAbsent((d.cliff as String).isEmpty ? 'L4' : d.cliff as String, () => []).add(done.contains('${repo.key}:${d.ref}'));
      }
    }
    int dn(String lv) => byLv[lv]?.where((x) => x).length ?? 0;
    int tt(String lv) => byLv[lv]?.length ?? 0;
    final dlgDone = byLv.values.fold<int>(0, (s, l) => s + l.where((x) => x).length);
    final dlgAll = byLv.values.fold<int>(0, (s, l) => s + l.length);

    // 문장 말하기 — 80% 이상으로 받은 메달 수(묶음 × 단계)
    final medals = p.getKeys().where((k) => k.startsWith(pk('speak_rate_')) && (p.getInt(k) ?? -1) >= 80).length;

    final days = {...?p.getStringList(_kDays)};
    final streak = streakOf(days, now ?? DateTime.now());

    final areas = [
      for (final lv in ['L1', 'L2', 'L3', 'L4'])
        if (tt(lv) > 0) AchArea('dlg_$lv', '💬', '$lv 회화', dn(lv), tt(lv), '편'),
    ];
    bool has(String k) => areas.any((a) => a.key == k && a.complete);
    final badges = [
      AchBadge('dlg1', '💬', '첫 회화', '회화 한 편 끝까지 보기', dlgDone >= 1),
      AchBadge('dlg10', '🗨️', '회화 10편', '회화 10편 끝까지 보기', dlgDone >= 10),
      AchBadge('dlg50', '📚', '회화 50편', '회화 50편 끝까지 보기', dlgDone >= 50),
      AchBadge('dlgL1', '🥉', 'L1 정복', 'L1 회화를 모두 보기', has('dlg_L1')),
      AchBadge('dlgAll', '🏆', '회화 정복', '회화를 모두 보기', dlgAll > 0 && dlgDone >= dlgAll),
      AchBadge('speak1', '🎉', '첫 말하기 메달', '문장 말하기에서 80% 넘기기', medals >= 1),
      AchBadge('speak10', '🏅', '말하기 메달 10개', '문장 말하기 메달 10개 모으기', medals >= 10),
      AchBadge('speak30', '🎖️', '말하기 메달 30개', '문장 말하기 메달 30개 모으기', medals >= 30),
      AchBadge('streak3', '✨', '3일 연속', '3일 이어서 공부하기', streak >= 3),
      AchBadge('streak7', '🔥', '7일 연속', '7일 이어서 공부하기', streak >= 7),
      AchBadge('streak30', '🌟', '30일 연속', '30일 이어서 공부하기', streak >= 30),
      AchBadge('all', '👑', '우즈베크어 유니버스', '모든 갈래를 100% 채우기', areas.every((a) => a.complete)),
    ];
    // 지금 들어 있는 회화로는 딸 수 없는 배지는 숨긴다(uk 리뷰 12-08 — 회화 20편인데 「회화 50편」). 편이 늘면 저절로 보인다.
    const dlgNeed = {'dlg10': 10, 'dlg50': 50}, speakNeed = {'speak10': 10, 'speak30': 30};
    badges.removeWhere((b) => (dlgNeed[b.id] ?? 0) > dlgAll || (speakNeed[b.id] ?? 0) > dlgAll * 3);
    return AchSnapshot(areas, badges, streak, days.length);
  }
}
