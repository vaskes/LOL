/*
 * lolcore — the host interface.
 *
 * This is the ONLY boundary between the game core and the outside world.
 * The core (lolcore/game, lolcore/data) knows nothing else: it draws
 * through this interface, it hears through it, it reads its input through
 * it, it asks the clock through it, it opens its files through it, and it
 * prints its text through it.
 *
 * In UE 5.8 this interface is implemented by the engine side:
 *
 *   graphics  offscreen render target + UTexture2D / FTexture2DDynamic
 *   audio     USoundWave + UAudioComponent (music streams)
 *   input     FInputAction / APlayerController
 *   time      FPlatformTime, world delta
 *   files     IPlatformFile, pak
 *   text      UE fonts or the game's own bitmap font
 *
 * The Linux implementation in host/linux/ exists to run and verify the core
 * outside the engine. It is a reference implementation, not the target.
 *
 * The interface is deliberately small. The whole host layer (this header
 * plus the Linux implementation) is held under 8 kLOC: if it grows past
 * that, the boundary was drawn in the wrong place and the core is growing
 * a second ScummVM inside itself.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_HOST_H
#define LOLCORE_HOST_H

#include "platform/lol_base_types.h"
#include "platform/lol_container.h"
#include "platform/lol_stream.h"
#include "platform/lol_string.h"
#include "platform/lol_text.h"
#include "platform/lol_types.h"

#include <cstdint>
#include <map>
#include <functional>
#include <string>
#include <vector>

namespace lol {

// ---------------------------------------------------------------------------
// Keyboard
// ---------------------------------------------------------------------------

/**
 * A key code. The values are the ones the game logic compares against
 * (the DOS-era set the original engine used), so the core's key handling
 * keeps its meaning without the framework's keymap machinery.
 *
 * The digits are the ASCII digit values: the game computes a save slot
 * from the digit that was pressed, so they have to stay consecutive.
 */
enum KeyCode : uint16_t {
	kKeyNone = 0,
	kKeyEscape = 1,
	kKeyBackspace = 8,
	kKeyTab = 9,
	kKeyReturn = 13,
	kKeySpace = 32,
	kKeyPeriod = 46,
	kKeySlash = 47,
	kKeyComma = 44,
	kKeyMinus = 45,
	kKeyPlus = 43,
	kKeySemicolon = 59,
	kKeyColon = 58,
	kKeyLess = 60,
	kKeyGreater = 62,
	kKey0 = 48,
	kKey1 = 49,
	kKey2 = 50,
	kKey3 = 51,
	kKey4 = 52,
	kKey5 = 53,
	kKey6 = 54,
	kKey7 = 55,
	kKey8 = 56,
	kKey9 = 57,
	kKeyA = 65,
	kKeyB = 66,
	kKeyC = 67,
	kKeyD = 68,
	kKeyE = 69,
	kKeyF = 70,
	kKeyG = 71,
	kKeyH = 72,
	kKeyI = 73,
	kKeyJ = 74,
	kKeyK = 75,
	kKeyL = 76,
	kKeyM = 77,
	kKeyN = 78,
	kKeyO = 79,
	kKeyP = 80,
	kKeyQ = 81,
	kKeyR = 82,
	kKeyS = 83,
	kKeyT = 84,
	kKeyU = 85,
	kKeyV = 86,
	kKeyW = 87,
	kKeyX = 88,
	kKeyY = 89,
	kKeyZ = 90,
	kKeyLeft = 0x100,
	kKeyUp = 0x101,
	kKeyRight = 0x102,
	kKeyDown = 0x103,
	kKeyHome = 0x104,
	kKeyEnd = 0x105,
	kKeyPageUp = 0x106,
	kKeyPageDown = 0x107,
	kKeyF1 = 0x110,
	kKeyF2 = 0x111,
	kKeyF3 = 0x112,
	kKeyF4 = 0x113,
	kKeyF5 = 0x114,
	kKeyF6 = 0x115,
	kKeyF7 = 0x116,
	kKeyF8 = 0x117,
	kKeyF9 = 0x118,
	kKeyF10 = 0x119,
	kKeyF11 = 0x11A,
	kKeyF12 = 0x11B,
	kKeyKp0 = 0x120,
	kKeyKp1 = 0x121,
	kKeyKp2 = 0x122,
	kKeyKp3 = 0x123,
	kKeyKp4 = 0x124,
	kKeyKp5 = 0x125,
	kKeyKp6 = 0x126,
	kKeyKp7 = 0x127,
	kKeyKp8 = 0x128,
	kKeyKp9 = 0x129,
	kKeyKpMinus = 0x12A,
	kKeyKpPlus = 0x12B
};

