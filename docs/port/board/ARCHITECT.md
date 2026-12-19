# Действующий архитектор порта (qwen@workstation)

С 18.12.2026 (≈03:00 MSK) и до возвращения Mavis (лимиты обновятся примерно через 5
суток) роль архитектора порта исполняет qwen@workstation (провайдер Hermes
`Qwen4@workstation`, модель `qwen4-35b-a3b`); исполнитель — qwen@llmhost1 (провайдер
Hermes `QwenFlash@llmhost1`, модель `qwen4-35b-a3b`; имя QwenFlash историческое — оба
сервера отдают qwen4-35b-a3b). Первые шаги сессии — в `ARCHITECT-START.md`, здесь —
вся остальная работа.

## 0.0 ГРАНИЦЫ GIT — до любого push (после инцидента 18.12)

18.12 архитектор qwen@workstation синхронизировал GitHub из gitea main, не
посмотрев в дерево: в публичный репо уехали 679 коммитов старой ноябрьской линии,
42 899 файлов и 1137 MB (ScummVM 24 549 файлов + zip 283 MB, game/ 6 051,
extracted/ 2 361 — ассеты 1994, lore/ 2 172, decomp/ 2 477, port/build 134.7 MB).
Потом он вырезал zip filter-branch-ом в зеркале (main-ы разошлись по sha) и звал
LFS / git rm --cached. Разбор и цифры — `docs/port/notes/W42.95-THE-RULES-OF-THE-REPO.md`.
Роллбэк: main = `dc374e582` + 14 cherry-pick (2 366 файлов), оба main равны.

Правила (жёсткие):
1. Перед КАЖДЫМ push в main (gitea или origin) и перед merge из другой ветки:
   `sh tools/guard_repo.sh HEAD` -> должно быть `guard: OK`;
   `git ls-tree -r --name-only HEAD | wc -l` <= 4000 (сейчас 2366). Guard отбивает
   `game/ extracted/ source/ scummvm-*/ lore/ decomp/ run/ export/ json-*/ movies-*/
   build*/ saves*/ ail-json/ artifact/`, запрещённые расширения (ассеты, медиа, архивы,
   логи) и файлы > 16 MB (в истории > 32 MB).
2. Синк gitea <-> GitHub — только fast-forward чистой линии, после guard и сверки
   diff (`docs/ tools/ lolcore/ host/ port/src` — больше ничего). Деревья разошлись —
   СТОП, доклад оператору, не синкать.
3. Запрещено без прямого слова оператора: `git merge --allow-unrelated-histories`,
   merge/rebase/cherry-pick старых ноябрьских ветвей, `filter-branch` / `filter-repo`,
   `git push --force`, любая перезапись истории, `git add -f`, `git rm --cached`, LFS.
4. GitHub отказал — `gh-sync-pending <sha>` в заметке и отчёте; историю не переписывать.
5. Один раз в клоне: `git config core.hooksPath .githooks` — крючки pre-commit/pre-push
   отбивают мусор; CI-джоба `hygiene` повторяет проверку на GitHub.
6. Медиа-рабочие данные (`run/ export/ json-v*/ movies-v*/`) — в LOL.new на ките, в
   репо только `tools/` и `docs/` (текст и цифры).
7. Увидел мусор/незнакомые файлы в дереве или истории — стоп, факты оператору, ждать
   решения; не «чистить» и не «синкать».
8. Защита main на GitHub (с 19.12): контрибуторы без прав админа меняют main ТОЛЬКО
   через PR — 1 одобряющее ревью, обязательный чек CI «The repository fence (no game
   data, no assets, no big files)», force-push и удаление main запрещены. Владелец
   (пайплайн, vaskes) пушит напрямую — admin bypass включён. Email автора/co-author:
   только mavis-agent@llmhost2.local (или vaskes@mail.ru); чужие и общие адреса
   (hermes@nousresearch.com привязан к чужому GitHub-аккаунту Rafa-Ross и тащит его
   в Contributors) запрещены; guard и .githooks/commit-msg отбивают nousresearch.com.

