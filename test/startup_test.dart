import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uz_app/core/embed_env.dart';
import 'package:uz_app/core/ui_lang.dart';
import 'package:uz_app/data/repositories/dialogue_repository.dart';
import 'package:uz_app/embed.dart';
import 'package:uz_app/screens/boot_screen.dart';
import 'package:uz_app/screens/dialogue_home_screen.dart';
import 'package:uz_app/screens/home_shell_screen.dart';
import 'package:uz_app/screens/sync_screen.dart';
import 'package:uz_app/screens/ui_lang_select_screen.dart';
import 'package:uz_app/services/script_sync.dart';

/// 처음 켤 때 로고만 오래 보이던 문제(사용자 승인 12-25) — 첫 화면은 바로, 서버 일은 뒤에서.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  // 기기 상태 읽기를 진짜 시계에서 먼저 끝내 둔다 — 위젯 시험(가짜 시계) 안에서 처음 시작되면 뒤 시험이 그것을 기다리다 멈춘다
  setUpAll(() => ScriptSync.instance.init());
  setUp(() {
    dir = Directory.systemTemp.createTempSync('startup');
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
  });
  tearDown(() {
    DialogueRepository.clearAll(); // 가짜 시계 안에서 읽다 만 것을 다음 시험이 이어받지 않게
    Embed.embedded = false;
    UiLang.chosen = false;
    SyncScreen.passed = false;
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  testWidgets('준비 전 화면은 테마·MaterialApp 없이도 그려진다', (t) async {
    await t.pumpWidget(const BootScreen());
    expect(find.text('Oʻzbekcha'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('단독 앱 — 하는 중이면 시작 화면, 끝나면 화면 언어 고르기', (t) async {
    final st = ValueNotifier<bool?>(null);
    await t.pumpWidget(TalkverseApp(startup: st));
    expect(find.byType(BootScreen), findsOneWidget);
    expect(find.byType(UiLangSelectScreen), findsNothing);
    st.value = false;
    await t.pump();
    expect(find.byType(BootScreen), findsNothing);
    expect(find.byType(UiLangSelectScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('받을 그림이 있으면 시작 화면 다음은 내려받기', (t) async {
    final st = ValueNotifier<bool?>(null);
    await t.pumpWidget(TalkverseApp(startup: st));
    st.value = true;
    await t.pump();
    expect(find.byType(SyncScreen), findsOneWidget);
  });

  testWidgets('통합 앱(embedded) — 시작 화면 다음은 바로 홈', (t) async {
    Embed.embedded = true;
    final st = ValueNotifier<bool?>(null);
    await t.pumpWidget(TalkverseApp(startup: st));
    expect(find.byType(BootScreen), findsOneWidget);
    st.value = false;
    await t.pump();
    expect(find.byType(HomeShellScreen), findsOneWidget);
    expect(find.byType(UiLangSelectScreen), findsNothing);
  });

  testWidgets('서버가 답하지 않아도 정한 시간 안에 앱이 열린다', (t) async {
    expect(ScriptSync.startupWait, const Duration(seconds: 3));
    final never = Completer<String?>();
    final s = ScriptSync.forTest(dir: dir, fetch: (_) => never.future, baseline: {'rev': 1, 'files': {}});
    bool? got;
    startupWork(script: s, art: () => Completer<bool>().future).then((v) => got = v);
    await t.pump(const Duration(seconds: 7));
    expect(got, isNull);
    await t.pump(const Duration(seconds: 2));
    expect(got, isFalse); // 그림 목록 8초가 끝
  });

  test('늦게 온 서버 원고 — 앱은 먼저 열리고, 다 받으면 회화 목록을 다시 읽으라고 알린다', () async {
    const a = 'dialogues/x.json', body = '{"v":2}';
    final gate = Completer<void>();
    final s = ScriptSync.forTest(
        dir: dir,
        fetch: (u) async {
          await gate.future;
          return u.endsWith('/index.json')
              ? json.encode({'rev': 2, 'files': {a: sha1.convert(utf8.encode(body)).toString().substring(0, 12)}})
              : body;
        },
        baseline: {'rev': 1, 'files': {}});
    final before = DialogueRepository.revision.value;
    expect(await startupWork(script: s, art: () async => true), isTrue);
    expect(DialogueRepository.revision.value, before);
    final told = Completer<void>();
    void hear() => told.complete();
    DialogueRepository.revision.addListener(hear);
    gate.complete();
    await told.future.timeout(const Duration(seconds: 5));
    DialogueRepository.revision.removeListener(hear);
    expect(s.rev, 2);
  });

  test('회화를 읽는 사이에 새 원고가 오면 옛 목록을 간직하지 않는다', () async {
    DialogueRepository.clearAll();
    final old = DialogueRepository.fresh.load();
    DialogueRepository.clearAll();
    final first = await old;
    expect(identical(await DialogueRepository.fresh.load(), first), isFalse);
  });

  testWidgets('떠 있는 편 목록은 새 원고가 오면 다시 읽고, 읽는 동안 비지 않는다', (t) async {
    await t.runAsync(() => loadDomains(DialogueLevel.all.first)); // 미리 읽어 두면 화면은 기다릴 것이 없다
    await t.pumpWidget(MaterialApp(home: DialogueLevelScreen(level: DialogueLevel.all.first)));
    await t.pump();
    await t.pump();
    expect(find.byKey(const ValueKey('dlg-domain-$kEssential')), findsOneWidget);
    DialogueRepository.clearAll();
    await t.pump();
    expect(find.byKey(const ValueKey('dlg-domain-$kEssential')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  // embedInit 은 한 실행에 한 번만 도는 약속이라 통합 앱 쪽으로 한 번 부른다(단독은 옛 저장 옮기기 한 단계만 더 있음)
  test('embedInit(embedded: true) 는 서버가 답하지 않아도 바로 끝난다', () async {
    await HttpOverrides.runZoned(() async {
      final w = Stopwatch()..start();
      await embedInit(embedded: true);
      expect(w.elapsed, lessThan(const Duration(seconds: 2)));
      expect(Embed.embedded, isTrue);
      expect(UiLang.code, 'en'); // 내려받기 화면이 기기 언어로 나오게 번역은 이미 읽었다
      expect(UiLang.tr('나중에'), isNot('나중에'));
    }, createHttpClient: (_) => _Silent());
  });
}

/// 답하지 않는 인터넷.
class _Silent implements HttpClient {
  @override
  dynamic noSuchMethod(Invocation i) {
    if (i.isMethod && '${i.memberName}'.contains(RegExp('getUrl|openUrl|postUrl'))) return Completer<HttpClientRequest>().future;
    return null;
  }
}
