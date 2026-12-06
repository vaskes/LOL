# W9-MUSIC — главное меню: моя диагностика B1 от 21.11 неверна

**Mavis, 01.12.2026.** Числа — мои, снятые на стенде 01.12.2026.

## Что говорила моя запись от 21.11

> B1 | no music in the main menu | the file of the title theme is empty:
> `game/audio/wav/music/LOLTITLE/LOLTITLE-0.wav` is 44 bytes, the chunk of the
> data is 0 bytes. The other 286 files of the music are good.

**Эта причинность не подтверждается.** Файл действительно пуст, но порт его
никогда не спрашивает.

## Измерения

**1. Порт не запрашивает тему титра.** Музыка в порту идёт по пути
`lolcore/game/sound/sound_lol.cpp:262-292` (`snd_loadSoundFile` → `loadSoundFile`)
и `lolcore/game/sound/sound_driver.cpp:114-176` (`SoundDriver::loadSoundFile` /
`playTrack`): имя файла берётся из набора ресурсов игры
(`set.files[file]`), а WAV ищется по пути
`<root>/game/audio/wav/music/<STEM>/<STEM>-<track>.wav`.

Прогон главного меню (`docs/port/playthrough/title-screen.txt`, 450 кадров
меню):

```
MUSIC: ...            ← 0 строк
the file could not be read   ← 0
```

Дамп миксера (`--dump-audio`) **не создан вовсе**: миксер стартует только с
первым звуком, значит в этом прогоне не прозвучало ни одного звука — ни музыки,
ни эффекта.

Строка `LOLTITLE` отсутствует и в статических данных
(`port/data/static-data-v2.json`), а DOS-путь строит имя как `LORE%02d%c`
(`sound_lol.cpp:269`) — «LOLTITLE» так не построить.

**2. В игре музыка работает.** Прогон уровня (`playthrough/level1.txt`):

```
MUSIC: the file that is loaded is LORE01a
MUSIC: the resource LORE01a -> /opt/lol/game/audio/wav/music/LORE01A/LORE01A-2.wav
MUSIC: the track 2 is played
MUSIC: the file that is loaded is LOREINTR
MUSIC: the resource LOREINTR -> .../LOREINTR/LOREINTR-1.wav
MUSIC: the track 1 is played
MUSIC: the resource LOREINTR -> .../LOREINTR/LOREINTR-6.wav
MUSIC: the track 6 is played
the file could not be read   ← 0
```

Все три файла найдены и сыграны.

**3. Пустой WAV темы титра — единственный пустой рендер во всём паке, и он
бесполезен.** В `tools/audio/manifest.tsv` ровно одна строка с `samples=0`:

```
common/startup.pak/LOLTITLE.XMI  music/LOLTITLE/LOLTITLE-0.wav  RENDERED_MIDI_EMPTY
```

Остальные 132 строки `RENDERED_MIDI_EMPTY` — это банки C55 (инструменты без
нот, так и должно быть), а музыку этих тем несут 320 строк `SIBLING_SUBSONG`.

**4. Почему XMI титра пуст.** Разбор по правилам upstream
(`audio/midiparser_xmidi.cpp`: дельта — сумма байт без старшего бита, конец
дельты — байт события; длительность ноты — обычный MIDI-VLQ; ноты-выключения
нет, длительность ноты задаётся явно):

```
LOLTITLE.XMI: 1 подпесня, 3040 байт событий, 0 нот
LORE01A.XMI : 11 подпесен, 2133 ноты
```

Первые события подпесни титра — META (0x54, 0x1D, 0x0D), и тело 0x1D похоже на
данные тембров ADL. То есть файл титра несёт **банк инструментов, а не музыку**.

## Что осталось открытым

Причина тишины в главном меню — **не** пустой WAV темы титра. Открытый вопрос:
**почему на экране меню не запрашивается ни одна тема вообще** (0 запросов, при
том что в уровне темы запрашиваются и играют). Тема в оригинале играется по
команде SEQ (`snd_playWanderScoreViaMap` → `snd_playTheme`, в порте и в upstream
код совпадает), то есть вопрос в том, какая команда и с каким индексом должна
прийти на этом экране — и приходит ли она.

Слой: и данные, и код игры (`lolcore/game/**`) — слой исполнителя. Мой слой
(`lolcore/data/**`, `host/linux/**`) в этом месте ничего не решает.

## Чего делать не надо

* Не «чинить» `LOLTITLE-0.wav`: ресурс недостижим, пустой файл не слышен и не
  виден; «починка» в манифесте не даст музыки в меню.
* Не объявлять B1 закрытым по пустому WAV: симптом (тишина в меню) и этот файл
  не связаны.

## Инструменты

* Прогон меню: `lolcore --virtual-clock --input=docs/port/playthrough/title-screen.txt
  --dump-audio=…` и разбор строк `MUSIC:` в логе.