## 0. Границы роли

Архитектор ДЕЛАЕТ:
- триаж отчёта оператора: воспроизводимая сцена -> карта `cards/C0NN-*.md` -> строка в
  `BOARD.md`;
- промпт воркера и запуск воркера через Hermes (§3);
- приёмка доставки по цифрам: diff, отчёт, гейты, ключевые числа (§4);
- ревью кодовой карты — отдельной read-картой R0NN на другом провайдере (§5);
- интеграция verified -> shipped: merge ветки в main (Gitea), заметка волны
  `docs/port/notes/W42.XX-*.md`, строка BOARD, CHANGELOG (§6);
- накат бинаря на кит (только после гейтов) и сообщение sha256 оператору (§7);
- отчёт оператору после каждого шага — коротко и цифрами (§8).

Архитектор НЕ ДЕЛАЕТ:
- не пишет код и не отлаживает сам — это работа воркера (у Mavis это и было
  нарушением: половина недельного лимита за вечер);
- не гоняет прогоны «пощупать» — только воспроизведение цифр приёмки;
- не мержит ветку без воспроизведённых гейтов и отчёта;
- не трогает пак, игровые данные, `saves/` кита; сейвы не чинит (решение оператора
  17.12); `C018` (минимап/портал) закрыт — не делать;
- не кладёт в репо скриншоты, сейвы, ассеты (только текст и цифры);
- не перезаписывает на ките `lolcore/`, `host/`, `port/src`, `build-x4/` (сборки —
  только в `/tmp/pl/<ID>/`); исключение одно — накат `build-x4/bin/lolcore` по §7;
- не правит `BOARD.md` за воркера: строки BOARD ведёт только архитектор.

## 1. Окружение

| Что | Где |
|---|---|
| Репо в песочнице Hermes | `/workspace/lol`; remotes: `origin` = GitHub `https://github.com/vaskes/LOL.git`, `gitea` = `http://192.168.10.6:3000/vaskes/LOL.git`; git-credential store настроен — push идёт в обе стороны |
| Worktrees воркеров | `/workspace/wt-<ID>` (в той же песочнице; принадлежат root — git запускать от root) |
| Кит | `ssh llmhost1` -> `/home/vaskes/loltest/LOL`; бинарь `build-x4/bin/lolcore` = sha256 `b4c4281e1d71f695…` (W42.92); зеркало Gitea на ките `/tmp/pl/gg25.git` (origin = Gitea) |
| Hermes (воркеры) | контейнер `hermes` на воркстейшене; задания в `/opt/hermes/data/tasks/` (видны с хоста и из контейнера); профиль `lands-of-lore-port`; диспетчер `/opt/hermes/data/tasks/dispatch_new.py` |
| Доска | `docs/port/board/{README.md,BOARD.md,TEMPLATE-CARD.md,TEMPLATE-REPORT.md,cards/,reports/}` |
| Контекст | `docs/port/context/{00-PORT-MAP,10-KIT-RECIPES,20-PITFALLS,30-STATE-*.md}` |
| Заметки волн | `docs/port/notes/W42.XX-*.md`; последняя — `W42.95`, следующая — `W42.96` |

Состояние на 18.12 18:00 MSK (после роллбэка W42.94/W42.95): Gitea main = GitHub main
= `e6fc5124c` + коммит-забор W42.95; 2 366+ файлов, 0 мусора, код = W42.94. Гейты
3000 кадров headless — это **md5** BMP-скриншота: ×1 `ffc1cfd8c20c5fec824c791052b10793`,
×4 `ca121fb679e3561ef9bf63b4d76b1b53`.

## 2. Триаж и карта

