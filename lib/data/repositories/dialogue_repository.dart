import 'dart:convert';


import '../models/dialogue.dart';
import '../../services/script_sync.dart';

/// 회화 편 JSON 을 한 번 읽어 간직한다. 폴더 이름 `south` 는 깔린 앱·서버가 쓰는 자리 이름이라 그대로 둔다(우즈베크어는 방언 구분 없음).
class DialogueRepository {
  /// 새 회화(공통 원칙, 2026-11-03~) — `assets/data/dialogues/south/index.json` 이 편 파일 목록.
  static final DialogueRepository fresh = DialogueRepository._(
    'assets/data/dialogues/south/index.json',
    'new',
    '새 회화',
  );

  static DialogueRepository? byKey(String key) =>
      key == 'new' ? fresh : null;

  /// 저장소 식별 키(이어서 읽기 저장용)와 표시 이름.
  final String key;
  final String label;

  final String _assetPath;
  DialogueRepository._(this._assetPath, this.key, this.label);

  /// 회화 원고는 서버 판이 있으면 그것(ScriptSync), 없으면 앱 안 것. [p] = `assets/data/…` 전체 경로.
  static Future<String> _read(String p) => ScriptSync.instance.load(p.replaceFirst('assets/data/', ''));

  static List<DialogueRepository> get all => [fresh];

  /// 서버에서 새 원고를 받았으면 읽어 둔 회화를 버린다(다음 load 때 다시 읽음).
  static void clearAll() {
    for (final r in all) {
      r._cache = null;
      r._inflight = null;
    }
  }

  List<Dialogue>? _cache;
  Future<List<Dialogue>>? _inflight;

  Future<List<Dialogue>> load() {
    final c = _cache;
    return c != null ? Future.value(c) : _inflight ??= _load();
  }

  Future<List<Dialogue>> _load() async {
    const base = 'assets/data/dialogues/south/';
    final files = ((json.decode(await _read(_assetPath)) as Map<String, dynamic>)['episodes'] as List<dynamic>).cast<String>();
    final out = <Dialogue>[];
    for (var i = 0; i < files.length; i++) {
      final e = json.decode(await _read('$base${files[i]}')) as Map<String, dynamic>;
      final seg = files[i].split('/');
      out.add(Dialogue.fromEpisode(e, i + 1, domain: seg.length >= 3 ? seg[seg.length - 2] : ''));
    }
    return _cache = out;
  }
}