* Проверка «есть ли хоть один звук в прогоне»: дамп миксера создаётся только с
  первым звуком — его отсутствие означает тишину.

## Оракул upstream: по правилам DOS меню немое (дополнение Mavis, 01.12.2026)

Я нашёл в upstream ScummVM 2026.4.0 точные правила, по которым игра
запрашивает музыку. Они снимают вопрос «должна ли в меню играть музыка».

**1. Как строится имя музыкального файла.**
`engines/kyra/sound/sound_lol.cpp:243-256`:

```c
void LoLEngine::snd_loadSoundFile(int track) {
    int t = (track - 250) * 3;
    if (t < 0 || (_curMusicFileIndex == _musicTrackMap[t] && _curMusicFileExt == (char)_musicTrackMap[t + 1]))
        return;
    _sound->loadSoundFile(Common::Path(Common::String::format("LORE%02d%c", _musicTrackMap[t], (char)_musicTrackMap[t + 1])));
}
```

Трек ≥ 250 → `t = (track-250)*3`; в таблице `_musicTrackMap` лежат три числа:
номер файла, буква набора и номер трека в наборе. Имя — `LORE%02d%c`
(`LORE01A`). Таблица лежит в статике игры:
`engines/kyra/resource/staticres_lol.cpp:258` (`kLoLMusicTrackMap`).
`snd_playTrack` (`sound_lol.cpp:261-274`) играет трек `_musicTrackMap[t+2]`.

**2. Откуда берётся трек.** `engines/kyra/sound/sound.cpp:277-310`
(`snd_playWanderScoreViaMap(command, restart)`), путь DOS:

```c
if (_curMusicTheme != _trackMap[command * 2]) {
    if (_trackMap[command * 2] != -1 && _trackMap[command * 2] != -2)
        snd_playTheme(_trackMap[command * 2], -1);
}
...
_sound->playTrack(_trackMap[command * 2 + 1]);
```

То есть: команда SEQ `playWanderScoreViaMap` → `_trackMap` (темы сцен) →
`snd_playTheme` → `snd_playTrack` → `LORE%02d%c`. На экране играются **два**
трека: тема (`_trackMap[command*2]`) и её петля (`_trackMap[command*2+1]`).

**3. Стартовый экран и меню в upstream музыку не просят.**
`LoLEngine::mainMenu()` (`engines/kyra/engine/lol.cpp:707-780`) и
`LoLEngine::startup()` (там же) не содержат ни одного вызова музыки. Единственный
вызов `snd_playTrack` в `lol.cpp` — меню смерти, строка 3694 (трек 325).

**4. Набор `LOREINTR` — это интро-набор игры, а `LOREINTR.XMI` ещё и файл
инициализации MT-32.** `engines/kyra/sound/sound_pc_midi.cpp:130-190`
(`SoundMidiPC::init()`): в режиме MT-32 для LoL грузится `LOREINTR`
(играется его трек 0), голос — `INTROVOC.PAK`; в режиме GM — `LOLSYSEX` +
`GENERAL.PAK`. Наборы игры названы в `staticres_lol.cpp:219-224`:
`LOREDEMO` (демо), `LOREINTR` (интро), `LOREFINL` (финал).

**5. Код порта совпадает с upstream** в этих местах:

| | порт | upstream |
|---|---|---|
| имя файла музыки | `lolcore/game/sound/sound_lol.cpp:262-292` | `sound_lol.cpp:243-290` |
| команда SEQ → тема | `lolcore/game/sound/sound.cpp:525-566` | `sound.cpp:277-310` |
| трек 325 (меню смерти) | `lolcore/game/engine/lol.cpp:3786` | `lol.cpp:3694` |

Наборы в поставке: `LORE01A`…`LORE08B`, `LOREFINL`, `LOREINTR`, `LORESFX`,
`LOLSYSEX`, `LOLTITLE`.

### Вывод

По оракулу (upstream — это DOS-путь, те же правила) **стартовый экран и меню
оригинала немые**: музыка начинается со сцены, по команде SEQ. Порт этому
соответствует: его запросы `LORE01A-2`, `LOREINTR-1`, `LOREINTR-6` — это
ровно механизм upstream (тема экрана и её петля), и отказов 0.

Значит **B1 в формулировке «в главном меню нет музыки» — не дефект порта**:
ожидание не подтверждается оракулом. Экран, который я мерил
(`docs/port/playthrough/title-screen.txt`), — экран, который рисует сам порт
(«the logo and the first pictures of the intro»), а не сцена игры; у него нет
соответствия в upstream, и оракул его не регулирует.

Что остаётся открытым — уже не дефект, а **запрос на функцию**: если нужен
аттракт DOS-версии (заставка, музыка интро и голос заря на старте), это надо
делать явно, отдельной задачей, в слое исполнителя (`lolcore/game/**`).