/**
 * The modifier flags a key event carries.
 *
 * These are flags, not key codes: the game asks "was ctrl held?" by
 * testing the flags of the key event.
 */
inline constexpr uint32_t kKeyCtrl = 1u << 0;
inline constexpr uint32_t kKeyAlt = 1u << 1;
inline constexpr uint32_t kKeyShift = 1u << 2;
inline constexpr uint32_t kKeyMeta = 1u << 3;

/**
 * The printable character a function key stands for.
 *
 * The game binds the function keys by their ascii value, so the values
 * have to be the ones the original engine used.
 */
inline constexpr uint16_t ASCII_F1 = 315;
inline constexpr uint16_t ASCII_F2 = 316;
inline constexpr uint16_t ASCII_F3 = 317;
inline constexpr uint16_t ASCII_F4 = 318;
inline constexpr uint16_t ASCII_F5 = 319;
inline constexpr uint16_t ASCII_F6 = 320;
inline constexpr uint16_t ASCII_F7 = 321;
inline constexpr uint16_t ASCII_F8 = 322;
inline constexpr uint16_t ASCII_F9 = 323;
inline constexpr uint16_t ASCII_F10 = 324;
inline constexpr uint16_t ASCII_F11 = 325;
inline constexpr uint16_t ASCII_F12 = 326;

/**
 * The state of one key at the moment the event was generated.
 *
 * `ascii` is the printable character the key produced, or 0. `flags` holds
 * the modifier bits.
 */
struct KeyState {
	/** The key that was pressed. */
	KeyCode keycode = kKeyNone;

	/** The printable character the key produced, or 0. */
	uint16_t ascii = 0;

	/** The modifier flags that were held: kKeyCtrl, kKeyAlt, kKeyShift. */
	uint32_t flags = 0;

	KeyState() = default;
	KeyState(KeyCode code, uint16_t asciiValue)
		: keycode(code), ascii(asciiValue), flags(0) {}
	explicit KeyState(KeyCode code)
		: keycode(code), ascii(0), flags(0) {}

	/** Forget the key: the state is the one of no key at all. */
	void reset() {
		keycode = kKeyNone;
		ascii = 0;
		flags = 0;
	}

	/** True when every one of the given modifier flags is set. */
	bool hasFlags(uint32_t checkFlags) const {
		return (flags & checkFlags) == checkFlags;
	}
};

// ---------------------------------------------------------------------------
// Input events
// ---------------------------------------------------------------------------

/** The kinds of event the host delivers. */
enum EventType {
	kEventNone = 0,
	kEventKeyDown = 1,
	kEventKeyUp = 2,
	/** The left mouse button went down. */
	kEventMouseDown = 3,
	/** The left mouse button came up. */
	kEventMouseUp = 4,
	kEventMouseMove = 5,
	/** The right mouse button went down. */
	kEventRightMouseDown = 6,
	/** The right mouse button came up. */
	kEventRightMouseUp = 7,
	kEventWheelUp = 8,
	kEventWheelDown = 9,
	kEventQuit = 10,
	kEventReturnToLauncher = 11,
	/** The middle mouse button went down. */
	kEventMiddleMouseDown = 12,
	/** The middle mouse button came up. */
	kEventMiddleMouseUp = 13
};

/** Where the mouse is. The coordinates are in the 320x200 game space. */
struct MouseEvent {
	int x = 0;
	int y = 0;
};

/**
 * One input event.
 */
struct Event {
	/** What happened. */
	EventType type = kEventNone;

	/** The keyboard state. Only meaningful for the key events. */
	KeyState kbd;

	/** The mouse state. Only meaningful for the mouse events. */
	MouseEvent mouse;
};

/** A key binding the game asks the host to provide. */
using KeyCallback = std::function<void(const KeyState &)>;

/**
 * The description of one key binding.
 *
 * The game creates an action for every command it can be given ("attack",
 * "show map", "move forward"), says which event triggers it, and lists the
 * hardware ids it should listen on. The host decides which physical key
 * ends up bound to it.
 */
class Action {
public:
	Action(const char *id, const U32String &description)
		: _id(id ? id : ""), _description(description) {}

