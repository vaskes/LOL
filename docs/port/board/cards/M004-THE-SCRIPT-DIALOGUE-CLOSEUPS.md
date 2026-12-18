# M004 — THE SCRIPT DIALOGUE CLOSE-UPS (v4)

- Executor: Worker M004 (QwenFlash@llmhost1, session local-5e49...74eed9), dispatched 2026-12-18 ~12:15 UTC, 21600 s/300 turns
- Tickets: M004-prompt.md (appendix): research of the script-driven dialogue close-up mechanism
  (LEVEL8/22/23 + scene TIMs), class inventory, script-scene simulator (one clock for video and
  audio), rebuild into v4, acceptance on the operator core-6, LISTEN-V4.
- Status: **IN PROGRESS** — T0 done (run/SEMANTICS-V4-SCRIPT-SCENES.md: clock model, blocking
  primitives with cpp:line evidence; self-check ACCEPT: window 2688 ms = 1344 + 4x336, five
  playAnimationPart passes at delay 7; voice ACCEPT2@t0 via playSoundEffect(118)) and T1 done
  (run/T1-V4-CLASS.tsv: 141 of 246 silent-in-v3 members have TIM/call-site ties; 33 tim+callsite,
  6 tim-only, 102 callsite-only). Architect validation of T0/T1: ACCEPTED (independent probes:
  no tim.json string table contains BIGVIC/BRUFRANK/COMNDR2/ACCEPT — the binding runs through the
  script initAnimStruct(stringIdx) -> M.strings; scene-TIM names are scene strings, e.g. DARKVIC.TIM
  animates BIGVIC.WSA). Gate PASS; GO sent 2026-12-18 ~13:05 UTC (admission 9979cce8, session msgs 220).
- Acceptance core-6: ACCEPT (audio ACCEPT2@~0 corr >=0.9 AND video 2688 ms +-1 frame), BIGVIC,
  BRUCLIFF, BRUFRANK, COMNDR2, BRUSAM must SPEAK; distribution rule (last event + duration >= 80%
  of clip or documented reason); v1/v2/v3 untouched; zero commits by the worker.

---

## Appendix: original ticket (RU)

