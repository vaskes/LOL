# M001 — THE WSA VIDEO PIPELINE (v1)

- Executor: Worker M001 (Qwen4@workstation route via Hermes dispatch, later QwenFlash@llmhost1 pattern)
- Dispatched: 2026-12-18 ~03:30 UTC; tickets: docs/media/board/cards/ (this file, appendix)
- Status: **SUPERSEDED** — operator rejected the batch after listening (BIGVIC.WSA.mp4
  wrong audio track; BOAT.WSA.mp4 no audio). Root causes (measured): incomplete TIM
  opcode coverage (v1 tim_voices.py walked only 0x02/0x03/0x08/0x09/0x0A/0x15; BOAT.TIM
  uses 24/23/25/6 — undecoded), sequential gluing instead of frame timing (build_audio
  seq_cursor), 41/296 json with duration_ms=0 ungated, 6 empty-file bindings, and
  structural-only acceptance.
- Architect validation at the time: structural PASSED (296/296 probe-clean) — missed the
  semantics; lesson recorded in skills (structure is not acceptance).

---

## Appendix: original ticket (RU)

# ТИКЕТЫ: WSA → видеоролики для нейрообработки

**Исполнитель**: Worker M001 (Hermes gateway-сессия, dispatch_new.py на workstation),
провайдер QwenFlash@llmhost1, бюджет 14400 s / 250 ходов. **Архитектор**:
lands-of-lore-port (Hermes). **Дата**: 2026-12-18 ~03:30 UTC. **Дедлайн**: к утру;
отчёт оператору после каждого тикета (прогресс виден в UI Hermes-сессии M001).

## 0. Цель

Из сырых данных игры — проверенные видеоклипы (mp4) и чистое аудио по каждому из
296 WSA-фильмов, упакованные для нейрообработки. Сейчас: JSON-метаданные собраны,
но видео не собирается и звук не воспроизводится.

## 1. Проверенный контекст (факты, замерены 2026-12-18; расхождения — писать в отчёт, а не молча чинить)

Дерево: `ROOT = /home/vaskes/loltest/LOL.new`.

- **Сырые WSA**: 2251 файл в `ROOT/extracted/data/*.pak` (raw, таблица offset'ов в
  начале; НЕ менять). Движковый декодер видео — `lolcore/game/graphics/wsamovie.cpp`
  (790 строк, WSAMovie_v1/v2, decodeFrame4/decodeFrameDelta, WF_XOR) — только кадры.
  Есть ли в WSA аудиодорожка — НЕ проверено (решает T0).
- **Метаданные**: `ROOT/game/graphics/wsa/<MEMBER>.json` — 296 файлов. Схема
  (замер на ACCEPT.WSA.json): верхний уровень `{delay_source, duration_ms, folder,
  frame_delay_ticks: 10, frames: 12, height, member, scenes[], sounds[], tick_ms: 16,
  width}`; `scenes[]` = `{background (CPS), palette, script, x, y, duration_ms,
  frame_delay_ms, tracks[]}`; `sounds[]` = `{file ("sfx/voc.pak/ACCEPT2.wav" —
  путь относительно game/audio/wav), name, duration_ms, track}`.
- **Кадры**: `ROOT/game/graphics/png/WSA/<MEMBER>/frame_NNN.png` — 296 каталогов.
  Композиты `<MEMBER>@<BACKGROUND>@<x>x<y>` — **0 (ноль)**; их требует
  bake_animation.sh ("make the pack with: bash tools/kyra/run_port.sh pack").
- **Аудио**: `ROOT/game/audio/wav/{voice,sfx,music}` — 5763 wav (pcm_s16le, 44100 Hz,
  mono), `index.tsv` — 5476 строк. Аудио-ассеты на месте; ACCEPT2.wav есть.
- **Сборщик**: `ROOT/tools/kyra/bake_animation.sh <MEMBER> [out]` — баги, найденные
  чтением кода 18.12:
  1. читает `frame_delay_ms` из верхнего уровня JSON — его там НЕТ (он в `scenes[]`)
     → всегда fallback 160 мс;
  2. `scale=640:400` фиксированный — искажает пропорции (кадры, например, 176×120);
  3. один member за вызов, батча нет;
  4. `ROOT/run/` — 0 mp4;
  5. `-shortest` обрезает аудио или видео.