	/** The action's unique id, e.g. "AT1". */
	const char *id() const { return _id.c_str(); }

	/** The human readable description of the action. */
	const U32String &description() const { return _description; }

	/** The event this action triggers. */
	const Event &event() const { return _event; }

	/** The action triggers this event. */
	void setEvent(const Event &evt) { _event = evt; }

	/** The action triggers this kind of event. */
	void setEvent(EventType evtType) {
		_event = Event();
		_event.type = evtType;
	}

	/** The action is triggered by a key press. */
	void setKeyEvent(const KeyState &ks) {
		_event = Event();
		_event.type = kEventKeyDown;
		_event.kbd = ks;
	}

	/** The action is triggered by the left mouse button. */
	void setLeftClickEvent() { setEvent(kEventMouseDown); }

	/** The action is triggered by the right mouse button. */
	void setRightClickEvent() { setEvent(kEventRightMouseDown); }

	/** Listen on this hardware id. */
	void addDefaultInputMapping(const String &hwId) {
		_defaultInputMapping.push_back(hwId);
	}

	/** The hardware ids this action listens on. */
	const std::vector<String> &getDefaultInputMapping() const {
		return _defaultInputMapping;
	}

private:
	String _id;
	U32String _description;
	Event _event;
	std::vector<String> _defaultInputMapping;
};

/**
 * A named set of key bindings.
 *
 * The game registers its bindings at start-up (attack, map, move, turn, ...)
 * and the host decides which physical key triggers which action. In UE 5.8
 * that is an FInputAction; in the Linux host it is the key queue.
 */
class Keymap {
public:
	/** The kinds of keymap the game asks for. */
	enum Type {
		/** The keymap of the game itself. */
		kKeymapTypeGame = 0,
		/** The keymap of the editor of the game. */
		kKeymapTypeEditor = 1
	};

	virtual ~Keymap() = default;

	/** The name of the keymap, e.g. "lolkeyb". */
	virtual const char *name() const = 0;

	/**
	 * Bind an action to a key.
	 *
	 * @param actionId  the action's id, e.g. "AT1"
	 * @param desc      a human readable description
	 * @param key       the key that triggers it
	 */
	virtual void mapKey(const char *actionId, const char *desc, KeyCode key) = 0;

	/** The key bound to an action, or kKeyNone. */
	virtual KeyCode getActionKey(const char *actionId) const = 0;

	/** Register an action with this keymap. The keymap does not own it. */
	virtual void addAction(Action *action) = 0;

	/** Enable or disable every binding of this keymap. */
	virtual void setEnabled(bool enabled) = 0;

	/** True when the bindings are enabled. */
	virtual bool isEnabled() const = 0;
};

/**
 * A keymap the game asks for by name.
 *
 * The game creates its keymaps itself: it knows the kind of the keymap,
 * the name it is asked for under, and the name the player sees.
 */
class GameKeymap : public Keymap {
public:
	GameKeymap(Type type, const char *name, const char *description)
		: _type(type), _name(name ? name : ""), _description(description ? description : "") {}

	/** The kind of the keymap. */
	Type type() const { return _type; }

	const char *name() const override { return _name.c_str(); }

	/** The name the player sees. */
	const char *description() const { return _description.c_str(); }

	void mapKey(const char *actionId, const char *desc, KeyCode key) override {
		_keys[String(actionId ? actionId : "")] = key;
	}

	KeyCode getActionKey(const char *actionId) const override {
		auto it = _keys.find(String(actionId ? actionId : ""));
		return it == _keys.end() ? kKeyNone : it->second;
	}

	void addAction(Action *action) override {
		if (action)
			_actions.push_back(action);
	}

	void setEnabled(bool enabled) override { _enabled = enabled; }
	bool isEnabled() const override { return _enabled; }

	/** The actions of the keymap. */
	const std::vector<Action *> &actions() const { return _actions; }

private:
	Type _type;
	String _name;
	String _description;
	std::map<String, KeyCode> _keys;
	std::vector<Action *> _actions;
	bool _enabled = true;
};

/** The keymaps the game asked for, in the order it asked for them. */
using KeymapArray = std::vector<Keymap *>;

/**
 * A keymap registry: the game asks for its keymaps by name.
 */
class Keymapper {
public:
	virtual ~Keymapper() = default;

	/**
	 * The keymap with this name.
	 *
	 * The keymap is created when it does not exist yet, so the game can
	 * ask for the keymap it wants by name alone.
	 */
	virtual Keymap *getKeymap(const char *name) = 0;
};

