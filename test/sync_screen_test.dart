import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uz_app/screens/sync_screen.dart';
import 'package:uz_app/core/ui_lang.dart';
import 'package:uz_app/services/content_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 묻지 않고 받지 않는다(사용자 승인 12-25): 누르기 전에는 파일 요청 0, 「나중에」는 그대로 멈춤·다시 묻지 않음, 설정에서 이어 받기.
/// 가짜 서버(HttpOverrides) — 목록 셋은 바로 답하고, 파일은 [gate] 가 열려야 답한다.
class _Server extends HttpOverrides {
  final int port;
  _Server(this.port);
  @override
  HttpClient createHttpClient(SecurityContext? c) => super.createHttpClient(c)
    ..connectionFactory = (uri, _, _) => Socket.startConnect('127.0.0.1', port);
}

void main() {
  testWidgets('첫 실행은 묻고, 「나중에」는 받지 않으며, 설정에서 이어 받는다', (t) async {
    final dir = Directory.systemTemp.createTempSync('sync');
    addTearDown(() => dir.deleteSync(recursive: true));
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    SharedPreferences.setMockInitialValues({});
    const files = 20;
    var asked = 0, ver = 1;
    var gate = Completer<void>();
    late HttpServer server;
    await t.runAsync(() async {
      server = await HttpServer.bind('127.0.0.1', 0);
      server.listen((q) async {
        final p = q.uri.path;
        try {
          if (p.endsWith('/manifest')) {
            q.response.write(json.encode({
              'base': 'http://art.test/art',
              'items': [
                if (p.contains('/audio/'))
                  for (var i = 0; i < files; i++)
                    for (final v in ['m', 'f']) {'episode': 'e1', 'turn': i, 'voice': v, 'key': 'audio/uz/e1/${i}_$v.mp4?v=$ver', 'ms': 1},
              ],
            }));
          } else {
            asked++;
            await gate.future;
            q.response.write('x');
          }
          await q.response.close();
        } catch (_) {}
      });
    });
    addTearDown(() => server.close(force: true));
    HttpOverrides.global = _Server(server.port);
    addTearDown(() => HttpOverrides.global = null);

    final sync = ContentSync.instance;
    Future<void> until(bool Function() ok) async {
      for (var i = 0; i < 200 && !ok(); i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(ok(), isTrue);
    }

    Future<void> open(Widget w) => t.pumpWidget(MaterialApp(key: UniqueKey(), home: w));
    Future<void> pause() => t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));

    // ① 처음 — 묻기만 하고 받지 않는다
    expect(await t.runAsync(() => sync.init()), isTrue);
    expect(sync.remaining, files);
    await open(const SyncScreen(next: Text('HOME')));
    expect(find.text('파일 $files개 · 약 1MB'), findsOneWidget);
    expect(find.textContaining('와이파이에서 받기를 권해요'), findsOneWidget);
    await pause();
    expect(asked, 0);

    // ② 「나중에」 — 앱이 열리고 받지 않으며, 다음에 켤 때 묻지 않는다
    await t.tap(find.text('나중에'));
    await until(() => find.text('HOME').evaluate().isNotEmpty && find.byType(SyncScreen).evaluate().isEmpty);
    await pause();
    expect(asked, 0);
    expect(await t.runAsync(() => sync.init()), isFalse);
    // 학습자 성별만 바꾼 것(받을 음성이 달라짐)으로도 다시 묻지 않는다 — 서버 것이 바뀌면 묻는다
    expect(await t.runAsync(() => sync.init(female: true)), isFalse);
    ver = 2;
    expect(await t.runAsync(() => sync.init()), isTrue);
    ver = 1;
    expect(await t.runAsync(() => sync.init()), isFalse);

    // ③ 설정에서 열기 → 받다가 「그만 받기」 → 정말 멈춤
    Future<void> openFromSettings() async {
      await open(Builder(builder: (c) => TextButton(onPressed: () => Navigator.push(c, MaterialPageRoute<void>(builder: (_) => const SyncScreen())), child: const Text('SET'))));
      await t.tap(find.text('SET'));
      await until(() => find.text('지금 받기').evaluate().isNotEmpty);
      await t.pump(const Duration(seconds: 1));
      await t.tap(find.text('지금 받기'));
      await t.pump();
    }

    await openFromSettings();
    await until(() => asked > 0);
    final n = asked;
    await t.tap(find.text('그만 받기'));
    await until(() => find.byType(SyncScreen).evaluate().isEmpty);
    gate.complete();
    await pause();
    expect(asked, n, reason: '멈춘 뒤에는 더 요청하지 않는다');
    expect(sync.downloading, isFalse);
    expect(sync.remaining, files);

    // ③-2 받다가 뒤로 가기로 나가도 멈추고, 바로 다시 눌러도 새로 받는다
    gate = Completer<void>();
    await openFromSettings();
    await until(() => asked > n);
    final n2 = asked;
    Navigator.of(t.element(find.byType(SyncScreen))).pop();
    await until(() => find.byType(SyncScreen).evaluate().isEmpty);
    expect(sync.downloading, isFalse);
    await pause();
    expect(asked, n2);
    gate.complete();

    // ④ 다시 열어 끝까지 받는다
    await openFromSettings();
    await until(() => find.text('모두 받았어요.').evaluate().isNotEmpty);
    expect(sync.remaining, 0);
    expect(sync.progress.value.phase, 'done');
    await t.tap(find.text('닫기'));
    await until(() => find.byType(SyncScreen).evaluate().isEmpty);
    expect(t.takeException(), isNull);
  });

  testWidgets('작은 화면(320×568, 글자 1.2배)에서 20개 언어 모두 넘치지 않고 번역이 나온다', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    addTearDown(() async {
      UiLang.code = 'ko';
      await UiLang.reload();
    });
    for (final l in UiLang.langs.map((l) => l.$1).where((c) => c != 'ko')) {
      UiLang.code = l;
      await t.runAsync(UiLang.reload);
      await t.pumpWidget(MaterialApp(
          key: ValueKey(l),
          builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.2)), child: w!),
          home: const SyncScreen(next: Text('HOME'))));
      await t.pump();
      expect(t.takeException(), isNull, reason: l);
      final texts = t.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? '').toList();
      expect(texts.length, greaterThanOrEqualTo(6), reason: l);
      expect(texts.where((s) => RegExp('[가-힣]').hasMatch(s)), isEmpty, reason: l);
      final src = File('lib/screens/sync_screen.dart').readAsStringSync();
      for (final m in RegExp("'([^'\$\n]*[가-힣][^'\$\n]*)'").allMatches(src)) {
        expect(UiLang.tr(m[1]!), isNot(m[1]), reason: '$l ${m[1]}');
      }
      expect(UiLang.tr('와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고, 설정에서 언제든 받을 수 있어요.').toLowerCase(), contains(UiLang.tr('나중에').toLowerCase()), reason: l);
    }
  });
}