- **Решение оператора (2026-12-18)**: (1) код выгрузки JSON (wsa_metadata.py)
  «делает неаккуратно: много где отсутствует звук, хотя в игре он есть» → T3
  включает аудит покрытия звука и правку экспорта; (2) качество ассетов сохранять
  на максимально возможном уровне → нативные разрешения, мастера без ресемплинга,
  максимум качества кодирования.
- `ROOT/bin` пуст; `run_port.sh pack` может требовать собранный bin/lolcore
  (`tools/build.sh`). Fallback T1 — композиты чистым Python (рецепт в T1).
- Инструменты: ffmpeg/ffprobe 8.0.1 ✓, python3 ✓.
- Провенанс png-дерева: `ROOT/game/graphics/png/manifest.tsv` (tool
  `build_pack_colours.py`, commit 17da676b...). Логика сцен/кино: функции
  `movies_of_pack`, `scenes_of_census`, `cinematic_members` в
  `ROOT/tools/graphics/wsa_metadata.py` (482 строки).
- Зеркало тулов — репозиторий gitea `vaskes/LOL` (tools/graphics/wsa_metadata.py там
  есть). Интеграция результатов в репо — позже, по отдельной команде оператора.

## 2. Запреты

- Basalt (`:8082`) — прод: не перезапускать, не грузить. `/opt/*`-сервисы и
  Mikrotik не трогать.
- `extracted/` (сырьё) и `game/audio/wav` (готовое аудио) — read-only. Свои результаты
  класть в `run/` и `export/`.
- Никаких git commit/push в gitea.
- Гейт не прошёл — остановиться на тикете и доложить; не обходить.
- Не мерил — так и писать в отчёте; не выдумывать числа.
- Не деградировать исходные ассеты (extracted/, game/audio/wav, кадры): мастера
 remain без изменений, производные — в максимальном качестве.

## T0. Аудит и репро (гейт для T1–T5)

1. Инвентарь: 2251 WSA по пакам; из них 296 с json. Остальные сгруппировать по
   именам/размерам (гипотеза: аудио-WSA, не кино) — только числа.
2. Формат WSA: hexdump-5 файлов разных типов (ACCEPT.WSA и SNOW.WSA из pak,
   RICHARD3.WSA, GASEXP2.WSA, THRNDOOR.WSA): таблица offset'ов, размеры блоков;
   сверить с парсингом wsamovie.cpp. **Ответить: есть ли в WSA аудиодорожка или
   он видео-only** (от этого зависит, чинить декод звука или только mux).
3. Репро текущего провала: `bash tools/kyra/bake_animation.sh ACCEPT.WSA` → точная
   ошибка; `bash tools/kyra/run_port.sh pack` → что требует (bin?).
4. spot-check качества json (10 файлов): frames vs scenes/parts, sounds[].duration_ms
   vs duration_ms, tracks — расхождения зафиксировать.

**Deliverable**: `ROOT/run/AUDIT-T0.md` (числа, ответы, логи репро).
**Acceptance**: письменный ответ «WSA с аудио / видео-only» + «где именно ломается
сборка» со ссылками на файлы/строки.

## T1. Композиты (296)

Рецепт (уточнить по `wsa_metadata.py` и `build_pack_colours.py`): для каждого
`scenes[]`: фон `png/CPS/<background>/...` + наложение кадров
`png/WSA/<MEMBER>/frame_NNN.png` в (x, y) → каталог
`png/WSA/<MEMBER>@<BG>@<x>x<y>/frame_NNN.png`.
- Если `run_port.sh pack` строит это сам (после при необходимости build bin) —
  использовать его; иначе — `tools/graphics/build_composites.py` (новый, чистый python).
- Проверка покрытия: у каждого из 296 ≥1 композит; число кадров == frames из json;
  пропуски — в tsv.
- Spot-check 3 композитов: размеры == фоновые, кадр на месте (пиксель-диф или vision).

- Композит в **нативном разрешении** (размер фона), без масштабирования; сырые
  кадры не менять.

**Deliverable**: композиты + `ROOT/run/COMPOSITES-T1.tsv`.
**Acceptance**: ≥290/296 или документированный список пропусков с причинами.

## T2. Делейты и метаданные

- Исправить чтение делейта: `frame_delay_ms` из `scenes[]` (либо
  `frame_delay_ticks × tick_ms`); мультисценные WSA → сегменты
  `[{start_ms, dur_ms, fps}, ...]`.
- Пересобрать json (patch wsa_metadata.py или отдельный скрипт); отчитаться,
  у скольких из 296 делейт отличается от fallback-160 мс.