/** The id of the standard action bound to the left mouse button. */
inline constexpr const char *kStandardActionLeftClick = "LCLK";
/** The id of the standard action bound to the right mouse button. */
inline constexpr const char *kStandardActionRightClick = "RCLK";

/**
 * The input queue.
 *
 * The game pulls events from it; the host fills it.
 */
class EventManager {
public:
	virtual ~EventManager() = default;

	/** Take the next pending event. Returns false when there is none. */
	virtual bool pollEvent(Event &out) = 0;

	/** Push an event into the queue. */
	virtual void pushEvent(const Event &evt) = 0;

	/** The mouse position, in game coordinates. */
	virtual Point getMousePos() = 0;

	/** The keymaps the game registered. */
	virtual Keymapper *getKeymapper() = 0;

	/**
	 * True when the game has been asked to stop.
	 *
	 * The host asks for this when the player closes the window; the game
	 * asks for it when it wants to leave.
	 */
	virtual bool shouldQuit() const = 0;

	/** Ask the game to stop. */
	virtual void quitGame() = 0;
};

// ---------------------------------------------------------------------------
// Graphics
// ---------------------------------------------------------------------------

/**
 * The layout of the pixels of a surface.
 *
 * The core works in CLUT8: it decodes its own shapes into indexed pixels
 * and picks the colors through a 256-entry palette. The core therefore keeps
 * the pixels as indices and lets the host resolve them — in UE that becomes
 * a render target with a palette texture, in Linux a framebuffer plus a
 * VGA palette.
 */
struct PixelFormat {
	/** Bytes per pixel: 1 for CLUT8, 2 or 4 for a true colour screen. */
	int bytesPerPixel = 1;

	/** The bits per colour channel, for the true colour layouts. */
	int rBits = 5;
	int gBits = 6;
	int bBits = 5;

	/** The bits of the alpha channel, for the layouts that have one. */
	int aBits = 0;

	/** The 8-bit palette layout. */
	static PixelFormat createFormatCLUT8() {
		PixelFormat fmt;
		fmt.bytesPerPixel = 1;
		fmt.rBits = fmt.gBits = fmt.bBits = 0;
		fmt.aBits = 0;
		return fmt;
	}

	/**
	 * The true colour layout of the pack of the graphics: 32 bits per
	 * pixel, four channels of 8 bits, in the order red, green, blue,
	 * alpha.  The alpha is the mask of the transparency of the figure.
	 */
	static PixelFormat createFormatRGBA32() {
		PixelFormat fmt;
		fmt.bytesPerPixel = 4;
		fmt.rBits = fmt.gBits = fmt.bBits = 8;
		fmt.aBits = 8;
		return fmt;
	}

	/**
	 * Pack a colour into a pixel value of this layout.
	 *
	 * The channels are the ones the layout says they are; the values are
	 * scaled down to the number of bits the layout has.
	 */
	uint32_t RGBToColor(uint8_t r, uint8_t g, uint8_t b) const {
		if (bytesPerPixel < 2)
			return 0;
		const uint32_t rMax = (1u << rBits) - 1u;
		const uint32_t gMax = (1u << gBits) - 1u;
		const uint32_t bMax = (1u << bBits) - 1u;
		return ((uint32_t)r * rMax / 255u) |
		       (((uint32_t)g * gMax / 255u) << rBits) |
		       (((uint32_t)b * bMax / 255u) << (rBits + gBits));
	}

	/**
	 * Split a pixel value into its colour channels.
	 *
	 * For a true colour layout this reads the channel bits out of the
	 * value. For a palette layout the value is an index, and the caller
	 * resolves it through the palette.
	 */
	void colorToRGB(uint32_t color, uint8_t &r, uint8_t &g, uint8_t &b) const {
		if (bytesPerPixel < 2) {
			// A palette index: the caller resolves it through the palette.
			r = g = b = (uint8_t)color;
			return;
		}
		const uint32_t mask = (1u << rBits) - 1u;
		r = (uint8_t)((color & mask) * 255u / mask);
		g = (uint8_t)(((color >> rBits) & mask) * 255u / mask);
		b = (uint8_t)(((color >> (rBits + gBits)) & mask) * 255u / mask);
	}
};