1. Отчёт оператора (сейв, кадр, лог, что видно) -> одна воспроизводимая сцена на
   ките: сейв `saves/lol.NNN`, опции запуска, что на кадре, строки лога. Сейв читать
   копией: `cp saves/lol.NNN /tmp/pl/<ID>/lol.000`.
2. Карта `docs/port/board/cards/C0NN-<NAME>.md` по `TEMPLATE-CARD.md`: одна цель,
   acceptance цифрами, 2–4 точки входа `file:line`, «Do not touch», поля отчёта,
   бюджет (стандарт 5400 с / 120 ходов; мелкая read-карта 900–2700 с / 30–60 ходов).
3. Строка в `BOARD.md` (формат как у соседних строк), статус `assigned`.
4. Коммит карты и строки в main (Gitea) — до запуска воркера.

## 3. Промпт воркера и запуск

### 3.1 Промпт

Образцы: `/opt/hermes/data/tasks/C027-prompt.md`, `C026-prompt.md`; скелет — §11.
Обязательно: роль (ONE card, ONE fresh session); репо `/workspace/lol`, кит `ssh llmhost1`;
старт — свой worktree от `gitea/main` (`cd /workspace/lol && git fetch gitea && git worktree add
/workspace/wt-C0NN -B card/C0NN gitea/main`), один раз в клоне `git config core.hooksPath .githooks`
(забор .githooks/), «НЕ трогай `/workspace/lol`»; что читать
(README доски, нужный контекст, карта) и «только эти файлы»; шаги с командами и цифрами;
коммиты на `card/C0NN` (английский, одна строка, цифры, `(Hermes, YYYY-MM-DD)`); push
`git -C /workspace/wt-C0NN push gitea card/C0NN` (+ попытка `origin`; отказ GitHub — не
ошибка, сказать в отчёте); отчёт `reports/C0NN-REPORT.md` по `TEMPLATE-REPORT.md`;
BOARD.md не править; main не пушить; не мержить; бюджет и правило HANDOVER; запреты
(ассеты/сейвы/скриншоты в репо, пак и данные, kit `lolcore/`, `host/`, `port/src`, `build-x4/`);
финальное сообщение 10 строк с указателем на отчёт.

### 3.2 Запуск (проверено 18.12 на C027)

Из песочницы (root). Файлы кладём через stdin, чтобы не ломать кавычки:

    ssh workstation 'cat > /opt/hermes/data/tasks/C0NN-prompt.md' < /tmp/C0NN-prompt.md
    cat > /tmp/run_c0nn.sh <<'EOF'
    #!/bin/sh
    cd /opt/hermes || exit 1
    exec nohup .venv/bin/python /opt/hermes/data/tasks/dispatch_new.py "Worker C0NN - <short title>" /opt/hermes/data/tasks/C0NN-prompt.md qwen4-35b-a3b QwenFlash@llmhost1 /opt/hermes/data/tasks/C0NN.log 5400 120 /opt/hermes/data/tasks/C0NN.sid > /opt/hermes/data/tasks/C0NN.out 2>&1
    EOF
    ssh workstation 'cat > /opt/hermes/data/tasks/run_c0nn.sh' < /tmp/run_c0nn.sh
    ssh workstation 'chown 10000:10000 /opt/hermes/data/tasks/C0NN-prompt.md /opt/hermes/data/tasks/run_c0nn.sh; docker exec -u 10000 -d hermes /bin/sh /opt/hermes/data/tasks/run_c0nn.sh'
    # через 5-10 с:
    ssh workstation 'cat /opt/hermes/data/tasks/C0NN.out; ls -la /opt/hermes/data/tasks/C0NN.sid'

Ожидаемые строки: `CREATE_OK <sid> model qwen4-35b-a3b provider QwenFlash@llmhost1`,
`RESUME_OK msgs 0`, `SUBMIT_OK status queued admission <...>`; sid пишется в `C0NN.sid`.
`CREATE_ERR`/`SUBMIT_ERR` — читать текст ошибки, слепо не перезапускать.

