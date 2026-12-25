import 'achievement_screen.dart';
import 'speaking_practice_screen.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/app_prefs.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/content_sync.dart';
import '../widgets/account_section.dart';
import '../widgets/dream_sky.dart';
import 'sync_screen.dart';
import 'ui_lang_select_screen.dart';
import 'custom_script_screen.dart' show kCustomScriptLive, CustomScriptEntryCard;
import 'dialogue_home_screen.dart';
import '../core/embed_env.dart';
import '../core/scope.dart';

/// 메인 — 일본어앱(main_screen)과 같은 구조(사용자 지시 2026-11-25 「일본어 앱처럼 수정」).
/// 탭 4개: 배우기(회화 단계) · 복습(문장 말하기) · 달성률 · 설정 및 프로필.
/// 넓은 화면(isWide): 왼쪽 = 탭 레일 + 그 탭의 목록, 오른쪽 = 고른 화면(자기 Navigator). 폰: 하단 탭 + push.
/// 회화 편·카드 세션은 어느 쪽이든 openFull 로 전체 화면.
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _tab = 0;
  final _pane = GlobalKey<NavigatorState>();

  static const _tabs = [
    (Icons.menu_book_outlined, Icons.menu_book, '배우기'),
    (Icons.style_outlined, Icons.style, '복습'),
    (Icons.emoji_events_outlined, Icons.emoji_events, '달성률'),
    (Icons.person_outline, Icons.person, '설정 및 프로필'),
  ];

  @override
  Widget build(BuildContext context) {
    final appBar = AppBar(
      backgroundColor: AppTheme.washed,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 언어 배지 — talkverse.uk 언어 카드색
          Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: AppTheme.langVi,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          const Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '우즈베크어 유니버스',
                style: TextStyle(
                  color: AppTheme.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final stack = IndexedStack(
      index: _tab,
      children: [
        Builder(builder: _learn),
        Builder(builder: _review),
        const AchievementPane(),
        Builder(builder: _me),
      ],
    );
    // 폰(한 화면): 하단 탭 + 내용 전체 화면
    if (!isWide(context)) {
      return Scaffold(
        backgroundColor: AppTheme.washed,
        appBar: appBar,
        body: stack,
        bottomNavigationBar: NavigationBar(
          backgroundColor: AppTheme.paper,
          indicatorColor: AppTheme.green,
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            for (final t in _tabs)
              NavigationDestination(
                icon: Icon(t.$1),
                selectedIcon: Icon(t.$2),
                label: UiLang.tr(t.$3),
              ),
          ],
        ),
      );
    }
    // 넓은 화면(아이패드·태블릿·폴드 펼침): 레일 + 왼쪽 칸(탭 목록) | 오른쪽 칸(연 화면)
    final w = MediaQuery.sizeOf(context).width;
    final left = (w * 0.34).clamp(300.0, 440.0);
    return Pane(
      navKey: _pane,
      child: NavigatorPopHandler(
        onPopWithResult: (_) => _pane.currentState?.maybePop(),
        child: Scaffold(
          backgroundColor: AppTheme.washed,
          appBar: appBar,
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                labelType: w >= 900
                    ? NavigationRailLabelType.all
                    : NavigationRailLabelType.selected,
                backgroundColor: AppTheme.card,
                indicatorColor: AppTheme.green,
                selectedIconTheme: const IconThemeData(color: AppTheme.ink),
                unselectedIconTheme: const IconThemeData(color: AppTheme.muted),
                selectedLabelTextStyle: const TextStyle(
                  color: AppTheme.ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelTextStyle: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                destinations: [
                  for (final t in _tabs)
                    NavigationRailDestination(
                      icon: Icon(t.$1),
                      selectedIcon: Icon(t.$2),
                      label: Text(t.$3),
                    ),
                ],
              ),
              const VerticalDivider(
                width: 1,
                thickness: 1,
                color: AppTheme.line,
              ),
              SizedBox(width: left, child: stack),
              const VerticalDivider(
                width: 1,
                thickness: 1,
                color: AppTheme.line,
              ),
              Expanded(
                child: ClipRect(
                  child: Navigator(
                    key: _pane,
                    onGenerateInitialRoutes: (_, _) => [
                      MaterialPageRoute<void>(
                        builder: (_) => const _PanePlaceholder(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── 공통 조각 ─────────────────────────

  Widget _sec(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 16, 2, 8),
    child: Text(
      title,
      style: const TextStyle(
        color: AppTheme.muted,
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    ),
  );

  /// 탭 안의 한 줄(카드) — 그림 칸 + 제목·부제 + 꺾쇠. 누르면 오른쪽 칸(넓은 화면) 또는 push.
  Widget _row(
    BuildContext context,
    String emoji,
    Color bg,
    String title,
    String sub,
    WidgetBuilder screen, {
    bool full = false,
    Key? key,
    String? ach, // 달성률 갈래 — 있으면 줄 오른쪽에 동그란 달성률
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Container(
      decoration: BoxDecoration(
        color: AppTheme.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.line),
        boxShadow: AppTheme.shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(12),
          onTap: () =>
              full ? openFull(context, screen) : openPane(context, screen),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (ach != null)
                  AchBuilder(
                    builder: (context, s) => AchRing(s?.area(ach), size: 34),
                  )
                else
                  const Icon(
                    Icons.chevron_right,
                    color: AppTheme.muted,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  EdgeInsets _pad(BuildContext context) =>
      EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom);

  // ───────────────────────── 배우기 ─────────────────────────

  Widget _learn(BuildContext context) {
    return Stack(
      children: [
        // 사이트 첫 화면처럼 위쪽만 파스텔 메시, 아래는 흰 바탕
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 260,
          child: DreamSky(child: SizedBox.expand()),
        ),
        ListView(
          padding: _pad(context),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(2, 6, 2, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Salom!',
                    style: TextStyle(
                      color: AppTheme.ink,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '현지 또래가 진짜 쓰는 말로, 오늘의 5분',
                    style: TextStyle(
                      color: AppTheme.ink2,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            AchSummaryCard(onTap: () => setState(() => _tab = 2)),
                    _sec('정규과정'),
            for (final lv in DialogueLevel.all.where(
              (l) => Scope.levels.contains(l.code),
            ))
              _row(
                context,
                lv.emoji,
                AppTheme.green2,
                lv.title,
                lv.sub,
                (_) => DialogueLevelScreen(level: lv),
                key: ValueKey('home-${lv.code}'),
                ach: 'dlg_${lv.code}',
              ),
            if (kCustomScriptLive) const CustomScriptEntryCard(),
          ],
        ),
      ],
    );
  }

  // ───────────────────────── 복습 ─────────────────────────

  Widget _review(BuildContext context) => ListView(
    padding: _pad(context),
    children: [
      _sec('복습'),
      _row(
        context,
        '🎙',
        AppTheme.green2,
        '문장 말하기',
        '학습한 회화를 뜻만 보고 말하기 · 10초·5초·3초',
        (_) => const SpeakingPracticeScreen(),
        full: true,
        key: const ValueKey('home-speaking'),
      ),
    ],
  );

  // ───────────────────────── 설정 및 프로필 ─────────────────────────

  Widget _me(BuildContext context) => ListView(
    padding: _pad(context),
    children: [
      // 계정(Talkverse ID, 선택) · 평생 이용권 · 구매 복원
      const AccountSection(),
      const SizedBox(height: 4),
      // 「회화 속 나」(이름·성별) 줄은 뺐다(사용자 2026-12-03)
      _sec('설정'),
      if (Embed.onSwitchLanguage != null)
        _listRow(
          '🌐',
          AppTheme.green,
          '다른 언어 배우기',
          'Talkverse 언어 목록으로',
          onTap: Embed.onSwitchLanguage!,
        ),
      _listRow(
        '🌐',
        AppTheme.green2,
        '화면 언어',
        '${UiLang.nameOf(UiLang.code)} — ${UiLang.tr('탭해서 변경')}',
        onTap: () => Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute<void>(builder: (_) => const UiLangSelectScreen()),
        ),
      ),
      ValueListenableBuilder<bool>(
        valueListenable: AppPrefs.showRead,
        builder: (context, on, _) => _listRow(
          '🔤',
          AppTheme.purple,
          '한글 독음',
          on ? '표시 중 — 탭해서 끄기' : '꺼짐 — 탭해서 켜기',
          onTap: AppPrefs.toggleShowRead,
        ),
      ),
      // 켤 때 「나중에」를 골랐거나 받다 멈춘 것을 여기서 이어 받는다(사용자 승인 12-25)
      ValueListenableBuilder<SyncProgress>(
        valueListenable: ContentSync.instance.progress,
        builder: (context, p, _) {
          final (n, mb) = ContentSync.instance.estimate;
          return _listRow(
            '⬇️',
            AppTheme.green2,
            '그림·음성 내려받기',
            p.phase == 'done'
                ? '모두 받았어요.'
                : n > 0
                ? '파일 $n개 · 약 ${mb}MB'
                : '탭해서 확인',
            onTap: () => Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute<void>(builder: (_) => const SyncScreen()),
            ),
          );
        },
      ),
    ],
  );

  Widget _listRow(
    String emoji,
    Color iconBg,
    String title,
    String sub, {
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
          decoration: BoxDecoration(
            color: AppTheme.paper,
            borderRadius: BorderRadius.circular(AppTheme.rLg),
            border: Border.all(color: AppTheme.line),
            boxShadow: AppTheme.shadow,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 19)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 오른쪽 칸이 비어 있을 때.
class _PanePlaceholder extends StatelessWidget {
  const _PanePlaceholder();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppTheme.washed,
    body: Center(
      child: Text(
        '왼쪽에서 고르면 여기에 열립니다 · 회화 편·카드는 전체 화면',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppTheme.muted, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