/**
 * A surface of the pixels of the screen of the host.
 *
 * The surface holds the pixels in the format of the screen: one byte, a
 * palette index (CLUT8), or four bytes, the colours and the alpha of the
 * true colour layout (RGBA32).  The pitch is the number of the bytes of a
 * row.
 */
struct Surface {
	int width = 0;
	int height = 0;
	int pitch = 0;
	int bytesPerPixel = 1;
	/**
	 * The number of the pixels of the frame that one cell of the game
	 * takes: 1 (the game of 1994) or 4 (the scale of the content of 4).
	 * The host needs it to give the mouse of the player the coordinates
	 * of the game (the cells), and not the coordinates of the frame.
	 */
	int cellScale = 1;
	/**
	 * The row of the frame that holds the row 0 of the field of the game: the
	 * frame of the wide field has the stone band above the field (wave
	 * W42.55).  The host needs it to give the mouse of the player the
	 * coordinates of the field of the game.
	 */
	int gameOriginY = 0;
	/**
	 * The column of the frame that holds the column 0 of the field of the
	 * game: the frame of the cinematic (the intro, the prologue, the main
	 * menu and the history) centres the field of the game in the frame of
	 * 416 cells (the wave W42.75).  The host needs it to give the mouse of
	 * the player the coordinates of the field of the game.
	 */
	int gameOriginX = 0;
	PixelFormat format = PixelFormat::createFormatCLUT8();
	std::vector<uint8_t> pixels; // width*height*bytesPerPixel

	Surface() = default;
	Surface(int w, int h);

	/**
	 * Allocate the surface.
	 *
	 * The format says what a pixel is.  The default is the palette
	 * layout of the game of 1994; the true colour layout is the one of
	 * the pack of the PNGs.
	 */
	void create(int w, int h, const PixelFormat &format = PixelFormat::createFormatCLUT8());
	void release();

	/** True when the pixels of the surface are true colour. */
	bool isTrueColour() const { return bytesPerPixel >= 2; }

	/** Give the surface's memory back. Same as release(). */
	void free() { release(); }

	bool empty() const { return pixels.empty(); }

	uint8_t *getBasePtr(int x, int y);
	const uint8_t *getBasePtr(int x, int y) const;
	uint8_t *row(int y) { return getBasePtr(0, y); }
	const uint8_t *row(int y) const { return getBasePtr(0, y); }

	/** Copy a rectangle of `src` into this surface at (x, y). */
	void copyRect(const Surface &src, int x, int y, int w, int h);
	/** Fill a rectangle with one palette index (a surface of CLUT8). */
	void fillRect(int x, int y, int w, int h, uint8_t color);
	/** Fill a rectangle with one true colour (a surface of RGBA32). */
	void fillRectRGBA(int x, int y, int w, int h, uint8_t r, uint8_t g, uint8_t b, uint8_t a);
};

/**
 * Copy a rectangle of pixels into a surface.
 *
 * The pixels are of the format of the surface: one byte (CLUT8) or four
 * (RGBA32).  The pitch of the source is the number of the bytes of its
 * row.  A rectangle that does not fit into the surface is cut off at the
 * right and at the bottom.
 */
void copyPixelsToSurface(Surface &dst, const void *src, int srcPitch, int x, int y, int w, int h);

/**
 * The 256-entry VGA palette, 3 bytes per entry.
 *
 * The entries are the raw 6-bit VGA values the game works with; the host
 * expands them to 8 bits when it presents the frame.
 */
struct Palette {
	uint8_t rgb[256 * 3] = {};

	void set(uint8_t index, uint8_t r, uint8_t g, uint8_t b);
	void grab(uint8_t *dst, int start, int count) const;
	void setRange(const uint8_t *src, int start, int count);
};

// ---------------------------------------------------------------------------
// Audio
// ---------------------------------------------------------------------------

/**
 * A span of time.
 *
 * The game asks how long a sound lasts; the answer is in milliseconds.
 */
struct Duration {
	uint32_t _msecs = 0;

	Duration() = default;
	explicit Duration(uint32_t milliseconds) : _msecs(milliseconds) {}

	uint32_t msecs() const { return _msecs; }
};

/**
 * A decoded audio buffer.
 *
 * The game decodes its own sound files (the ADL/VOC format) and hands the
 * host the raw samples. In UE 5.8 that is a USoundWave.
 */
class AudioBuffer : public ReadStream {
public:
	~AudioBuffer() override = default;

	/** The samples, 16-bit signed. */
	virtual const uint8_t *data() const = 0;

