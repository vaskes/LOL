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

#include "game/sound/sound_driver.h"

#include "data/lol_audio.h"
#include "data/lol_settings.h"
#include "game/resource/resource.h"

#include "host/lol_host.h"
#include "platform/lol_stream.h"

namespace Kyra {

SoundDriver::SoundDriver(KyraEngine_v1 *vm, lol::AudioMixer *mixer)
	: Sound(vm, mixer), _loadedFile(), _audioResourceSet(0), _playing(nullptr), _playingHandle(), _fading(false) {
}

SoundDriver::~SoundDriver() {
	haltTrack();
}

Sound::kType SoundDriver::getMusicType() const {
	// The game has one way of playing music, and this is it.
	return kAdLib;
}

bool SoundDriver::init() {
	return true;
}

void SoundDriver::process() {
	if (!_fading)
		return;

	if (_mixer && !_mixer->isSoundHandleActive(_playingHandle))
		_fading = false;
}

void SoundDriver::updateVolumeSettings() {
	if (!_mixer)
		return;

	_mixer->setVolumeForSoundType(lol::AudioMixer::kMusicSoundType,
	                              lol::Settings::getInt("music_volume"));
	_mixer->setVolumeForSoundType(lol::AudioMixer::kSFXSoundType,
	                              lol::Settings::getInt("sfx_volume"));
	_mixer->setVolumeForSoundType(lol::AudioMixer::kSpeechSoundType,
	                              lol::Settings::getInt("speech_volume"));
}

void SoundDriver::initAudioResourceInfo(int set, void *info) {
	// The game names the sets of sound files it ships with: every set is
	// a list of the names of the files of that set.  The list belongs to
	// the game and stays valid as long as the game runs.
	if (set < 0 || set > kMusicFinale)
		return;

	if (!info) {
		_resInfo[set].files = nullptr;
		_resInfo[set].count = 0;
		return;
	}

	const SoundResourceInfo_PC *pc = static_cast<const SoundResourceInfo_PC *>(info);
	_resInfo[set].files = pc->fileList;
	_resInfo[set].count = pc->fileListSize;
}

void SoundDriver::selectAudioResourceSet(int set) {
	// A set without a list of files cannot be selected: the game plays
	// the music of such a set by itself, without naming a file.
	if (set < 0 || set > kMusicFinale)
		return;

	if (_resInfo[set].files && _resInfo[set].count)
		_audioResourceSet = set;
}

bool SoundDriver::hasSoundFile(uint file) const {
	const ResourceSet &set = _resInfo[_audioResourceSet];
	return file < set.count && set.files[file] != nullptr;
}

void SoundDriver::loadSoundFile(uint file) {
	// The file is named by the list of the set that is selected.
	const ResourceSet &set = _resInfo[_audioResourceSet];
	if (file < set.count && set.files[file])
		loadSoundFile(lol::Path(lol::String(set.files[file])));
}

void SoundDriver::loadSoundFile(const lol::Path &file) {
	fprintf(stderr, "MUSIC: the file that is loaded is %s\n", file.c_str());
	haltTrack();
	_loadedFile = file;
}

void SoundDriver::loadSfxFile(const lol::Path &file) {
	// The sound effects of this game are loaded by their own names.
	(void)file;
}

void SoundDriver::playTrack(uint8 track) {
	if (!_mixer || _loadedFile.empty())
		return;

	// The music is not played from the files of the original game: every
	// track of the game is a WAV file of the content pack, named after the
	// file and after the index of the track inside it:
	//     <root>/game/audio/wav/music/<STEM>/<STEM>-<track>.wav
	// The root is the tree of the game (the --path of the run), so nothing
	// of the original game is needed to hear the music.
	// The names of the pack are the names of the original game, and the
	// game asks for them in the case it likes: the resource layer of the
	// game looks its names up without the case, so the pack is asked that
	// way too.
	//
	// The name of the resource of the game carries its extension
	// ("LORE01A.ADL", "LORE01A.C55", "LORE01A.XMI"), but the directory of
	// the pack is named after the file WITHOUT it ("LORE01A"), and so is
	// the name of the track inside it ("LORE01A-0.wav").  The extension is
	// therefore cut off the name of the resource: the three extensions of
	// the game lead to one and the same directory of the pack.
	lol::String stem = _loadedFile.baseName().c_str();
	stem.toUppercase();

	// The extension is cut off the name: the dot is the last one of the
	// name, and the name of the resource of the game has one dot at most
	// ("LORE01A.ADL").
	size_t dot = std::string::npos;
	for (size_t i = 0; i < stem.size(); i++) {
		if (stem.c_str()[i] == '.')
			dot = i;
	}
	if (dot != std::string::npos)
		stem = stem.substr(0, (uint32_t)dot);

	const lol::String file = lol::String::format("%s-%d.wav", stem.c_str(), (int)track);
	const lol::Path path = lol::Path(lol::Settings::getPath("path"))
	                        .join("game").join("audio").join("wav")
	                        .join("music").join(stem).join(file);

	fprintf(stderr, "MUSIC: the resource %s -> %s\n", _loadedFile.c_str(), path.c_str());

	lol::ReadStream *stream = new lol::FileReadStream(path);
	lol::AudioBuffer *buffer = lol::makeWAVStream(stream);
	delete stream;
	if (!buffer) {
		fprintf(stderr, "MUSIC: the file could not be read\n");
		return;
	}
	fprintf(stderr, "MUSIC: the track %d is played\n", (int)track);

	haltTrack();

	_mixer->playStream(lol::AudioMixer::kMusicSoundType, &_playingHandle, buffer);
	_playing = buffer;
	_fading = false;
}

void SoundDriver::haltTrack() {
	if (_mixer && _mixer->isSoundHandleActive(_playingHandle))
		_mixer->stopHandle(_playingHandle);

	_playing = nullptr;
	_fading = false;
}

void SoundDriver::playSoundEffect(uint16 track, uint8 volume) {
	(void)track;
	(void)volume;
}

void SoundDriver::beginFadeOut() {
	// The sound fades out by itself: the mixer stops it when it is done.
	_fading = true;
}

} // namespace Kyra
