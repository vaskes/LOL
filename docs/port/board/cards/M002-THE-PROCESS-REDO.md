# M002 — THE PROCESS REDO (v2)

- Executor: Worker M002 (QwenFlash@llmhost1, session local-0436...04ba5), dispatched 2026-12-18 ~10:45 UTC
- Tickets: WSA-VIDEO-PIPELINE-V2.md (appendix): full TIM semantics from script_tim.cpp,
  evidence per sound (file:line / TIM opcode), negative evidence per silence, loop iteration,
  repair of the 41 broken members, rebuild into v2 catalogs, content acceptance.
- Status: **SUPERSEDED** — operator listening: BOAT reported silent (architect measured
  v2 BOAT audio present: OCEAN2@48ms corr 0.997 — operator had v1 file; episode recorded),
  BRIDGE audio/video out of sync (22 sounds bunched at 3.8-5.6 s of a 15.04 s clip + 9.5 s
  silence). Root cause: cinematic video built on the WSA own delay (160 ms/frame) instead of
  the chain pace (op6 x tick delays), and audio placed on the absolute chain clock instead of
  window-relative times.

---

## Appendix: original ticket (RU)

# ТИКЕТЫ V2: WSA → видеоролики — ПЕРЕДЕЛКА ПРОЦЕССА

**Исполнитель**: Worker M002 (Hermes gateway-сессия, dispatch_new.py на workstation),
провайдер QwenFlash@llmhost1. **Архитектор**: lands-of-lore-port. **Дата**: 2026-12-18 ~11:00 UTC.
**Основание**: оператор прослушал сборку v1 — BIGVIC.WSA.mp4 «неверная звуковая
дорожка», BOAT.WSA.mp4 «нет звуковой дорожки»; выборка по алфавиту → «вся сборка
косячная». Диагноз архитектора ниже — корневые причины процесса, не двух файлов.
**Правило v1→v2**: структура ≠ содержание. Приёмка v2 — по семантике (правильный
звук в правильное время, с доказательством), не по «mp4 валиден».

## 0. Измеренные корневые причины (все числа — мой замер 18.12, diag1-3)

1. **Неполное покрытие TIM-opcode'ов (главная причина «нет звука»)**: tim_voices.py
   v1 шёл только по opcode 0x02/0x03/0x08/0x09/0x0A/0x15. Реальные цепочки tim.json
   содержат и другие: BOAT.TIM (port/data/tim.json, offset ~6800) =
   `[24,0,1],[2,0,1,0,0,112,0,0,169],[23,0,1],[25,0,1,14,47],[6,8,1,0,0]…[6,8,1,0,9]`
   — opcode'ы 24/23/25/6 не декодированы вообще. Итог: BOAT → категория E «тишина в
   данных игры», хотя в игре он звучит (уши оператора) и в дереве есть кандидат
   ROWBOAT1.wav (game/audio/wav/sfx/voc.pak/ROWBOAT1.wav). Радиус: **69 кинематографических
   членов, из них 56 в категории E** — подозрение на массовую ложную «тишину».
2. **Склейка вместо тайминга (причина «неверная дорожка»)**: tools/kyra/bake_movies.py,
   build_audio (строки 47–94): звуки без at_frame клеятся последовательно (seq_cursor).
   BIGVIC: 5 привязок (DORSTNCL 808ms, BEZEL 2889ms, 1BOLTC **file=""**, 2BOLTC 1724ms,
   GOOD1 947ms) → mp4-аудио = ровно 6368ms = сумма четвёрки = последовательная склейка.
   При этом в json есть per-frame список tracks=[38,38,38,38,38,73,73,88,87,94,…] —
   тайминг игры в нём есть, а сборщик его игнорирует. Итог: все звуки не на своих
   местах = «неверная дорожка».
3. **Битые метаданные без гейта**: **41/296** json с duration_ms=0 И frame_delay_ticks=0
   (BIGVIC, BRUCLIFF, BRUFRANK, BRUSAM, BUCK1/3/4, COUNC1–4, DARK, …) → видео-тайминг
   достраивался fallback'ом; BIGVIC.mp4 = 9 кадров на 6.368s (кадры растянуты).
4. **Пустые привязки без гейта**: **6 членов** со звуками file="" — BIGVIC:1BOLTC,
   GUARD, OPEN, PGAS, PUMP5, YID2OPN. При этом 1BOLTC.wav СУЩЕСТВУЕТ
   (sfx/voc.pak/1BOLTC.wav) — экспорт потерял путь (баг резолва), а сборщик
   промолчал (continue вместо ошибки).
5. **Контентная валидация отсутствовала**: приёмка v1 = структура (ffprobe, существование
   файлов, −91dB у «тихих»). Семантика (правильный ли звук, во сколько мс) не проверялась
   ничем. Структурная валидация PASSED при семантически бракованной сборке.

## 1. Требования V2 (что переделать)