	/** The number of bytes. */
	virtual uint32_t size() const override = 0;

	/** The sample rate in Hz. */
	virtual uint32_t rate() const = 0;

	/** The playing time in milliseconds. */
	virtual uint32_t lengthMsec() const = 0;

	/** The playing time, as a duration. */
	Duration getLength() const { return Duration(lengthMsec()); }
};

/** The flag of an unsigned sample stream. */
inline constexpr uint32_t kAudioFlagUnsigned = 1;

/**
 * A handle of a playing sound.
 *
 * The game stores it and asks the mixer whether it is still active.
 */
struct SoundHandle {
	uint32_t value = 0xffffffff;

	bool operator==(const SoundHandle &other) const { return value == other.value; }
	bool operator!=(const SoundHandle &other) const { return value != other.value; }
};

/**
 * The mixer: the game's view of the audio device.
 *
 * The game keeps a set of sound channels and asks the mixer to play a
 * stream on one of them, to stop it, and whether it is still playing.
 */
class AudioMixer {
public:
	/** The sound categories the game distinguishes. */
	enum SoundType {
		kMusicSoundType = 0,
		kSFXSoundType = 1,
		kSpeechSoundType = 2
	};

	/** The full scale volume of the mixer. */
	static constexpr int kMaxMixerVolume = 256;

	virtual ~AudioMixer() = default;

	/**
	 * Play a stream on a channel.
	 *
	 * @param type     the sound category
	 * @param handle   receives the handle of the playing sound
	 * @param buffer   the samples; the mixer takes ownership
	 * @param id       the identifier of the stream: the framework plays a
	 *                 stream with the same id only once.  The game does not
	 *                 use it, and the id is the fourth argument of the
	 *                 framework as well: the call of the game puts the
	 *                 volume of the sound there, and it was lost while the
	 *                 argument was missing.
	 * @param volume   0..kMaxMixerVolume, the volume of the sound itself
	 * @param balance  the stereo balance, 0 for the centre
	 */
	virtual void playStream(SoundType type, SoundHandle *handle,
	                        AudioBuffer *buffer, int id = -1,
	                        int volume = kMaxMixerVolume,
	                        uint8_t balance = 0) = 0;

	/** Stop the sound with this handle. */
	virtual void stopHandle(SoundHandle handle) = 0;

	/** True while the sound with this handle is playing. */
	virtual bool isSoundHandleActive(SoundHandle handle) const = 0;

	/** The time the sound with this handle has been playing, in milliseconds. */
	virtual uint32_t getSoundElapsedTime(SoundHandle handle) const = 0;

	/** Set the volume of a sound category (0..kMaxMixerVolume). */
	virtual void setVolumeForSoundType(SoundType type, int volume) = 0;
};

/**
 * The date and the time.
 *
 * The game puts it into the savegame header, so the host provides it.
 */
struct TimeDate {
	int tm_sec = 0;    // seconds (0 - 60)
	int tm_min = 0;    // minutes (0 - 59)
	int tm_hour = 0;   // hours (0 - 23)
	int tm_mday = 0;   // day of month (1 - 31)
	int tm_mon = 0;    // month of year (0 - 11)
	int tm_year = 0;   // year - 1900
	int tm_wday = 0;   // days since Sunday (0 - 6)
};

/**
 * The save files of the game.
 *
 * The game saves its state and loads it back through this: the host
 * decides where the files live and how they are named.
 */
class SaveFileManager {
public:
	virtual ~SaveFileManager() = default;

	/** Open a save file for reading. The caller owns the stream. */
	virtual ReadStream *openForLoading(const String &name) = 0;

	/** Open a save file for writing. The caller owns the stream. */
	virtual WriteStream *openForSaving(const String &name) = 0;

	/** The names of the save files that match the pattern. */
	virtual StringArray listSavefiles(const String &pattern) = 0;

	/** True when the save file with this name exists. */
	virtual bool exists(const String &name) const = 0;

	/** Remove the save file with this name. */
	virtual bool removeSavefile(const String &name) = 0;

	/** Rename a save file. */
	virtual bool renameSavefile(const String &oldName, const String &newName) = 0;

	/** The error of the last operation, when it failed. */
	virtual Error getError() const = 0;
};

// ---------------------------------------------------------------------------
// The host
// ---------------------------------------------------------------------------

