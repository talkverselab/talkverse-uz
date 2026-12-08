/// 이 앱에 아직 우즈베크어 자료가 없는 갈래 — 베트남어 앱에서 복제해 온 화면이라 숨긴다(uk 심사 공통 판정 12-08:
/// 빈 자료 메뉴·남의 언어 내용은 숨김). 우즈베크어 자료가 들어오면 여기서 빼면 메뉴·달성률·배지가 다시 보인다.
class Scope {
  Scope._();
  static const hidden = {
    'alpha',
    'keyboard',
    'sense',
    'l0',
    'cliff',
    'quiz',
    'scene',
    'flash',
    'map',
    'about',
    'addr',
  };
  static bool shows(String area) => !hidden.contains(area);

  /// 회화 단계 가운데 편이 들어간 것(빈 단계는 메뉴에서 숨김).
  static const levels = {'L1'};

  /// 배지 id 가 숨긴 갈래 것인지.
  static bool badgeShows(String id) =>
      !(id.startsWith('alpha') ||
          id.startsWith('kb') ||
          id.startsWith('sense') ||
          id.startsWith('l0') ||
          id.startsWith('cliff'));
}
