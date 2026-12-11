# WORKSTATE — атрибуция фонов сцен (волна 2026-12-11)

Точка восстановления. Машина выключается, продолжим через полчаса.

## Состояние
- **GitHub main: `de2dbb1c`** (kit `/workspace/lol`, vaskes/LOL). Стенд `/opt/lol` синхронен (tool-файлы), пак испечён.
- **121 movie с фонов сцены.** Пак: 521 member, 10549 PNG, ~78 MB.
- Гейты все зелёные: composite **116/2016/0**, check_pack_palettes 0/0, check_wsa_page 0, cinematic ok, пак rc=0/0 ошибок.
- Цепочка пушей сегодня: `34eb272d → 0d3a5838 → 4dd61789 → d184f372 → cb0415bb → 125f995a → d1743b5c → d526d019 → c5835a21 → f1c4dedf → 4718524a → cee3eb35 → 99a348ea → de2dbb1c`.

## Механизм (находки движка — важное)
- **Name-based auto-load**: `script_tim.cpp:651` `TIMInterpreter::initAnimStruct`, при `wsaFlags & 4` грузит `"<member>.CPS"` + `setComposite(true)`; `wsamovie.cpp:360` `displayPackComposite` — «the CPS of the same name». (YFLETCH/VICSMITH/SADIE/DARKCOM/TALAMSCA.)
- **TIM-driven позиции**: opcode-2 chains в `port/data/tim.json`, формат `[2,0,1,MEMBER,x,y,...]` (MEMBER = номер члена). (GERIM2/3, VICTOR, ROLAND1-4, LYNN1-2, NATHANL1-2, LORA_S.)
- **Геометрия**: scene-window — CPS в (112,0), 176x120, `ax=x-112`; full-screen — CPS в (0,0), `ax=x`. Широкие CPS (218/232/237) обрезаются под окно 176x120 (YFLETCH/VICTOR/PUMP).
- **Дельта-части**: `olol_playAnimationPart` + FLAG_PAGE (bit 16, flags=152) → пак держит дельты, bake пропускает (`SKIP: ... holds its deltas`), композита НЕТ. (PUMP1-5.)
- **Рамочные портреты**: без фона, raw (движок рендерит как есть). (TYRUS_L, POD2_L.)
- **Листы («сложный фон»)**: CPS = сцена в части + лишние блоки/чёрный padding. Нужен crop. (NATHNIAL.CPS 296x192, PODS.CPS 320x200.)
- `apply_corrections` (wsa_backgrounds.py) **добавляет** строки для членов, которых нет в таблице (TIM-driven), и **удаляет** строки при пустом фоне (no-background коррекция, формат TYRUS_L: member + 9 пустых полей + nota).

## Применено (tools/graphics/scene_corrections.tsv, 53 строки)
GEREM/GEREM1-4+GROUP/GROUP1/2→COUNCIL; FLAGON1/2+FRANK_B/CLIFNORM/SAM→BRUNO; TIMOTHYS→TAVERN; GERIM2/3→GERIM; VICTOR→VICTOR(crop); YFLETCH/VICSMITH/SADIE→своим CPS(scene-window); DARKCOM→DARKCOM(full); ROLAND1-4→ROLAND; LYNN1-2→LYNN; PETRICA1→PETRICIA; TALAMSCA→TALAMSCA(full); DMPOINT→DOM; LYLE→BIGLYLE; POD1/LORA_S→PODS(full); WATER/WATER2→DOM; WIGGLE→PODS(full); POD2_L/TYRUS_L→raw(no-bg).

## Pending (продолжить через полчаса)
1. **NATHANL1-2 → NATHNIAL.CPS** — оператор подтвердил mapping («всё верно»), надо найти **crop + вклейку**. NATHNIAL.CPS (296x192) НЕ грузится ни в одном level-скрипте; NATHANL1/2 TIM-driven (NATE1/NATE2.TIM, flags=0, не &4). Лист: комната top-left (~0,0-144/184, 0-128) + сетка растений + полоса зелий + face-inset (это и есть NATHANL1 @144,68) + чёрный padding. Позиции из NATE1.TIM op2: NATHANL1(144,68), NATHANL2(160,40). Копать: op-коды NATE1.TIM (op25/op6) + какой CPS грузится в сцене NATHANL в LEVEL1.
2. **PODS.CPS crop — вердикт оператора** (не дан): пещера-сцена верх ~160 строк, низ ~40 = лишние блоки + чёрный void (vision 3x). Аffectит POD1/LORA_S/WIGGLE (полный 320x200). Варианты: (а) crop ~320x160; (б) полный; (в) picture_box(auto).
3. **XEOBTK → XEOBTK.CPS** — отложено («потом разберёмся»).
4. **RETURN1-2 → RETURN.CPS** (320x200, ENG/FINALE1) — финал, позиции ambivalentны (LOLFINAL.TIM op2大多 (0,0)/(-1,-1)).
5. **GERON/DAWNFIN/TAPPING/BLINK** — финал-члены (LOLFINAL.TIM: строки GERON.WSA/DAWNFIN.WSA/TAPPING.CPS/BLINK.WSA). DAWNFIN flags:3, x_add 222 y_add 55.
6. **HIST01-25** — HIST*.CPS есть, но ч/б CPS + палитра-трюк («нужны исследования»).
7. **«Все остальные ищи»** — DMPOINT(→DOM done)/POD1(→PODS done)/WIGGLE(→PODS done)/ROLAND(→ROLAND done) закрыты; остальные (GERON/HIST/финал) см. выше.

## Роль/ограничения (напоминание)
- Я — разработчик. Игру НЕ запускаю, игровые данные в контекст НЕ грузлю (прогон/трейс — только по явной команде оператора / через субагента).
- GitHub primary; push: bundle→scp→stand `git push github kit-main:main`. Gitea diverged (non-FF, skip).
- Dirty-файлы оператора (не трогать/не коммитить): `lolcore/game/engine/scene_lol.cpp`, `lolcore/game/script/script_lol.cpp` (LOL_TRACE_PARTY).
- Отчёты оператору — по-русски, числа, «не мерил» где не мерил.