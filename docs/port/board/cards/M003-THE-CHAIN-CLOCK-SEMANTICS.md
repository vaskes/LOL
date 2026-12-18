# M003 — THE CHAIN-CLOCK SEMANTICS (v3)

- Executor: Worker M003 (QwenFlash@llmhost1, session local-d0cb...7818), dispatched 2026-12-18 ~10:45 UTC, 21600 s/300 turns
- Tickets: M003-prompt.md (appendix): full-scale research (script_tim.cpp exec semantics,
  external opcode tables, animator/sound), chain simulator with self-checks, re-trace of all
  296 (cinematic: one clock for video and audio; script-driven: own delay), rebuild into v3,
  content acceptance (BRIDGE distribution rules), LISTEN-V3.
- Status: **CINEMATIC CLASS VERIFIED; close-up class open** — operator listening: BOAT and
  BRIDGE GOOD (v3 accepted); ACCEPT regression (v1 had ACCEPT2@0, v3 silent); BIGVIC/
  BRUCLIFF/BRUFRANK/COMNDR2/BRUSAM silent though they speak in-game (script-driven dialogue
  close-ups — class never covered by any version; BRUCLIFF/BRUFRANK/COMNDR2 were also silent
  in v1).
- Architect independent validation (2026-12-18): 296/296 movies-v3 probe-clean, total 908.1 s;
  own fingerprint 5/5 (BOAT 1.000, BRIDGE 0.984, SUNRISE 0.999, DEATH 1.000, PIGGY 1.000,
  all lag 0, controls ~0); BRIDGE clip 13.232 s = independent sum of delay words 827 ticks x 16 ms;
  22 events distributed 1088-11152 ms window-relative; v1/v2 untouched (ACCEPT json md5
  05347bd3..., movies-v2 296); zero git commits (HEAD ce93906 at the time).
- Corrections recorded: the architect's M003 defect numbers (1888 ms / 64-1840 ms) were WRONG
  (misread of the tim.json instruction layout [op, delay, flag, params]); the worker verified
  against the generator (build_port_tim.py:87) and the original file (1321 instructions,
  0 divergences), followed engine truth and documented the discrepancy (D1/D2). Engine truth
  beats the architect's spec.

---

## Appendix: original ticket (RU)

Ты — Worker M003 (медиа-проект WSA→видео, версия v3: полноразмерное исследование
семантики звука игры + пересборка). Это НЕ LoL-порт.