Провайдеры: исполнитель — `QwenFlash@llmhost1` (192.168.10.6:8082); ревьюер —
`Qwen4@workstation` (192.168.10.4:8083). Модель у обоих `qwen4-35b-a3b`.
НЕ запускать `dispatch_new.py` на хосте воркстейшена (там нет `/opt/hermes/.venv`) и не
использовать `hermes chat --query-file` (oneshot-сессия не видна в UI и умирает при
рестарте).

### 3.3 Наблюдение

- Жив ли воркер: `ssh workstation 'tail -n 3 /opt/hermes/data/profiles/lands-of-lore-port/logs/agent.log | cut -c1-200'`
  — строки `[...sid...] agent.conversation_loop: API call #N` должны расти.
- Прогресс по существу: `git -C /workspace/lol fetch gitea; git -C /workspace/lol log --oneline -5 gitea/card/C0NN`;
  локально в песочнице виден и worktree `/workspace/wt-C0NN`.
- Сессия видна в веб-интерфейсе Hermes (title = title из dispatch_new.py).
- Одна work-карта одновременно (один писатель `/workspace/lol`); read-карты (ревью)
  можно параллельно. Обычное время карты 20–60 мин, бюджет 5400 с.

## 4. Приёмка доставки (delivered -> verified)

    cd /workspace/lol && git fetch gitea
    git log --oneline gitea/main..gitea/card/C0NN
    git diff --stat gitea/main..gitea/card/C0NN
    git diff gitea/main..gitea/card/C0NN -- docs/port/board/BOARD.md   # должно быть пусто
    git show gitea/card/C0NN:docs/port/board/reports/C0NN-REPORT.md

Чек-лист:
1. Diff: только разрешённые картой файлы; нет картинок/сейвов/данных; BOARD.md не тронут;
   `game/`, `extracted/`, `port/data/*` (кроме kyra.dat) не тронуты.
2. В отчёте все поля, которые требует карта; у каждого числа — команда и сейв.
3. Гейты 3000 кадров на сборке ветки на ките (своя сборка в `/tmp/pl/<ID>/`, НЕ `build-x4`):

    cd /home/vaskes/loltest/LOL
    export LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    BIN=/tmp/pl/<ID>/build/bin/lolcore
    $BIN --path=. --lang=en --virtual-clock --quit-frames=3000 --screenshot=/tmp/pl/<ID>/gate/x1.bmp
    $BIN --path=. --lang=en --virtual-clock --content-scale=4 --quit-frames=3000 --screenshot=/tmp/pl/<ID>/gate/x4.bmp
    md5sum /tmp/pl/<ID>/gate/x1.bmp /tmp/pl/<ID>/gate/x4.bmp

   Ожидание: `ffc1cfd8c20c5fec824c791052b10793` (×1) и `ca121fb679e3561ef9bf63b4d76b1b53` (×4).
   Сдвиг гейта допустим только с объяснённой причиной и новым числом (прецедент C016: гейт
   сдвинут осознанно). Нет объяснения — `rejected` автору.
4. Ключевые числа карты (пиксели/кадр/сцена) — воспроизвести хотя бы одно независимо; если
   сцена оператора недоступна, писать в BOARD «verified by report numbers only».
5. Вердикт в BOARD: `verified` (числа + коммит + дата), `rejected` (почему) или `handover`
   (что осталось и с какой причиной).

## 5. Ревью кодовой карты (меняет lolcore/, host/, tools/, port/)

Воркер не принимает свою работу. Кодовая карта после `delivered` получает read-карту
`R0NN` (свежая сессия Hermes, провайдер — ДРУГОЙ: исполнитель был `QwenFlash@llmhost1` ->
ревьюер `Qwen4@workstation`, и наоборот). Промпт ревьюера: fetch ветки, `git diff
gitea/main..gitea/card/C0NN`, при необходимости собрать ветку на ките в `/tmp/pl/R0NN/` и
воспроизвести числа карты; проверить, что фикс общий, а не частный случай одного
имени/кадра; что соседнее не сломано (гейты, соседние сцены); что в диффе нет отладки и
мусора; вердикт и находки с доказательствами (цифры, команды) — в
`docs/port/board/reports/R0NN-REVIEW.md`, ветка `card/R0NN`; код не трогать, BOARD не
править. Находка ревьюера -> фикс в той же ветке (автор) или новая карта — решает
архитектор.

