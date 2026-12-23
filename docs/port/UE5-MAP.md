# UE5-MAP — what the core is, and what UE 5.8 replaces it with

This is the map of the core we have now against Unreal Engine 5.8. It
answers one question per subsystem of `lolcore/`: **what does UE have,
and which class or system takes the place of what we wrote?**

No UE code is written here. This is the map only.

The ground rule of the port: the game draws its own 320×200 indexed
frame, with its own fonts, its own palette and its own rasterizer. That
is why the frame of the standalone build is byte for byte the frame of
the oracle. In UE the same frame becomes a texture — the game's pixels
still come from the game's own code, so the gate stays true in UE too.

---

## 1. The layers of the core

| Layer | Lines | What lives there |
|---|---:|---|
| `lolcore/platform/` | 2294 | our own `String`, `Path`, streams, containers, `PixelFormat`, `Rect`, `Random`, tags |
| `lolcore/data/` | 4946 | the asset layer: archives, the search set, the container index, settings, thumbnails, audio buffers |
| `lolcore/game/` | 43303 | the game itself: engine, screens, GUI, scripts, sequences, sound, text, resources |
| `lolcore/host/` | 1149 | the contract the core speaks through (`lol::Host`, `lol::EventManager`, `lol::AudioMixer`, `lol::SaveFileManager`, `lol::Keymap`) |
| `host/linux/` | 1081 | the working host: a headless framebuffer, a null audio device, the clock, the filesystem |
| `lolcore/tools/` | 226 | the independence gate |

The game layer is the game's own code and stays as it is. The platform
and data layers are the parts that UE's own engine replaces; the host
layer is the part that UE's engine *implements*.

---

## 2. The host contract, subsystem by subsystem

`lolcore/host/lol_host.h` is the boundary. Every method of it is a
question the game asks the world around it. In UE, the world answers
these questions itself, so the host becomes a thin adapter over UE's
own systems.

### 2.1 Host graphics → the viewport and the texture

| Our contract | UE 5.8 | The class that takes its place |
|---|---|---|
| `initGraphics(320, 200, PixelFormat)` | the viewport owns the backbuffer | `UGameViewportClient` + `FViewport`; the indexed surface becomes `UTexture2D` (`PF_B8G8R8A8`) created with `UTexture2D::CreateTransient` |
| `copyRectToScreen(src, pitch, x, y, w, h)` | upload a region of a texture | `FTexture2DDynamic::UpdateTextureRegions` |
| `updateScreen()` | the end of the game's frame | the game's tick: `AActor::Tick` / `UGameInstance::Tick`; UE presents, we only mark the frame |
| `palette().setRange(...)` | an indexed image needs a palette table | a 256×1 `UTexture2D` (or `UTexture2D` + `FLinearColor` array) that is updated when the palette changes |
| `palette().grab(...)` | read the palette back | the same texture, read through `FTexture2DDynamic` |
| `setShakePos(x, y)` | the camera shake of the game | `UCameraComponent::AddCameraShake`, `APlayerCameraManager::StartCameraShake` |
| `replaceCursor(...)`, `showMouse(bool)` | the mouse of the player | `APlayerController::SetCursor` (`EMouseCursor`), `SetInputMode` |
| `getMousePos(x, y)`, `warpMouse(x, y)` | the mouse of the player | `APlayerController::GetMousePosition`, `SetMouseLocation` |
| `writeScreenshot(path)` | a screenshot of the game | `FScreenshotRequest::RequestScreenshot`, `GEngine->GameViewport->OnScreenshotCaptured` |

**What stays ours:** the 320×200 indexed surface, the palette arithmetic
(`lol::Palette`), and the way the game writes its pixels. UE never
draws the game's frame.

### 2.2 Host audio → the sound assets and the audio components