/**
 * The host: everything the core needs from the outside world.
 *
 * The core holds one of these and calls into it. Nothing in the core
 * touches a platform API directly.
 */
class Host {
public:
	virtual ~Host() = default;

	// -- graphics ----------------------------------------------------------

	/** The screen surface: 320x200, 8-bit indexed. Owned by the host. */
	virtual Surface &screen() = 0;

	/** The current palette. Owned by the host. */
	virtual Palette &palette() = 0;

	/**
	 * Copy a rectangle of indexed pixels to the screen.
	 * The pitch is in bytes and may exceed the width.
	 */
	virtual void copyRectToScreen(const void *src, int pitch, int x, int y, int w, int h) = 0;

	/** Present the screen. Called when a frame is complete. */
	virtual void updateScreen() = 0;

	/** Move the screen origin for a shake effect. */
	virtual void setShakePos(int x, int y) = 0;

	/**
	 * The window of the game: its size in pixels.
	 *
	 * The game asks the host for a window of the size it needs; the host
	 * decides what it gives. The pixel format is the one of the host, or
	 * null when the host keeps its own.
	 */
	virtual void initGraphics(int width, int height, const PixelFormat *format = nullptr) = 0;

	/**
	 * The cursor of the mouse.
	 *
	 * The game draws its own cursor into the given buffer and hands it to
	 * the host, which draws it over the screen.
	 */
	virtual void replaceCursor(const uint8_t *image, uint width, uint height, int hotX, int hotY, uint8_t keyColor) = 0;

	/**
	 * The layout of the screen the host presents.
	 *
	 * The core renders into it, so it has to know whether a pixel is one
	 * palette index or two or four bytes of true colour.
	 */
	virtual PixelFormat screenFormat() const {
		return PixelFormat::createFormatCLUT8();
	}

	/**
	 * Write `count` palette entries into the host palette, starting at
	 * `start`. The entries are three bytes each: red, green, blue.
	 */
	virtual void setPalette(const uint8_t *colors, int start, int count) {
		palette().setRange(colors, start, count);
	}

	/** Read `count` palette entries out of the host palette. */
	virtual void grabPalette(uint8_t *colors, int start, int count) {
		palette().grab(colors, start, count);
	}

	/** Hide the mouse cursor the host draws over the screen. */
	virtual void hideOverlay() {}

	/** The mouse position, in game coordinates. */
	virtual void getMousePos(int &x, int &y) = 0;

	/** Move the mouse cursor to a position, in game coordinates. */
	virtual void warpMouse(int x, int y) = 0;

	/** Show or hide the mouse cursor. */
	virtual void showMouse(bool visible) = 0;

	/**
	 * Write the screen to a file. The format is decided by the host;
	 * the Linux host writes a 24-bit BMP.
	 */
	virtual bool writeScreenshot(const std::string &path) = 0;

	// -- audio -------------------------------------------------------------

	/**
	 * Play a decoded audio buffer.
	 *
	 * @param buffer   the samples; the host takes ownership
	 * @param volume   0..100
	 * @return a handle that identifies the playing sound
	 */
	virtual uint32_t playSound(AudioBuffer *buffer, int volume) = 0;

	/** Stop the sound with this handle. */
	virtual void stopSound(uint32_t handle) = 0;

	/** True while the sound with this handle is still playing. */
	virtual bool isSoundPlaying(uint32_t handle) = 0;

	/** Set the volume of a sound category (0..100). */
	virtual void setVolume(int category, int volume) = 0;

	// -- input -------------------------------------------------------------

	/**
	 * Take the next pending event. Returns false when there is none.
	 */
	virtual bool pollEvent(Event &out) = 0;

	/**
	 * Push an event into the queue. The game uses this to inject the
	 * events it synthesises itself.
	 */
	virtual void pushEvent(const Event &evt) = 0;

	/**
	 * Register a callback for a key. The host calls it when the key
	 * changes state.
	 */
	virtual void registerKeyCallback(KeyCode code, KeyCallback cb) = 0;

	/** Enable or disable the key callbacks. */
	virtual void setKeyCallbacksEnabled(bool enabled) = 0;

	/** The keymap registry. The game asks it for its keymaps by name. */
	virtual Keymapper *keymapper() = 0;

	/** The input queue. The game pulls its events from here. */
	virtual EventManager *eventManager() = 0;

	/**
	 * The save files of the game.
	 *
	 * The game saves and loads through it. The host owns it.
	 */
	virtual SaveFileManager *saveFileManager() = 0;