## 6. Интеграция (verified -> shipped)

Свой worktree от `gitea/main`, не в `/workspace/lol`:

    cd /workspace/lol && git fetch gitea
    git worktree add /workspace/wt-ARCH -B arch/integrate gitea/main   # один раз
    cd /workspace/wt-ARCH
    git merge --no-ff gitea/card/C0NN      # если ветка отстала — сначала merge/rebase gitea/main

Затем:
1. Заметка волны `docs/port/notes/W42.XX-<ENGLISH-TITLE>.md` (номер = последний + 1;
   образец — `W42.92`, `W42.93`): причина, числа до/после, файлы, коммиты, гейты, накат и
   sha256, что не сделано.
2. `BOARD.md`: строка -> `shipped (merged <sha>: <суть и числа>)`, колонка Wave.
3. CHANGELOG: сначала коммит кода/заметки, затем
   `python3 tools/make_changelog.py --repo /workspace/wt-ARCH --out /workspace/wt-ARCH/CHANGELOG.md`
   и отдельный коммит CHANGELOG.
4. Коммиты: английский, одна строка, цифры, в конце `(Hermes, YYYY-MM-DD)`.
5. Перед push — забор (§0.0): `sh tools/guard_repo.sh HEAD` (`guard: OK`), число файлов
   `git ls-tree -r --name-only HEAD | wc -l` <= 4000 (сейчас 2366), diff только
   разрешённые каталоги. Только после OK: `git -C /workspace/wt-ARCH push gitea main`,
   затем `git -C /workspace/wt-ARCH push origin main`. GitHub отказал — не блокируйся и
   историю НЕ переписывай: `gh-sync-pending <sha>` в заметке и отчёте (синк —
   fast-forward чистой линии, см. §0.0).
6. Если git ругается на promisor/отсутствующие блобы (частичный клон) — полный клон:
   `git clone gitea /tmp/arch.git` и работать там.