Доступ: `ssh llmhost1` → ROOT=/home/vaskes/loltest/LOL.new; исходники движка —
/workspace/wt-ARCH/lolcore в ТВОЕЙ песочнице (script_tim.cpp, script_lol.cpp,
animator_tim.cpp, sound.cpp, lol.cpp — ground truth). Артефакты v1/v2 — read-only
(run/movies, run/movies-v2, export/*, run/audio-v2, run/json-v2). Своё — в v3-каталоги
(run/movies-v3, run/audio-v3, run/json-v3, export/neural-v3, run/*-V3-*.tsv/md).

ПЕРВОЕ ДЕЙСТВИЕ: `ssh llmhost1 'echo OK'` — нет доступа: доклад и стоп.
После каждого тикета — отчёт оператору: Step / Done / Gate / Not done / Next, числа.
Гейт не провален — стоп и доклад. Не мерил — так и пиши.

== ДЕФЕКТЫ, ПОДТВЕРЖДЁННЫЕ АРХИТЕКТОРОМ (воспроизведи сам, потом чини) ==

1. BRIDGE.WSA (оператор: «звуки за секунды, дальше тишина, нет синхронизации»):
   Играет BRIDGE из LOLINTRO.TIM chain0 (tim.json → tim → LOLINTRO.TIM):
   - instr234: op2 INIT-WSA slot=1, strIdx=19 («BRIDGE»), instr352: op3 UNINIT;
   - окно = 118 инструкций × 1 тик × 16 мс = **1888 мс**; op6 DISPLAY-FRAME = **94
     шт = ровно 1 на кадр** (кадры идут по 16 мс, НЕ по собственным 160 мс!);
   - 22 события op10 PLAY-VOC на instr 238..349 → window-relative **64..1840 мс**
     (равномерно по всему окну: 238,244,250,256,262,268,273,274,275,276,277,288,299,
     310,318,319,321,327,333,339,345,349);
   - slot→string: 28=frank6.voc, 22=MESNGR, 23=RICH3, 29=pick1, 27=frank8, 25=frank11,
     26=frank3 (strings[LOLINTRO.TIM]);
   - v2 построил клип 15.04 с (94×160 мс собственная задержка — в 10 раз дольше игрового
     окна) и разложил аудио по АБСОЛЮТНОМУ часовому времени цепочки (instr×16 = 3808..
     5584 мс, без вычета начала окна 234×16=3744 мс) → звук скучен в первых секундах
     клипа, хвост 9.5 с — тишина, синхронизации с картинкой нет.
2. BOAT.WSA: v2-файл аудио-корректен (OCEAN2@48 мс, корреляция архитектора 0.997,
   звук по всем 9.34 с: −14…−16 dB) — вероятно, оператор слушал v1 (run/movies/,
   2.72 с, тишина). Тем не менее в v3 проверьsemантику окна BOAT.TIM сама (chain:
   [24],[2,slot,...,112,169],[23],[25,0,1,14,47],[6,8,1,0,N]… — посчитай op6, найди
   op3, построй окно иRelative-таймлайн).
3. ГЛАВНЫЙ ПРОЦЕССНЫЙ ВЫВОД: v2 смоделировал только размещение событий, но не
   часовую модель игры. Видео кинематографических членов должно идти по темпу цепочки
   (op6 × tick), аудио — по window-relative времени тех же событий. Одна и та же цепочка
   — один час для видео и звука.

== T0. ПОЛНОЕ ИССЛЕДОВАНИЕ СЕМАНТИКИ (гейт; «полноразмерное исследование») ==
Прочитать ВЕЗДЕ (не по диагонали): script_tim.cpp (1460 строк) целиком — exec()
(383–447: реальное время `cur.nextTime <= getMillis()`, `nextTime += ip[1]*tickLength`,
return −1/−2/−3/22), таблица команд (1161–1201), ВСЕ cmd_* реализации (initWSA 886:
slot,x,y,offscreen,flags + text-офсет имени; uninitWSA; wsaDisplayFrame 990:
displayFrame(param[0],drawPage2,param[1]); loadVocFile; playVocFile 1045: volume=
param[1]*255/100; setLoopIp 1074 / continueLoop 1079 / resetLoopIp 1097; execOpcode
1110 → внешние таблицы; resetAllRuntimes 23; processDialogue 28 / dialogueBox 29;
stopAllFuncs 1), script_lol.cpp 3252–3325 (внешние opcode-таблицы intro/outro/ingame;
ext14 playSoundEffect → kLoLIngameSfxIndex[i].soundIndex → kLoLIngameSfxFiles → wav),
animator_tim.cpp + lol.cpp (1648,1666,1902 — шаг кадра/тика), sound.cpp (voicePlay/
wavFileOf 220–276 — языковой выбор wav).
Отвечать письменно (SEMANTICS-V3.md, run/): часовая модель цепочки (реальное время vs
инструкции); окно фильма = op2..op3 (слоты, несколько цепочек/func, kCountFuncs);
темп кадров в кинематографике (op6×tick) vs собственная задержка WSA (script-режим);
время событий = window-relative; циклы op20/21/22 (итерации по накопленной задержке
до reset/uninit); диалог op28/29 (pause? return −3 → default — что реально происходит
с часами цепочки); ext-opcode'ы (какие играют звук: ext14 и др.); громкость param;
жизненный цикл слотов voc (op8/op9/op10).
Acceptance: таблица opcode→поведение+время со ссылками строки; BRIDGE воспроизведён
цифрами из дефекта №1; BOAT окно построено.

== T1. СИМУЛЯТОР ЦЕПОЧКИ ==
Модель, воспроизводящая exec(): инструкции со задержками в тиках (×16 мс), реальная
последовательность, op6-кадры, op10/ext14-события (absolute→window-relative), циклы
полной итерации, op2/op3-окна фильмов. Самопроверки: BRIDGE (окно 118 тиков/1888 мс,
94 кадра, 22 события @64..1840 мс), BOAT, SUNRISE (34 звука), WESTWOOD, DEATH, PIGGY.
Выход на члена: {window_start_ms, window_dur_ms, frames, frame_times[], events[(t_rel_ms,
slot, wav, volume, evidence)], video_pace_ms_per_frame}.

== T2. ПЕРАТРИЦЕВКА ВСЕХ 296 ==
Кинематографические: окно+события+видео по цепочке (видео = кадры × темп цепочки);
script-driven: собственная задержка (поведение v2, не ломать); циклы — полная итерация;
аудио и видео из одного часа. Каждому звуку — evidence (file:line/TIM:chain:instr:op);
каждой тишине — negative evidence.

== T3. ПЕРЕЗАПЕЧЬ/ПЕРЕСОБРАТЬ ВСЕ 296 В v3 ==
run/audio-v3 + MANIFEST (start_ms window-relative + evidence), run/movies-v3 (H.264
CRF16 preset slow, yuv420p, native res pad-to-even, AAC 192k 44.1k mono, длина =
max(видео,аудио)), run/json-v3, export/neural-v3/<M>/{clip.mp4,audio_16k.wav,frames/}.

== T4. ПРИЁМКА (контентная, не структурная) ==
- BRIDGE.WSA: клип ≈1888 мс (±1 кадр), 22 звука, первый ≤100 мс, последний ≥
  (окно−200 мс), разрывов тишины >500 мс внутри окна НЕТ;
- BOAT.WSA: звук есть по всей длине (OCEAN2), окно задокументировано;
- КАЖДЫЙ клип со звуком: последнее событие + его длительность ≥ 80% длины клипа,
  ИЛИ документированная причина (склейка/окно); скученность «секунды звука → тишина»
  = ПРОВАЛ приёмки;
- видео-длина кинематографических членов == окно цепочки (±1 кадр);
- fingerprint ≥8 клипов (своя корреляция на expected start, контроль ≈0);
- v1/v2 нетронуты (md5-выборка), git: ноль коммитов.
Acceptance: всё выше числами; провалы — список с причинами.

== T5. ОТЧЁТ + СПИСОК ПРОСЛУШИВАНИЯ ==
run/REPORT-M003.md (Step/Done/Gate/Not done/Next, числа, расхождения — честно) +
run/LISTEN-V3.tsv: 15 членов по категориям (ОБЯЗАТЕЛЬНО BRIDGE, BOAT, SUNRISE, PIGGY,
DEATH, TOADY, CHIEF2, DROEK1C, DRA_FACE, PUMP4, TAUNT, DAWN +3 на выбор) с путями
run/movies-v3/*.mp4.

== ЗАПРЕТЫ ==
extracted/, game/audio/wav (мастера), артефакты v1/v2 — read-only. Basalt :8082 и
/opt/*-сервисы — прод. Никаких git commit/push. Гейт не прошёл — стоп. Не выдавать
структуру за качество: каждый звук — с доказательством, каждый клип — с распределением.
