# M005 — THE COMPLETE SINGLE-PASS REBUILD (v5)

- Executor: Worker M005 (QwenFlash@llmhost1, session local-2d032c04…bf77d), dispatched 2026-12-18 ~15:35 UTC, budget 32400 s / 400 turns, admission b8abc517.
- Directive (operator, verbatim): «Он должен каждый файл из списка классифицировать по типу (интро, пролог, портрет, сцена в помещении с background и т.п.), выявить все звуки которые воспроизводятся игрой для каждого файла включая SFX и VOICE acting чтобы одним прогоном сделать все файлы. брак допустим скажем в 5-10% файлов.» — one pass over ALL 296: classification by type, the full sound inventory (voice acting + SFX), a single build, a batch acceptance with a MEASURED defect rate (tolerance 5–10%). No per-file polish loops in this ticket — defects go to a list as follow-up.
- Context: M004 (v4, dialogue close-ups, scope B = 103) continues in parallel as component + reference (its T0–T2 semantics and the v4 catalogs feed v5); v3 (cinematic, operator-verified BOAT/BRIDGE) is a reusable component. Watchdog: M004+M005-watchdog (5 m, inbox, per-worker STALL detection).
- Tasks: T0 CLASS-V5.tsv — all 296, one type each (intro-sequence, prologue, portrait-dialogue, scene-indoor, cinematic-tim, sfx-scene, ambient-silent, tim-op2-bound, other), driver evidence, zero unknowns; T1 INVENTORY-V5 — every voice + SFX per member with ms timing and file:line evidence, silence with negative evidence; T2 single-pass build of 296 (movies-v5/audio-v5/json-v5; engine-true pacing; sequential concatenation forbidden; masters 44.1k s16le no resampling; CRF≤16 preset slow AAC≥192k); T3 batch acceptance AUDIT-V5.tsv — 5 automatic checks per member, defect_rate = DEFECT/296 measured, defect list, no manual polish; T4 REPORT-M005.md (English) + LISTEN-V5.tsv (≥2 per type).
- Status: in progress — T0 dispatched; architect validation after T3/T5 (independent fingerprints + counters + defect rate), then the tools/docs commit per rule 6.

---

## Appendix: original ticket (RU)

# Worker M005 — THE COMPLETE SINGLE-PASS REBUILD (v5)

Ты — воркер M005. Задача от оператора (дословно, 18.12): «Он должен каждый файл из списка классифицировать по типу (интро, пролог, портрет, сцена в помещении с background и т.п.), выявить все звуки которые воспроизводятся игрой для каждого файла включая SFX и VOICE acting чтобы одним прогоном сделать все файлы. Брак допустим скажем в 5-10% файлов.» То есть: ОДИН прогон на все 296 членов — классификация, полный звуковой инвентарь (голос + SFX), сборка, пакетная приёмка с ИЗМЕРЕННЫМ процентом брака. Никаких точечных доделок поимённых файлов в этом тикете — дефекты фиксируешь в список, не полируешь вручную.

## Контекст