### T0. Полная семантика TIM (гейт)
- Прочитать рантайм `lolcore/game/script/script_tim.cpp` (TIMInterpreter::cmd_*) —
  полная таблица opcode → поведение: какие играют VOC, какие SFX-треки, какие музыку,
  какие кадры/слоты, что такое 6/23/24/25 (opcode'ы из BOAT.TIM).
- Гистограмма opcode'ов ВСЕХ цепочек port/data/tim.json → отчёт «что v1 упустил»
  (числа: сколько событий звука на декодированные vs нет).
- **Deliverable**: run/T0-TIM-SEMANTICS.md. **Acceptance**: письменная таблица
  opcode → поведение со ссылками на строки script_tim.cpp.

### T1. Ператрицевка всех 296 членов с полными семантиками
- Кинематографические (69): полный проход цепочек tim.json, ВСЕ звуковые события
  (любые opcode из T0), тайминг каждого события (задержки цепочки → мс), атрибуция
  к фильму по жизненному циклу слотов (0x02 инициализация / 0x03 освобождение),
  циклы — корректно (не «один линейный проход»).
- Скриптовые: НАСТОЯЩИЕ call sites (string index → функция-использование, а не таблица
  M.strings!), звуковые события с frame-таймингом (семантика tracks[] — per-frame
  назначение; сверить с кодом wsa_metadata.py), доказательство file:line.
- **Доказательство для каждого звука**: sounds[] entry = {name, wav, start_ms,
  evidence: "file:line" | "TIM:<chain>:<offset>:<opcode>"}. Тишина = negative
  evidence (что именно проверено и не найдено). Категория E делится: E1 = «тишина
  проверена» / E2 = «кандидаты есть, не разрешены».
- Именованные кандидаты (BOAT→ROWBOAT1 и т.п.) — отдельным списком, НЕ привязывать
  автоматически без доказательства из цепочки/скрипта.
- **Deliverable**: run/AUDIO-V2-TRACE.tsv (296 строк: member, category, n_sounds,
  evidences, silent_reason/negative_evidence). **Acceptance**: у BOAT и BIGVIC есть
  трассировка с opcode/file:line; 0 пустых file; 0 привязок без evidence.

### T2. Ремонт метаданных (41 член)
- Для каждого из 41 (duration_ms=0 И delay_ticks=0): восстановить делейт из скрипта
  (delay_source «the script» → тики из данных скрипта) или census; невозможно →
  флаг video-only (без достраивания!). Fallback'ы — только явные, все в отчёт.
- **Acceptance**: 41/41 задокументированы (восстановлен / video-only), 0 тихих fallback.

### T3. Асемблинг v2
- Placement по start_ms из T1 (НИКАКОЙ последовательной склейки); отсутствующий wav =
  ОШИБКА в отчёт (не skip); stereo→mono = sum/2 (не decimation samples[::2]);
  клип-длина = max(видео, аудио) с дополнением.
- **Deliverable**: tools/kyra/bake_movies_v2.py + run/audio-v2/<MEMBER>.wav +
  manifest (member → [(start_ms, wav, evidence)]).

### T4. Пересборка всех 296 в v2-каталоги
- run/movies-v2/*.mp4 + export/neural-v2/<MEMBER>/ (clip.mp4, audio_16k.wav, frames/).
- **run/movies, run/export, game/graphics/wsa/*.json v1 — НЕ ТРОГАТЬ** (сравнение);
  свои json — run/json-v2/. Видео: реальный делейт члена; video-only члены — без
  аудиодорожки ИЛИ с silent-дорожкой + флаг в tsv (решение задокументировать).
- **Acceptance**: 296/296 собрано или документированно пропущено; ffprobe-прогон
  0 битых; sum duration ≈ v1 ±10% (видео-часть).

### T5. Самоаудит и регресс (контентный!)
- Регресс-кейсы: **BIGVIC** (1BOLTC присутствует, звуки на своих start_ms, не склейка)
  и **BOAT** (звук из цепочки есть ИЛИ negative-evidence; ROWBOAT1 — в кандидатах).
- Fingerprint-выборка ≥10 клипов (разные категории A/B/E1/E2/cinematic): корреляция
  аудио клипа с ожидаемым wav (скрипт + числа в отчёт).
- **Список для прослушивания оператором**: 10–15 членов по категориям (пути mp4).
- **Acceptance**: регресс-кейсы пройдены или расхождение задокументировано;
  fingerprint-таблица есть; список прослушивания выдан.

## 2. Запреты (наследуются из v1 + новые)

- Basalt :8082 — прод, не трогать. /opt/*-сервисы, Mikrotik — не трогать.
- extracted/, game/audio/wav, game/graphics/png, run/movies, run/export, живые json v1 —
  read-only. Своё — в run/*-v2/ и export/neural-v2/.
- Никаких git commit/push.
- Гейт не прошёл — стоп и доклад. Не мерил — так и писать. Числа — только замеренные.
- **Новое**: не выдавать структуру за качество. Каждый звук — с доказательством;
  каждая тишина — с negative evidence. Сомнение — в отчёт, не в клип.

## 3. Отчётность

После каждого тикета — оператору: Step / Done / Gate / Not done / Next, числа.
Итог: run/REPORT-M002.md + tsv-файлы. Архитектор проведёт независимую контентную
валидацию приёмки (повторная трассировка выборки + fingerprint + сравнение v1/v2).