| Our contract | UE 5.8 | The class that takes its place |
|---|---|---|
| `playSound(AudioBuffer*, volume)` | a sound that plays | `USoundWave` (raw PCM at import) + `UAudioComponent::Play`; the handle of ours becomes the component's playback state |
| `stopSound(handle)` | stop it | `UAudioComponent::Stop` |
| `isSoundPlaying(handle)` | is it playing | `UAudioComponent::IsPlaying` |
| `setVolume(category, volume)` | the volume of a kind of sound | `USoundClass` + `UAudioComponent::SetVolumeMultiplier` |
| `lol::AudioMixer` (the host's own mixer) | the audio device | `FAudioDevice` / the engine's `AudioMixer`; our mixer exists only because the standalone host has no sound card |

**What stays ours:** the game's own `Kyra::SoundDriver`, which knows
which sound resource belongs to which event of the script.

### 2.3 Host input → the player's controller

| Our contract | UE 5.8 | The class that takes its place |
|---|---|---|
| `pollEvent(Event&)` | the events of the player | `APlayerController` input; `FKeyEvent`, `FAnalogInputEvent`, `FPointerEvent` |
| `pushEvent(Event)` | an event we make | `FSlateApplication::ProcessEvent` or a direct call into the game's own handler |
| `registerKeyCallback(code, cb)` | a binding of a key to an action | `UEnhancedInputComponent::BindAction`, `UInputAction` |
| `setKeyCallbacksEnabled(bool)` | the input is on or off | `APlayerController::SetIgnoreMoveInput` / `SetInputEnabled` |
| `lol::Keymap` (named actions) | named actions | `UInputMappingContext` + `UInputAction`; the game's own names (`"attack"`, `"use"`) become the action names |
| `lol::Event`, `lol::EventType`, `lol::KeyCode` | the input of the game | UE's `FKey`; our enum is the game's own list of keys and stays |

### 2.4 Host time → the clock and the world delta

| Our contract | UE 5.8 | The class that takes its place |
|---|---|---|
| `getMillis()` | the monotonic clock | `FPlatformTime::Seconds()` (×1000) |
| `delayMillis(ms)` | wait a moment | the world tick; the game's `delay()` becomes a timer on the next tick |
| `getTimeAndDate(t)` | the wall clock | `FDateTime::Now()` |

### 2.5 Host filesystem → the platform file and the save games

| Our contract | UE 5.8 | The class that takes its place |
|---|---|---|
| `openFile(path, out)` | read a file | `IFileManager::Get().CreateFileReader`, `FFileHelper::LoadFileToArray` |
| `pathExists`, `pathIsDirectory`, `listDirectory` | what is on disk | `IFileManager::FileExists` / `DirectoryExists` / `FindFiles`, `IPlatformFile` |
| `writeFile(path, data, size)` | write a file | `FFileHelper::SaveArrayToFile` |
| `lol::SaveFileManager` (list, exists, remove, rename) | the slots of the game | `UGameplayStatics::SaveGameToSlot` / `LoadGameFromSlot` / `DeleteGameInSlot` with a `USaveGame` subclass; the game's own format is written by our own serializer |
| `lol::Settings` (get/set/has) | the settings of the game | `GConfig` (`GGameIni`), `UGameUserSettings`, `UDeveloperSettings` for the class defaults |
| `lol::ContainerIndex` (the index of the game's containers) | a table of the game | `UDataTable` or a `FStaticData` table loaded at startup |
| the decomposed tree (`lol::FileTreeArchive`, `lol::DecomposedArchive`) | the assets of the game | `UAssetManager`, `FPackagePath`, or a cooked pak; the game's own `kyra.dat` stays a file of ours |
| `lol::computeStreamMD5` | the digest of a file | `FMD5::HashBuffer` |
| `lol::saveThumbnail` / `loadThumbnail` / `createThumbnail` | the picture of a save game | `UTexture2D` + `FImageCore`; the game's own thumbnail format stays ours |

### 2.6 Host text → the text of the game

| Our contract | UE 5.8 | The class that takes its place |
|---|---|---|
| `decodeText(data, size)` | a string of the game | `FString::From...`; the game's own code pages stay a table of ours, because the game has its own encodings |
| the bitmap font of the game (`DOSFont`) | a font | `UFont` (`UFontFace`) or a `UTexture2D` + our own widget, because the gate needs the game's own glyphs |

---

## 3. The platform layer → UE's own utilities

`lolcore/platform/` was written because the framework's `Common::`
carried more than the game used. Each of its pieces has a counterpart
in UE, and the counterpart is the better one — the reason to port at all.

| Our utility | UE 5.8 | The class that takes its place |
|---|---|---|
| `lol::String` | a string of the engine | `FString` |
| `lol::Path` | a path of the engine | `FPaths`, `FPaths::Combine` |
| `lol::ReadStream` / `WriteStream` | a stream of bytes | `FArchive`, `FMemoryReader`, `FMemoryWriter`, `FBufferReader` |
| `lol::StringArray`, `lol::Array` | a list | `TArray<T>`, `TSet`, `TMap` |
| `lol::stricmp` | a case-blind compare | `FString::Equals(..., ESearchCase::IgnoreCase)` |
| `lol::PixelFormat` | a pixel layout | `EPixelFormat`, `UE::PixelFormat` |
| `lol::Rect` | a rectangle | `FIntRect`, `FBox2D` |
| `lol::Random` | a random stream | `FRandomStream` |
| `lol::tag2str`, `lol::IFF_ID`, `MKTAG` | nothing of the kind | stays ours; the game tags its own chunks |
| `lol::version()` | the version of the build | `FEngineVersion::Current().ToString()`, `FApp::GetBuildVersion` |
| `lol::warning` / `lol::error` | the log | `UE_LOG(LogTemp, Warning, ...)` with a log category of the game |
| `lol::Functor0/1/2`, `Functor*Mem` | a callback | `TFunction`, `TFunctionRef`, `DECLARE_DELEGATE_*` |

---

## 4. The game layer → what stays the game's

The game layer is not rewritten into UE. It is the game: its state
machine, its scripts, its scenes. UE hosts it.

| Our game subsystem | UE 5.8 | The class or system that takes its place |
|---|---|---|
| `lol::Game` (the game's own base) | the game itself | `UGameInstance` + `AGameModeBase`; the life cycle of ours (`init`, `run`, `quit`) becomes the life cycle of UE |
| `KyraEngine_v1`, `LoLEngine` | the rules of the game | `AGameModeBase` (the rules) — the state machine inside stays C++ |
| `Kyra::Screen`, `Screen_v2` | the screen of the game | an `AActor` with a `UTexture2D` component, or a `UWorldSubsystem`; the rasterizer and the fonts stay ours |
| `Kyra::GUI`, `GUI_v1`, `GUI_LoL` | the windows of the game | `UUserWidget`, `UMenuWidget`; the game's own widgets become `UWidget` subclasses or Blueprint widgets, and the game's own layout stays in the game's code |
| `TIM` / `Script` interpreters | nothing of the kind | stays ours; UE has no equivalent, and the game's scripts are the game's own |
| `Sequences` (the intro) | a cinematic | `ALevelSequence` + `UMovieScene` if the intro is redone in UE; otherwise the game's own `TIM` player stays, because the gate compares the intro byte for byte |
| `Kyra::Sound`, `Kyra::SoundDriver` | the sound of the game | `USoundWave` + `UAudioComponent`; the mapping of script event → sound file stays ours |
| `Kyra::TextDisplayer` | the text on the screen | `URichTextBlock` / `UTextBlock` in a `UUserWidget`; the game's own text table and its own layout stay ours |
| `Kyra::Resource` (the game's own resources) | the assets of the game | `UAssetManager` / a `UGameInstance` subsystem; the game's own container format stays ours |
| `Kyra::Item` (a 16-bit index into the game's own item table) and the inventory | the items of the game | `USTRUCT` + `TArray` in a `UGameInstance` subsystem for the bag; the items themselves stay the game's own table |
| `WSAMovie_v2` | an animation | `UAnimSequence` / a `UTexture2D` atlas; the game's own WSA stays ours while the intro must stay byte exact |

---

## 5. What is not ported at all

These were cut while the core was being made, and UE has no use for
them either:

- the framework's own launcher, options dialog, theme and widgets
  (`gui/*` of the framework) — UE's own front end takes its place;
- the plugin system and the meta engine / detection tables — UE's module
  system takes their place;
- the framework's general purpose formats, compression, image and video
  libraries — the game uses its own;
- the framework's maths library — the game does its own integer maths.

---

## 6. The order of the port

1. **The contract first.** `lol::Host` stays as it is; every UE class
   above is written behind it. The game does not change.
2. **The platform layer second.** One utility at a time, each one with
   its own build, its own test and its own commit, the way the core was
   made.
3. **The data layer third.** The decomposed tree and the containers of
   `kyra.dat` become an UE pak or an `UAssetManager` root; the game's
   own formats stay readable by the game.
4. **The graphics last.** The frame is uploaded into a `UTexture2D` and
   drawn by a `UUserWidget`; the gate is re-run and the frame must
   still be the same bytes.

At every step the gate of the independence (`lolcore/tools/check_independence.py`)
stays green: the core never names a framework, not even UE's.

## Window and input (wave W4)

The window and input layer in the Linux host is `host/linux/lol_x11_linux.cpp`: the X11
window in which the game frame is displayed, and the translation of X11 events into contract
events (`lolcore/host/lol_host.h`: `Event`, `KeyState`, `KeyCode`,
`kEventKeyDown`/`kEventKeyUp`/`kEventMouseDown`/`kEventMouseUp`/
`kEventMouseMove`).

In UE 5.8 this is the same layer:

| Linux host (X11) | UE 5.8 |
|---|---|
| `X11Window` window (320x200, nearest-neighbour) | `FViewport` (or `UTexture2D` + `FCanvas`) |
| `XPutImage` of the frame into the window | `FCanvas::DrawTile` / updating `UTexture2D` |
| `KeyPress`/`KeyRelease` ⇒ `kEventKeyDown`/`kEventKeyUp` | `FKeyEvent` (`IE_Pressed`/`IE_Released`) of the `Input` module |
| `ButtonPress`/`ButtonRelease` ⇒ `kEventMouseDown`/`kEventMouseUp` | `FInputEvent` with type `IE_Pressed` and `GetEffectingButton()` |
| `MotionNotify` ⇒ `kEventMouseMove` | `FInputEvent` of type `IE_MouseMove` / `IE_AxisMove` |
| XK_* table ⇒ `KeyCode` | `EKeys` (the same table as `FKey`) |
| mouse coordinates in the 320x200 system | coordinates in the viewport system, `FViewport::GetMousePos` |

Keys: the `KeyCode` contract mirrors `EKeys` in values (letters and digits are
ASCII codes, arrows and F-keys are 0x100 and above), so the mapping
`XK_*` ⇒ `KeyCode` transfers to UE as `EKey` ⇒ `EKeys`.

Details of building, running, VNC access, and the full key mapping table
are in `docs/port/INTERACTIVE.md`.
