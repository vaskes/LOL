/*
 * lolcore — the sound driver of this game.
 *
 * The framework had a driver per platform and per sound card: AdLib,
 * MT-32, General MIDI, the PC speaker, the Amiga, the Mac. This project
 * plays one game on one platform, and it plays its sounds through the
 * host's mixer, so one driver is enough.
 *
 * The driver keeps the sound it was asked to play, and plays it through
 * the mixer the host owns.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_SOUND_DRIVER_H
#define LOLCORE_SOUND_DRIVER_H

#include "game/sound/sound.h"

namespace Kyra {

/**
 * The sound driver of this game.
 *
 * It loads the sound files out of the game's own resources and hands
 * them to the mixer of the host.
 */
class SoundDriver : public Sound {
public:
	SoundDriver(KyraEngine_v1 *vm, lol::AudioMixer *mixer);
	~SoundDriver() override;

	kType getMusicType() const override;

	bool init() override;
	void process() override;
	void updateVolumeSettings() override;

	void initAudioResourceInfo(int set, void *info) override;
	void selectAudioResourceSet(int set) override;

	bool hasSoundFile(uint file) const override;
	void loadSoundFile(uint file) override;
	void loadSoundFile(const lol::Path &file) override;
	void loadSfxFile(const lol::Path &file) override;

	void playTrack(uint8 track) override;
	void haltTrack() override;
	void playSoundEffect(uint16 track, uint8 volume = 0xFF) override;
	void beginFadeOut() override;

private:
	/** The file the sound that is loaded came from. */
	lol::Path _loadedFile;

	/**
	 * The names of the files of one set of sound files.  The game names
	 * the sets it ships with when it starts, and it picks one of them
	 * when it plays.
	 */
	struct ResourceSet {
		const char *const *files = nullptr;
		uint count = 0;
	};

	/** The files of every set of sound files the game named. */
	ResourceSet _resInfo[3];

	/** The set of sound files the game selected. */
	int _audioResourceSet = 0;

	/** The sound that is playing. */
	lol::AudioBuffer *_playing = nullptr;
	lol::SoundHandle _playingHandle;

	/** True while the sound is fading out. */
	bool _fading = false;
};

} // namespace Kyra

#endif // LOLCORE_SOUND_DRIVER_H