Ты — Worker M004 (медиа-проект WSA→видео, версия v4: СКРИПТОВЫЕ ДИАЛОГОВЫЕ
CLOSE-UP'ы — класс, который v1/v2/v3 не покрыли). Это НЕ LoL-порт.

Доступ: `ssh llmhost1` → ROOT=/home/vaskes/loltest/LOL.new; исходники движка —
/workspace/wt-ARCH/lolcore в ТВОЕЙ песочнице (script_tim.cpp, script_lol.cpp,
sound_lol.cpp, sound.cpp, lol.cpp, animator_tim.cpp, sequences_lol.cpp — ground truth).
v1/v2/v3-артефакты — READ-ONLY (run/movies*, run/audio*, run/export*, export/neural*,
run/json*, game/graphics/wsa/*.json, run/SEMANTICS-V3.md). Своё — в v4-каталоги
(run/movies-v4, run/audio-v4, run/json-v4, export/neural-v4, run/*-V4-*.tsv/md).

ПЕРВОЕ ДЕЙСТВИЕ: `ssh llmhost1 'echo OK'` — нет доступа: доклад и стоп.
После каждого тикета — отчёт оператору: Step / Done / Gate / Not done / Next, числа.
Гейт не прошёл — стоп и доклад. Не мерил — так и пиши. Истина движка > спеки
архитектора: если мои факты ниже расходятся с данными — следуй данным и зафиксируй
расхождение в отчёте (прецедент: M003 D1/D2 — architect misread tim.json layout).

== ОТЗЫВ ОПЕРАТОРА ПО v3 (2026-12-18, прослушивание LISTEN-V3) ==
- BOAT, BRIDGE v3 — ХОРОШИ (кинематическую модель v3 НЕ ТРОГАТЬ, passthrough).
- ACCEPT.WSA — РЕГРЕССИЯ: «в первом прогоне (v1) он был правильный» — v1 дал
  ACCEPT2.wav (1611 мс, track 118) в клип 1920 мс; v3 сделал silent (n=0).
- BIGVIC, BRUCLIFF, BRUFRANK, COMNDR2 — «все без звука. это close-портреты и они
  что-то произносят. у тебя все пустые». В игре они ГОВОРЯТ. v1 для BRUCLIFF/BRUFRANK/
  COMNDR2/BRUSAM тоже был silent — класс не покрыла ни одна версия.

== МОИ ИЗМЕРЕННЫЕ ОТПРАВНЫЕ ТОЧКИ (проверь сам, не верь на веру) ==
- v3 MANIFEST-V3: ACCEPT 1920ms silent n=0; BIGVIC 144ms silent; BRUCLIFF 144ms;
  BRUFRANK 128ms; COMNDR2 1152ms; BRUSAM 144ms — все n_sounds=0.
- v1 json (game/graphics/wsa/): ACCEPT sounds=[ACCEPT2 1611ms track118] delay_ticks=10
  frames=12; BIGVIC sounds=[DORSTNCL 808 track38, BEZEL 2889 track73, 1BOLTC file=""
  track88, 2BOLTC 1724 track87, GOOD1 947 track94] delay_ticks=0 frames=9;
  BRUCLIFF/BRUFRANK/COMNDR2/BRUSAM sounds=[] (COMNDR2 delay_ticks=8 frames=9).
- Уровни (имена членов в скриптовых строках, вызовы через string-индексы):
  ACCEPT@LEVEL8.INF; BIGVIC/COMNDR2/DARKVIC@LEVEL23.INF; BRUCLIFF/BRUFRANK/BRUSAM@LEVEL22.INF.
- tim.json: BRUCLIFF.TIM, BRUSAM.TIM, DARKVIC.TIM СУЩЕСТВУЮТ; ACCEPT/BIGVIC/BRUFRANK/
  COMNDR2 — НЕТ. v3-census: BRUCLIFF/BRUSAM = «no TIM window» (их TIM не инициализирует
  собственный WSA-слот — выясни, что в этих TIM: диалоговые цепочки? фон? op28/29?).
- v2-кандидаты BIGVIC (16 asm-сайтов): LEVEL23.INF.asm:2469/2501/2538/2583/2615
  (DORSTNCL×5), 2942/2992 (BEZEL×2), 3628-3694 (1BOLTC/2BOLTC/GOOD1) — v2 классифицировал
  как «monster-trigger хвосты, no timing». Оператор говорит: BIGVIC ГОВОРИТ → пересмотри
  классификацию, не принимай её на веру.
- 1BOLTC.wav есть на диске (sfx/voc.pak/1BOLTC.wav), но ОТСУТСТВУЕТ в index.tsv
  (дыра индекса v1) — ищи обходом каталога (прецедент v3).

== T0. ИССЛЕДОВАНИЕ МЕХАНИЗМА (гейт; полноразмерное, как SEMANTICS-V3) ==
Как игра собирает озвучку скриптовых диалоговых close-up'ов:
1. Скриптовый механизм: string-index → вызовы (playAnimationPart/startBackgroundAnimation/
   stopBackgroundAnimation и др. — таблица внешних opcode'ов script_lol.cpp 3252-3325 +
   реализации tlol_*); как член-портрет играется (окно, темп кадров, задержки);
   sequencing функций скрипта (вызовы, wait/frame-задержки — часы скрипта).
2. Роль сценных TIM: BRUCLIFF.TIM/BRUSAM.TIM/DARKVIC.TIM — что внутри (op28/29 dialogue,
   op10 voc, ext14 sfx?); как TIM-диалог связан со скриптовой сценой и портретом;
   TIMInterpreter dialogue-путь (script_tim.cpp: op28/29, checkSpeechProgress,
   speechEnabled ~1334, processDialogue).
3. Звук: sound_lol.cpp playSoundEffect/wavFileOf/voicePlay; последовательность голосовых
   строк в сцене (кто и во сколько мс их запускает).
Deliverable: run/SEMANTICS-V4-SCRIPT-SCENES.md (таблицы opcode/функция→поведение+время
со ссылками строк; часовая модель скриптовой сцены). САМОПРОВЕРКА: механизм ОБЯЗАН
объяснить (a) ACCEPT2@~0 в сцене пьедестала LEVEL8 (v1 был прав — оператор подтвердил),
(b) голосовую последовательность BIGVIC (уровень LEVEL23, 16 asm-сайтов).

== T1. ИНВЕНТАРЬ КЛАССА ==
Все члены 296, которые в v3 silent/candidates-only И имеют скриптовый call-site или
одноимённый сценный TIM → список + число (scope работы). Регрессионное ядро: ACCEPT,
BIGVIC, BRUCLIFF, BRUFRANK, COMNDR2, BRUSAM (+DARKVIC, если входит в 296).

== T2. СИМУЛЯТОР СКРИПТОВЫХ СЦЕН ==
Та же часовая дисциплина, что в TIM-sim v3: ОДИН час для видео и звука; window-relative
времена событий; каждому звуку — evidence (asm file:line / TIM:chain:instr:op); каждой
тишине — negative evidence; циклы/повторы — полная итерация.

== T3. ПЕРЕСБОРКА ЗАТРОНУТЫХ ЧЛЕНОВ → v4 ==
run/audio-v4 + MANIFEST-V4, run/movies-v4, run/json-v4, export/neural-v4/<M>/{clip.mp4,
audio_16k.wav,frames/}. Кинематографические члены (v3-валидированные: BOAT, BRIDGE,
SUNRISE, PIGGY, DEATH, RETURN1, CLOSEUP, SPARKLE и остальные 42) — PASSTHROUGH из v3 без
изменений; script-parts passthrough v2 — сохранить. Пересобрать только класс T1.

== T4. ПРИЁМКА (контентная) ==
- Ядро из 6 (ACCEPT, BIGVIC, BRUCLIFF, BRUFRANK, COMNDR2, BRUSAM): голос ЕСТЬ;
  fingerprint: ACCEPT→ACCEPT2 corr@start; BIGVIC→первый голос его последовательности;
  BRUCLIFF/BRUFRANK/COMNDR2/BRUSAM→первый найденный голос;
- правило распределения: «секунды звука → тишина» = ПРОВАЛ; последнее событие + его
  длительность ≥ 80% длины клипа ИЛИ документированная причина;
- видео-длина == окно сцены; v1/v2/v3 нетронуты (md5-выборка); git: ноль коммитов.

== T5. ОТЧЁТ + СПИСОК ПРОСЛУШИВАНИЯ ==
run/REPORT-M004.md (Step/Done/Gate/Not done/Next, числа, расхождения честно) +
run/LISTEN-V4.tsv: ядро-6 + члены класса T1 (пути run/movies-v4/, listen_for).

== ЗАПРЕТЫ ==
v1/v2/v3 read-only; extracted/, game/audio/wav — read-only. Basalt :8082 и /opt/* —
прод. Никаких git commit/push. Гейт не прошёл — стоп. Каждый звук — с доказательством;
каждая тишина — с negative evidence; структуру не выдавать за качество.