**Acceptance**: сборщик получает реальный fps на сцену; числа в отчёте.

## T3. Аудио: покрытие, синхрон, качество (требование оператора: «много где отсутствует звук, хотя в игре он есть»)

0. **Аудит покрытия**: по каждому из 296 json — сверить `sounds[]` с
   (a) `game/audio/wav/index.tsv` (5476 строк) и деревом wav (5763 файла),
   (b) ссылками на звук в скриптах сцен: loadSoundFile/playSound в соответствующих
   LEVEL*.INF.asm (поле scenes[].script) с привязкой к member,
   (c) именами из того же пака (ACCEPT2/ACCEPT3... и т.п.). Посчитать: у скольких
   json sounds[] пуст или неполон; сколько звуков игры НЕ попало в json.
1. **Правка экспорта**: patch `wsa_metadata.py` — все звуки сцены, присутствующие
   в игре, должны попадать в json; перегенерировать json; отчитаться счётчиками
   до/после (сколько добавлено, какие файлы остались без звука и почему).
2. По каждому `sounds[]`: wav существует + ffprobe (codec/rate/channels/duration);
   проверить 44100 mono s16le; на трек клипа: один sound → как есть; несколько/tracks
   → склейка по таймингам json (правила задокументировать в отчёте).
3. Синхрон: wav duration_ms vs json duration_ms vs frames×delay — расхождения >10%
   в tsv.
4. Если T0 нашёл аудио внутри WSA — декодировать его (метод из T0) и сверить с wav.

**Deliverable**: `ROOT/run/AUDIO-T3.tsv` (включая покрытие: пусто → добавлено) +
патч экспорта.
**Acceptance**: аудит покрытия задокументирован числами; у 296/296 клипов есть
аудиодорожка ИЛИ документированная причина тишины; мастера wav не ресемплились.

## T4. Асемблер v2 + батч

- Новый `tools/kyra/bake_movies.py` (батч): json → сегменты (T2) + композит-кадры
  (T1) + аудио (T3) → `run/movies/<MEMBER>.mp4`:
  H.264, yuv420p, **чётные размеры, пропорции без искажений** (ширина/высота из json;
  при нечётности — pad, не stretch), **нативное разрешение кадров** (даунскейл
  только если это явно потребуется целевой нейромодели), видео в максимальном качестве
  (CRF ≤ 16, preset slow или эквивалент), аудио AAC 44.1k ≥ 192k + оригинальный wav
  как sidecar-мастер; длина = max(видео, аудио) с дополнением (не `-shortest`);
  fps по сегментам.
- Прогнать все 296; каждый результат ffprobe-валидировать: потоки (h264+aac),
  длительность ±10% от ожидаемой, размеры. Логи провалов — с причинами.

**Deliverable**: `run/movies/*.mp4` + `ROOT/run/BUILD-T4.tsv` (member, mp4, duration,
size, status).
**Acceptance**: ≥95% из 296 собрано и провалидировано; остальное — документировано.

## T5. Экспорт для нейрообработки (stretch — если осталось время)

- `export/neural/<MEMBER>/`: `clip.mp4` (копия из T4), `audio_16k.wav` (16000 Hz mono
  s16le — для речевых моделей; **производный**, мастер остаётся 44.1k), `frames/`
  (кадры композита).
- **Открытый вопрос оператору**: какая нейромодель/цель? До ответа — делать все три
  формата (Basalt :8082 принимает video/image/text — mp4 подходит; 16k mono — для STT).

**Deliverable**: скрипт экспорта + 3 проверенных sample-клипа (ffprobe).

## T6. Итоговый отчёт

`ROOT/run/REPORT-T6.md`: счётчики (композиты ?/296, собрано ?/296, экспортировано ?,
провалы), ссылки на все tsv, список Not done, что не мерил.
Формат по тикетам: **Step / Done / Gate / Not done / Next** — только числа и факты.

## 3. Запуск исполнителя

Worker M001 получает self-contained промпт (`/opt/hermes/data/tasks/M001-prompt.md`
на workstation, диспатч через dispatch_new.py, сессия видна в UI Hermes).
Оригинал тикетов: `ROOT/docs/tickets/WSA-VIDEO-PIPELINE.md` на llmhost1 (md5
сверялся при доставке). Первое действие worker'а — проверка `ssh llmhost1 'echo OK'`;
нет доступа — доложить и стоп, не обходить.
