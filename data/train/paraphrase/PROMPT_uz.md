# 젬마 바꿔쓰기 지시문 — 우즈베크어 (2026-12-03)

모델 `gemma4:31b-it-qat`(GB10 Ollama, temperature 0.7, num_ctx 4096, think 끔), 한 번에 회화 한 편. 실행 `tools/newconv/gemma_para.py`. `{제목}`·`{장면}` 은 편 머리의 한국어 제목·장면, 끝에 `번호. 화자: 우즈베크어 밑글` 줄이 붙는다.

```
Quyida oʻzbek tilini oʻrganayotgan chet ellik (A) va oʻzbek (B) oʻrtasidagi qisqa dialog berilgan. Vaziyat: {제목} — {장면}
Har bir qatorni maʼnosini, kimga aytilganini (siz/sen) va uzunligini taxminan saqlab, Toshkentdagi yoshlar ogʻzaki gapirgandek tabiiy qilib IKKI xil qayta ayting.
Qoidalar: faqat oʻzbek lotin alifbosi (oʻ, gʻ); ruscha soʻz qoʻshmang; {name} degan joyni oʻzgartirmang va unga qoʻshimcha qoʻshmang; kishi ismlarini oʻzgartirmang; bir nafasda aytsa boʻladigan qisqa boʻlsin.
Javob faqat JSON boʻlsin, boshqa soʻz yozmang: {"1":["...","..."],"2":["...","..."], ...}

1. A: …
2. B: …
```

## uz.jsonl 읽는 법
- `source` = 제미나이 검수 **전** 문장의 출처(g 젬마 그대로 · gc 젬마를 Claude 가 고침 · d 밑글 그대로). 검수로 바뀐 줄은 `review` 에 고치기 전 문장, `review_by: gemini`, `final` 이 검수 뒤 확정문.
- `variants` 의 첫 변형이 밑글과 같은 경우가 많다(젬마가 그대로 돌려준 것) — 밑글과 같은 변형은 `dropped` 에 넣지 않았다.
- `dropped.why` 는 고를 때 사유를 적어 두지 않아 「안 고름(사유 기록 없음)」 — 나쁜 문장이라는 뜻이 아니다. 다음 편부터는 버리는 사유(뜻 달라짐·비문·말씨)를 고르면서 적는다.
- 출처는 문장을 맞대어 정했다: 검수 전 문장이 밑글과 글자까지 같으면 d(젬마가 밑글을 그대로 돌려준 변형을 고른 줄 55개가 확정본 `review/l1.txt` 에는 gemma 로 적혀 있으나 여기서는 d), 젬마 변형과 같으면 g, 둘 다 아니면 gc.