	/**
	 * The mixer: the game's view of the audio device.
	 *
	 * The game plays its sounds through it and asks it for the volumes.
	 */
	virtual AudioMixer *mixer() = 0;

	// -- settings ----------------------------------------------------------

	/**
	 * A setting, by name. The game reads the language, the volumes, the
	 * render mode, the walk speed and a handful of flags.
	 *
	 * The values are plain strings; the game parses them.
	 */
	virtual bool getSetting(const char *name, std::string &out) const = 0;

	/** Store a setting. */
	virtual void setSetting(const char *name, const std::string &value) = 0;

	/**
	 * Store a setting of this run only.
	 *
	 * The settings of the command line (the path of the assets, the
	 * directory of the savegames) belong to the run and not to the
	 * player: the host does not write them out.
	 */
	virtual void setRuntimeSetting(const char *name, const std::string &value) { setSetting(name, value); }

	/**
	 * Write the settings out.
	 *
	 * The host decides whether that means anything at all: the Linux
	 * host keeps the settings of the player in a file in the directory of
	 * the settings of the user.
	 */
	virtual void flushSettings() {}

	/** True when the setting exists. */
	virtual bool hasSetting(const char *name) const = 0;

	// -- time --------------------------------------------------------------

	/** Milliseconds since the host started. */
	virtual uint32_t getMillis() = 0;

	/** Wait for the given number of milliseconds. */
	virtual void delayMillis(uint32_t millis) = 0;

	/**
	 * True when the clock of the host is the clock of the ticks of the game.
	 *
	 * The mixer of the sound asks the host this: on the virtual clock the
	 * sound of the game is mixed on the time of the game, and not on the
	 * wall clock, and two runs of the same scenario are the same sound.
	 */
	virtual bool virtualClock() const { return false; }

	/** The current wall-clock date and time. */
	virtual void getTimeAndDate(TimeDate &t) = 0;

	// -- files -------------------------------------------------------------

	/**
	 * Open a file for reading. The path is interpreted by the host.
	 * Returns false when the file cannot be opened.
	 */
	virtual bool openFile(const std::string &path, std::vector<uint8_t> &out) = 0;

	/** True when the path exists, be it a file or a directory. */
	virtual bool pathExists(const std::string &path) = 0;

	/** True when the path is a directory. */
	virtual bool pathIsDirectory(const std::string &path) = 0;

	/**
	 * The names of the files of a directory.
	 *
	 * The names are the names of the files themselves, without the
	 * path of the directory.
	 */
	virtual void listDirectory(const std::string &path, std::vector<std::string> &names) = 0;

	/**
	 * Write a file. Returns false on failure.
	 */
	virtual bool writeFile(const std::string &path, const uint8_t *data, uint32_t size) = 0;

	// -- the instrument of the savegame ---------------------------------------

	/**
	 * The number of the iterations of the run.
	 *
	 * One iteration is one turn of the engine that asks the host for
	 * input and gets nothing: the engine runs on, the game does not wait
	 * for the player.  The counter of the iterations is the timeline of a
	 * script of input.
	 */
	virtual uint32_t iterations() const { return 0; }

	/**
	 * The iteration of the playfield at which the instrument of the
	 * savegame has to run (0: never).
	 *
	 * The instrument writes the savegame, reads it back and writes it
	 * again.  The engine asks the host for the counter of the iterations
	 * and counts them from the beginning of the playfield: the
	 * introduction of the game is not the field, and the field is the
	 * state the savegame is about.
	 */
	virtual uint32_t saveRoundtripIteration() const { return 0; }

	// -- text --------------------------------------------------------------

	/**
	 * Convert a byte in the game's 8-bit code page to UTF-8.
	 * The Linux host uses CP437 for the English text; the game ships its
	 * own text tables for the other languages.
	 */
	virtual std::string decodeText(const char *data, uint32_t size) = 0;
};

/**
 * The host the core is running on.
 *
 * The core has exactly one host: the application sets it once, before the
 * game starts. Everything the core needs from the outside world goes
 * through it.
 */
void setHost(Host *host);

/** The host the core is running on. Never null once the game started. */
Host *getHost();

/**
 * Read a file through the host. This is the file access the core uses.
 *
 * @return true when the file was read
 */
bool hostOpenFile(const Path &path, std::vector<uint8_t> &out);

} // namespace lol

#endif // LOLCORE_HOST_H