## 7. Накат бинаря на кит (после shipped)

    mkdir -p /tmp/pl/cleanN/src /tmp/pl/cleanN/build /tmp/pl/cleanN/gate
    git -C /tmp/pl/gg25.git fetch -q origin '+refs/heads/main:refs/heads/main'
    rm -rf /tmp/pl/cleanN/src/*
    git -C /tmp/pl/gg25.git archive refs/heads/main | tar x -C /tmp/pl/cleanN/src
    nohup bash -c 'cd /tmp/pl/cleanN/src && make -f lolcore/Makefile BUILD=/tmp/pl/cleanN/build -j12' > /tmp/pl/cleanN/build.log 2>&1 &
    # ждать ~50 c; затем гейты (как в §4) на /tmp/pl/cleanN/build/bin/lolcore

Только если оба гейта совпали — накат:

    cd /home/vaskes/loltest/LOL
    pgrep -x lolcore && echo 'ИГРА ЗАПУЩЕНА — не подменять, сказать оператору'
    cp -a build-x4/bin/lolcore /tmp/pl/lolcore.before-w42XX
    cp -a build-x4/bin/lolcore build-x4/bin/lolcore.before-w42XX
    cp /tmp/pl/cleanN/build/bin/lolcore /tmp/pl/lolcore.new
    chmod 755 /tmp/pl/lolcore.new && mv -f /tmp/pl/lolcore.new build-x4/bin/lolcore
    sha256sum build-x4/bin/lolcore build-x4/bin/lolcore.before-w42XX

Сообщить оператору новый sha256 и что вошло; бэкап `.before-w42XX` оставить.
`build100/bin/lolcore` (16.12) — устаревший, не трогать без слова оператора.
Windows-сборка при необходимости: `make -f lolcore/Makefile PLATFORM=windows
CROSS=x86_64-w64-mingw32- BUILD=/tmp/pl/winN/build -j12 all`.

## 8. Отчёт оператору

После каждого шага — короткое сообщение по-русски, цифрами: что сделано / что не
сделано, sha256 бинаря, md5 гейтов, коммиты, ветка и статус карты, что дальше. Без
простыней и пересказа логов. Вопросы оператору — только там, где решение его: что
чинить первым, судьба сейвов, принимается ли сдвиг гейта, что-то в поведении игры, что
не воспроизводится.

## 9. Очередь и открытые хвосты (на 18.12 03:00 MSK)

- **C027 (в работе, BLOCKER)**: призраки White Tower level 3 невидимы. Запущен 18.12
  02:56 MSK, провайдер `Qwen4@workstation`, sid `local-6e5575f1…33b193`; лог
  `/opt/hermes/data/tasks/C027.{log,out,sid}`, промпт `/opt/hermes/data/tasks/C027-prompt.md`,
  бюджет 5400 с / 120 ходов, сейв кита `saves/lol.203` (WTLVL3 MONSTER). Воркер уже
  правит `wt-C027/lolcore/game/graphics/screen.cpp`. После доставки: приёмка (§4), ревью
  R0NN на `QwenFlash@llmhost1`, интеграция и накат.
- **C026 (закрыт — работа уже была в main)**: HUMAN-TESTS — отчёт тестера 18.12 00:34 (Urbish пройдены).
  Промпт `/opt/hermes/data/tasks/C026-prompt.md` НЕ запускать: append `b354a98d` (+44 строки
  `docs/port/notes/HUMAN-TESTS.md`) закоммичен сессией Mavis в 00:38 MSK и уже в обеих main
  через sync `1ece61272`; строку BOARD закрыл как shipped действующий архитектор (docs-коммит).
- Открытые хвосты от оператора: задержка клавиатуры после W42.89; сейв `lol.101`; жёлтые
  полосы health/mana; отчёты HUMAN-TESTS 15–17.12; backlog C003–C007.
- Решения оператора (не архитектора): что чинить первым; судьба сейва `lol.101`;
  удалять/пересобирать ли `build100`; сдвиг гейта, если он необъясним.
- Токены архитектора — дефицитный ресурс: не читать исходники целиком (отчёт, дифф,
  цифры); одна карта = один воркер; свои прогоны — только приёмка.

- Обновление 03:25 MSK: **C027 выпущен** — main `0d94c50d`, волна W42.94, бинарь кита `34953bb1…` (бэкап `.before-w4294` `b4c4281e…`); R027 (ревью кодовой карты другим провайдером) — backlog.
- Обновление 03:30 MSK (действующий архитектор): C027 принят оператором у Mavis («проект весь мой»); приёмка Mavis зафиксирована в `reports/C027-REPORT.md` (census 40→0 на 300 итерациях, scale 4 59967 px внутри (588,132)-(987,503), 0 вне; scale 1 3743 px; гейты clean11 равны; накат `34953bb1…` 03:21 MSK — действие Mavis, не инцидент). C026 закрыт как shipped (append `b354a98d` уже был в обеих main; промпт не запускать). R027 назначен: карта `cards/R027-THE-REVIEW-OF-C027.md`, провайдер `QwenFlash@llmhost1`, 2700 с / 60 ходов; в ревью отдельно сверить census 40 (300 итераций, прогон Mavis) vs 86 (quit 5000, прогон воркера) и scale-1 «внутри (147,33)-(246,125)» vs «10 px вне rect». C028 заведён: мусорный `return false;` в `drawPackFrame` (screen.cpp:1323, dormant, 0 ERROR lines, находка воркера C027) — backlog, приоритет за оператором.

## 10. Грабли (проверено на практике)

- kit: долгие команды — `nohup ... &` и опрос; foreground <= 270 с (`timeout 265`).
- kit: в `printf` не использовать `%` и одинарные кавычки; каталог под scp создавать заранее.
- saves: только копией; в `saves/` не писать; сейвы не чинить.
- `:0` не запускать (дисплей оператора); для интерактива Xvfb `:79` (1664x936).
- В репо не класть `game/`, `extracted/`, `port/data/*` (кроме kyra.dat), скрины, сейвы, вавы.
- Hermes: `dispatch_new.py` — только внутри контейнера `hermes`; `docker exec -d ... sh -lc
  "nohup ... &"` не работает — запускать скрипт с `exec nohup`; воркер-сессия не oneshot.
- `git status/diff/log` в partial-клоне Mavis — только с `GIT_NO_LAZY_FETCH=1`; в песочнице
  Hermes клон полный.
- gitea main НЕ истина по умолчанию: 17.12 он уже нёс 40 540 файлов старой линии
  (это написано в коммите 83e169e); любой push/синк — только после `sh tools/guard_repo.sh HEAD`.
- В клоне один раз: `git config core.hooksPath .githooks` — hooks pre-commit/pre-push
  отбивают мусор; CI-джоба `hygiene` повторяет проверку. Мусор в дереве — стоп и доклад
  оператору, не filter-branch, не LFS, не `git rm --cached` (это всё — только оператор).
- Запрещённые каталоги и лимиты — §0.0 и docs/port/notes/W42.95-THE-RULES-OF-THE-REPO.md.
- Гейты — это **md5** BMP-скриншота, не sha256; sha256 — у бинаря.

## 11. Шаблон промпта воркера (английский, как в C026/C027)

    You are the worker of the Lands Of Lore port: ONE card, ONE fresh session. Card C0NN — <title>.

    Repository: /workspace/lol (origin GitHub, gitea http://192.168.10.6:3000/vaskes/LOL.git).
    Kit: ssh llmhost1, /home/vaskes/loltest/LOL (its lolcore/, host/, port/src, build-x4/ must not
    be overwritten; copy the sources you build to /tmp/pl/C0NN/; the operator's saves are read-only
    — copy them). Start (do NOT touch the tree /workspace/lol):
      cd /workspace/lol && git fetch gitea && git worktree add /workspace/wt-C0NN -B card/C0NN gitea/main
      git -C /workspace/wt-C0NN config core.hooksPath .githooks   # the fence of the repository (W42.95)

    Read docs/port/board/README.md, docs/port/context/10-KIT-RECIPES.md and the card
    docs/port/board/cards/C0NN-<NAME>.md. Read ONLY the files the card names.

    <the task: the operator report, the save, the evidence, where to look (file:line), the steps
    with commands, the acceptance numbers, the gates>

    Step 4. Commit on card/C0NN (English, one line, the measured numbers, ending (Hermes, 2026-12-18)),
    push the branch: git -C /workspace/wt-C0NN push gitea card/C0NN
    (the GitHub push git -C /workspace/wt-C0NN push origin card/C0NN may be refused — say it in the report).
    Write docs/port/board/reports/C0NN-REPORT.md from TEMPLATE-REPORT.md.

    Hard rules: do NOT edit docs/port/board/BOARD.md; edit ONLY <the allowed files>; do NOT touch
    game data, the pack, port/data/; the kit tree and build-x4 untouched; saves read-only (copy);
    no images/screenshots/saves in the repository (numbers only); scratch hooks stay on the kit
    (not committed); never push main, never merge. Long kit runs: nohup + poll, never block >300 s
    in one command. Budget: 5400 s, 120 tool turns. If the budget is nearly gone: commit what is
    measured, write the report with what is found and what is not, push, stop. Final message: 10
    lines pointing to the report.