- Дерево: `llmhost1:/home/vaskes/loltest/LOL.new`. Git НЕ трогать: никаких commit/push. Свои файлы только в `run/*v5*` (данные) и `tools/kyra/v5/*` (скрипты). `extracted/`, `game/audio/wav`, `game/graphics/wsa` — read-only. Basalt :8082 и /opt/*-сервисы — прод, не трогать.
- Параллельно работает воркер M004 (диалоговый класс, v4-каталоги): его файлы `run/*v4*`, `run/REPORT-M004.md`, `run/scene_sim_v4.py` — для тебя READ-ONLY (не редактируй, не удаляй; читай и переиспользуй).
- Готовые компоненты (read-only):
  - `run/movies-v3/`, `run/audio-v3/`, `run/json-v3/` — 296 членов, кинематографический класс на chain-clock (опкоды TIM × задержки × 16 мс); оператор принял BOAT/BRIDGE; `run/AUDIT-V3.tsv` (182 строки, 0 FAIL), `run/SEMANTICS-V3.md` (chain-семантика движка).
  - `run/SEMANTICS-V4-SCRIPT-SCENES.md` — script-clock семантика (блокирующие примитивы, окно = [initAnimStruct, max(voice_end, anim_end)], 1 тик = 16 мс).
  - `run/T1-V4-CLASS.tsv` — 141 член, silent в v3 (33 tim+callsite, 6 tim-only, 102 callsite-only).
  - `run/T2-V4-EVENTS.tsv` (283 события), `run/T2-V4-WINDOWS.tsv` (135 окон), `run/json-v4/scenes-v4.json`, `run/json-v4/voice-durations-v4.json` (ffprobe-кэш голосов).
  - `tools/kyra/v3/` (tim_sim_v3, census_v3, emit_v3_t1, bake_v3, build_v3, audit_v3), `tools/kyra/` (trace_audio_v2, bake_movies_v2, build_movies_v2, metadata_v2_repair, export_neural), `tools/graphics/tim_voices.py`, `run/scene_sim_v4.py` (script-симулятор M004).
- Ground truth движка (исходники): `/workspace/wt-ARCH/lolcore/` в песочнице архитектора недоступна тебе — опирайся на SEMANTICS-V3/V4 (они выведены из исходников и сверены) и на артефакты. Ключевое: tim.json инструкция = `[op, delay, flag, params…]`, delay = индекс 1, флаг = индекс 2; тик = 16 мс; часы цепочки t(k) = 16 мс × Σdelay; ext-таблицы: intro ext4 processWsaFrame, outro ext12 displayAnimFrame, ingame ext14 playSoundEffect (vocIndex = [track*2], prIndex = [track*2+1]); playCharacterScriptChat гасит предыдущий голос, playDialogueTalkText ставит в очередь и не гасит; op29-диалог не останавливает цепь.
- Звуковые источники: `port/data/tim.json` (цепи TIM), `docs/port/scripts/LEVEL*.INF.lua` + `docs/port/census/asm/LEVEL*.INF.asm` (скриптовые вызовы), `game/sfx/voc.pak` (голоса + SFX, индекс `run/index.tsv` 5476 строк; помни: 1BOLTC.wav есть на диске но отсутствовал в index.tsv v1 — обходи каталогом).

## Тикеты

### T0 — классификация всех 296 (`run/CLASS-V5.tsv`)
Каждый член — ровно один тип (слова оператора, где применимо): `intro-sequence` (LOLINTRO/LOLFINAL через BASE-интерпретатор), `prologue`, `portrait-dialogue` (close-up, говорит — tlk-голос), `scene-indoor` (сцена в помещении с background), `scene-outdoor`/`cinematic-tim` (цепь TIM), `sfx-scene` (звук — SFX, без голоса), `ambient-silent` (тишина с negative evidence), `tim-op2-bound` (привязка через initWSA внутри TIM), `other` (документировать). Колонки: member, type, driver_evidence (script:line / TIM:instr / sequence), sounds_expected (voice/sfx/both/none), window_source (v3-manifest / v4-windows / computed). Гейт: 296 строк, ноль «unknown» — каждому члену тип + evidence.

### T1 — полный звуковой инвентарь на члена (`run/INVENTORY-V5.tsv` + `run/json-v5/inventory-v5.json`)
Для каждого из 296: ВСЕ звуки, которые игра воспроизводит в окне члена — voice acting (файл tlk-голоса) И SFX (имя в voc.pak) — с таймингом (мс от начала окна) и evidence (file:line вызова / TIM-опкод / кадр последовательности). Источники по типам: cinematic-tim → v3-манифесты (сверены оператором) + проверка пропусков (v3-аудит: 43 члена sync>10% — проверь); portrait-dialogue → события симулятора (T2-V4-EVENTS), класс покрыт M004; sfx-scene → трейс playSoundEffect/ext14 (sfxIndex → voc.pak) по LEVEL*.INF.asm/lua; tim-op2-bound → парсер TIM op2/initWSA (привязка члена внутри TIM — DRNATHAN, LIZ_BIRD, LYNN1/2, ROLAND1/2 и прочие); ambient-silent → negative evidence (где искал, чего не нашёл). Гейт: 296 записей; каждому ожидаемому звуку — evidence; каждой тишине — negative evidence.

### T2 — ОДИН прогон сборки всех 296 (`run/movies-v5/`, `run/audio-v5/`, `run/json-v5/` — по 296 файлов)
Один пайплайн, все 296: видео — окно и темп по engine truth (chain-clock для TIM-классов = правила v3; script-clock для скриптовых = правила v4-симулятора); аудио — полная звуковая дорожка из T1-инвентаря (voice+SFX, размещённые по мс событий; последовательная склейка ЗАПРЕЩЕНА; наложения по семантике движка). Качество: мастера 44.1k mono s16le БЕЗ ресемплинга; mp4 CRF≤16 preset slow, AAC ≥192k. Гейт: 296 mp4 ffprobe-clean (длительность > 0, видео+аудио потоки), Σ-длительности записаны.

### T3 — пакетная приёмка, ИЗМЕРЕННЫЙ процент брака (`run/AUDIT-V5.tsv`)
Автоматические проверки на КАЖДОМ члене: (a) звук ожидаем, но аудио тихое (volumedetect mean ≤ −45 dB) → DEFECT; (b) fingerprint главного звука (голос/SFX из инвентаря против аудио клипа в момент события; corr ≥ 0.9 цель, ≤ 0.5 → DEFECT; контроль +1 с ≈ 0); (c) окно vs engine truth ± 1 кадр (± 20 мс) → иначе DEFECT; (d) распределение: последнее событие + его длительность ≥ 80% длины клипа ИЛИ документированная причина → иначе DEFECT; (e) silent-класс: тишина подтверждена + negative evidence на месте → OK. Выход: ** defect_rate = DEFECT/296 (операторский допуск 5–10% — репортни измеренное число)** + список дефектов (member, check, reason, suggested_fix). Ручную полировку НЕ делать — дефекты уходят follow-up'ом.

### T4 — отчёты
`run/REPORT-M005.md` (АНГЛИЙСКИЙ): сводка классификации по типам (с числами), статистика инвентаря (всего звуков, voice vs SFX, покрытие evidence), defect_rate + список дефектов, карта переиспользования (v3/v4), discrepancies D1..Dn. `run/LISTEN-V5.tsv` — выборка ≥ 2 члена на каждый тип с fingerprint-корреляциями. `CLASS-V5.tsv` + `INVENTORY-V5.tsv` — для коммита на доску (закоммичу я после валидации).

## Режим работы

- АНТИ-СТОП: не завершай ход, пока артефакты T0–T4 не на диске. Вопросы в рамках тикета — решай сам и фиксируй в REPORT §Decisions. Останавливайся только при гейт-FAIL после двух попыток или исчерпании бюджета.
- Если бюджет кончается — напиши `run/M005-PROGRESS.md` (что готово, что осталось, команды продолжения) и отчёт в сессию.
- Отчёт по каждому гейту: Step / Done / Gate / Not done / Next — только измеренные числа; не мерил — так и скажи.
- Бюджет: 32400 s / 400 ходов. Начинай с T0.
