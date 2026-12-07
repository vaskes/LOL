/*
 * sound/sound.cpp
 *
 * Extracted from the ScummVM Kyra engine into lolcore, our own project on
 * the LoL-specific code.
 *
 * The game code is the game's own: the LoL engine, its opcode interpreter,
 * its scenes, its resources, its scripts, its sequences, its sound and its
 * text. The framework it used to sit on is gone: the calls that reached
 * into ScummVM's common/, graphics/, audio/ and gui/ now reach our own
 * platform layer and our host interface.
 *
 * Original: ScummVM, engines/kyra/sound/sound.cpp
 * Licence:  GPLv3, as ScummVM. See the ScummVM COPYRIGHT file.
 */
/* ScummVM - Graphic Adventure Engine
 *
 * ScummVM is the legal property of its developers, whose names
 * are too numerous to list here. Please refer to the COPYRIGHT
 * file distributed with this source distribution.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 */


#include "game/sound/sound.h"

#include <cctype>
#include <cstring>
#include "data/lol_audio.h"
#include "game/resource/resource.h"
#include "platform/lol_stream.h"
#include "platform/lol_types.h"
#include "data/lol_settings.h"

#include "host/lol_host.h"

namespace {

/** The name in the lower case: the names of the index are in the lower case. */
std::string lowerCase(const std::string &text) {
	std::string out(text);
	for (size_t i = 0; i < out.size(); i++)
		out[i] = (char)tolower((unsigned char)out[i]);
	return out;
}

/** Whether two names are the same name, in any case. */
bool equalsIgnoreCase(const std::string &left, const std::string &right) {
	if (left.size() != right.size())
		return false;

	for (size_t i = 0; i < left.size(); i++) {
		const char l = (char)tolower((unsigned char)left[i]);
		const char r = (char)tolower((unsigned char)right[i]);
		if (l != r)
			return false;
	}

	return true;
}

/** The name of the language the game plays in, as the pack names it. */
const char *languageDir(lol::Language lang) {
	switch (lang) {
	case lol::kLanguageFrench:
		return "fre";
	case lol::kLanguageGerman:
		return "ger";
	case lol::kLanguageEnglish:
		return "eng";
	default:
		break;
	}

	return "";
}

/**
 * Whether a candidate of the pack belongs to a language.  The pack keeps
 * the voices of every language apart, in a directory of their own.
 */
bool candidateHasLanguage(const std::string &candidate, const std::string &prefix, const std::string &language) {
	if (candidate.compare(0, prefix.size(), prefix) != 0)
		return false;

	const std::string rest = candidate.substr(prefix.size());
	const size_t end = rest.find('/');
	const std::string dir = (end == std::string::npos) ? rest : rest.substr(0, end);

	return equalsIgnoreCase(dir, language);
}

} // namespace

namespace Kyra {

Sound::Sound(KyraEngine_v1 *vm, lol::AudioMixer *mixer)
	: _vm(vm), _mixer(mixer), _soundChannels(), _musicEnabled(1),
	  _sfxEnabled(true), _wavIndex(), _wavIndexLoaded(false) {
}

Sound::~Sound() {
}

Sound::kType Sound::getSfxType() const {
	return getMusicType();
}

bool Sound::isPlaying() const {
	return false;
}

void Sound::loadWavIndex() const {
	if (_wavIndexLoaded)
		return;
	_wavIndexLoaded = true;

	// The index lives in the content pack, next to the sounds it names.
	const lol::Path index = lol::Path(lol::Settings::getPath("path"))
	                        .join("game").join("audio").join("wav").join("index.tsv");
	std::vector<uint8_t> data;
	if (!lol::hostOpenFile(index, data)) {
		warning("The content index is missing: '%s'", index.c_str());
		return;
	}

	// Every line of the index is a name and a path, separated by a tab.
	const char *p = (const char *)data.data();
	const char *end = p + data.size();
	while (p < end) {
		const char *lineEnd = (const char *)memchr(p, '\n', end - p);
		if (!lineEnd)
			lineEnd = end;
		const char *tab = (const char *)memchr(p, '\t', lineEnd - p);
		if (tab) {
			std::string name(p, tab - p);
			std::string path(tab + 1, lineEnd - tab - 1);
   // The game writes the names in the lower case, the pack keeps
   // them as they were: the key of the index is the lower case.
   for (size_t i = 0; i < name.size(); i++)
   	name[i] = (char)tolower((unsigned char)name[i]);
			if (!name.empty() && !path.empty())
				_wavIndex[name].push_back(path);
		}
		p = (lineEnd < end) ? lineEnd + 1 : end;
	}
}

const Sound::WavCandidates *Sound::wavCandidates(const std::string &name) const {
	loadWavIndex();
	// The names of the index are in the lower case, and the game asks for
	// its names in the case it likes.
	const std::string key = lowerCase(name);
	std::map<std::string, WavCandidates>::const_iterator it = _wavIndex.find(key);
	return it == _wavIndex.end() ? nullptr : &it->second;
}

const Sound::WavCandidates *Sound::wavCandidatesOf(const std::string &name) const {
	// The game names a sound with the extension it has in the game and
	// without it: "019A0.00" is a spoken line of the talk file 00, and the
	// same name is in several talk files.  The name with the extension
	// comes first, so the talk file of the line is known.
	std::string base = name;
	const size_t slash = base.find_last_of("/\\");
	if (slash != std::string::npos)
		base = base.substr(slash + 1);

	const WavCandidates *candidates = wavCandidates(base);
	if (candidates && !candidates->empty()) {
		fprintf(stderr, "VOICE: the name %s -> %d candidates of the index\n",
		        base.c_str(), (int)candidates->size());
		return candidates;
	}

	// The extension of the name of a file of the original game is cut off
	// only when it is one of the extensions of the game: the number of
	// the talk file at the end of the name of a spoken line is a part of
	// the name, and the stem of such a name is another sound ("000C0" is
	// a voice of the intro, "000C0.01" is not it).
	const size_t dot = base.find_last_of('.');
	if (dot != std::string::npos && dot > 0) {
		const std::string ext = base.substr(dot);
		for (int i = 0; _supportedCodecs[i].fileext; ++i) {
			const char *codec = _supportedCodecs[i].fileext;
			if (codec && *codec && equalsIgnoreCase(ext, codec)) {
				const WavCandidates *stripped = wavCandidates(base.substr(0, dot));
				fprintf(stderr, "VOICE: the name %s -> the extension %s is cut off -> %d candidates of the index\n",
				        base.c_str(), ext.c_str(), stripped ? (int)stripped->size() : 0);
				return stripped;
			}
		}
	}

	fprintf(stderr, "VOICE: the name %s -> NO candidates of the index\n", base.c_str());
	return nullptr;
}

std::string Sound::wavLanguageDir() const {
	if (!_vm)
		return std::string();

	return languageDir(_vm->gameFlags().lang);
}

lol::Path Sound::wavFileOf(const std::string &name, bool isSfx) const {
	// The game gives the name of a sound in two shapes: the name alone
	// ("CROWCAW") and the name in its container ("ENG/INTROVOC.PAK/GALUPRD1"),
	// with the extension ("GALUPRD1.VOC").  The index of the pack knows the
	// name alone, and the container tells which of the candidates of a name
	// the game means.
	std::string base = name;
	std::string container;
	const size_t slash = base.find_last_of("/\\");
	if (slash != std::string::npos) {
		const std::string dir = base.substr(0, slash);
		const size_t prev = dir.find_last_of("/\\");
		container = (prev == std::string::npos) ? dir : dir.substr(prev + 1);
		base = base.substr(slash + 1);
	}

	const WavCandidates *candidates = wavCandidatesOf(base);
	if (!candidates || candidates->empty())
		return lol::Path();

	const lol::Path root = lol::Path(lol::Settings::getPath("path"))
	                        .join("game").join("audio").join("wav");
	const std::string prefix = isSfx ? "sfx/" : "voice/";
	const std::string language = wavLanguageDir();

	// The pack keeps the voices of every language apart, and the names of
	// the files of the languages are the same: the language of the game
	// tells which of the candidates is the one the game means.
	std::string best;
	int bestScore = -1;
	for (const std::string &candidate : *candidates) {
		if (candidate.compare(0, prefix.size(), prefix) != 0)
			continue;

		int score = 0;
		if (!language.empty() && candidateHasLanguage(candidate, prefix, language))
			score += 2;

		if (!container.empty()) {
			// the container of the game decides between the candidates
			const size_t dirEnd = candidate.find_last_of('/');
			const std::string dir = (dirEnd == std::string::npos) ? candidate : candidate.substr(0, dirEnd);
			if (dir.size() >= container.size() &&
			    equalsIgnoreCase(dir.substr(dir.size() - container.size()), container))
				score += 1;
		}

		if (score > bestScore) {
			bestScore = score;
			best = candidate;
		}
	}

	// The name is only in the other part of the pack: take it anyway.
	if (best.empty())
		best = (*candidates)[0];

	fprintf(stderr, "VOICE: the name %s -> the path %s\n", base.c_str(), best.c_str());
	return root.join(lol::Path(best.c_str()));
}

bool Sound::isVoicePresent(const char *file) const {
	// The pack of the port holds the sound under the name of the game.
	if (file && wavCandidatesOf(file))
		return true;

	lol::String filename;

	for (int i = 0; _supportedCodecs[i].fileext; ++i) {
		filename = file;
		filename += _supportedCodecs[i].fileext;

		if (_vm->resource()->exists(filename.c_str()))
			return true;
	}

	return false;
}

int32 Sound::voicePlay(const char *file, lol::SoundHandle *handle, uint8 volume, uint8 priority, bool isSfx) {
	lol::AudioBuffer *audioStream = getVoiceStream(file, isSfx);

	if (!audioStream) {
		return 0;
	}

	int playTime = audioStream->getLength().msecs();
	playVoiceStream(audioStream, handle, volume, priority, isSfx);
	return playTime;
}

lol::AudioBuffer *Sound::getVoiceStream(const char *file) const {
	return getVoiceStream(file, false);
}

lol::AudioBuffer *Sound::getVoiceStream(const char *file, bool isSfx) const {
	// The sounds of the game come from the content pack: it holds a WAV
	// file for every name of the game.
	const lol::Path wav = wavFileOf(file ? file : "", isSfx);
	if (!wav.empty()) {
		lol::ReadStream *stream = new lol::FileReadStream(wav);
		lol::AudioBuffer *buffer = lol::makeWAVStream(stream);
		delete stream;
		if (buffer)
			return buffer;
		fprintf(stderr, "VOICE: the file %s could not be read as a WAV\n", wav.c_str());
	} else {
		fprintf(stderr, "VOICE: the name %s has no file of the pack\n", file ? file : "");
	}

	lol::Path filename;

	lol::AudioBuffer *audioStream = nullptr;
	for (int i = 0; _supportedCodecs[i].fileext; ++i) {
		filename = file;
		filename.appendNameInPlace(_supportedCodecs[i].fileext);

		lol::ReadStream *stream = _vm->resource()->createReadStream(filename);
		if (!stream)
			continue;

		audioStream = _supportedCodecs[i].streamFunc(stream, DisposeAfterUse::YES);
		break;
	}

	if (!audioStream) {
		warning("Couldn't load sound file '%s'", file);
		return nullptr;
	} else {
		return audioStream;
	}
}

bool Sound::playVoiceStream(lol::AudioBuffer *stream, lol::SoundHandle *handle, uint8 volume, uint8 priority, bool isSfx) {
	int h = 0;
	while (h < kNumChannelHandles && _mixer->isSoundHandleActive(_soundChannels[h].handle))
		++h;

	if (h >= kNumChannelHandles) {
		h = 0;
		while (h < kNumChannelHandles && _soundChannels[h].priority > priority)
			++h;
		if (h < kNumChannelHandles)
			voiceStop(&_soundChannels[h].handle);
	}

	if (h >= kNumChannelHandles) {
		// When we run out of handles we need to destroy the stream object,
		// this is to avoid memory leaks in some scenes where too many sfx
		// are started.
		// See bug #5886 "LOL-CD: Memory leak in caves level 3".
		delete stream;
		return false;
	}

	_mixer->playStream(isSfx ? lol::AudioMixer::kSFXSoundType : lol::AudioMixer::kSpeechSoundType, &_soundChannels[h].handle, stream, -1, volume);
	_soundChannels[h].priority = priority;
	if (handle)
		*handle = _soundChannels[h].handle;

	return true;
}

void Sound::voiceStop(const lol::SoundHandle *handle) {
	if (!handle) {
		for (int h = 0; h < kNumChannelHandles; ++h) {
			if (_mixer->isSoundHandleActive(_soundChannels[h].handle))
				_mixer->stopHandle(_soundChannels[h].handle);
		}
	} else {
		_mixer->stopHandle(*handle);
	}
}

bool Sound::voiceIsPlaying(const lol::SoundHandle *handle) const {
	if (!handle) {
		for (int h = 0; h < kNumChannelHandles; ++h) {
			if (_mixer->isSoundHandleActive(_soundChannels[h].handle))
				return true;
		}
	} else {
		return _mixer->isSoundHandleActive(*handle);
	}

	return false;
}

bool Sound::allVoiceChannelsPlaying() const {
	for (int i = 0; i < kNumChannelHandles; ++i)
		if (!_mixer->isSoundHandleActive(_soundChannels[i].handle))
			return false;
	return true;
}

#pragma mark -

MixedSoundDriver::MixedSoundDriver(KyraEngine_v1 *vm, lol::AudioMixer *mixer, Sound *music, Sound *sfx)
	: Sound(vm, mixer), _music(music), _sfx(sfx) {
}

MixedSoundDriver::~MixedSoundDriver() {
	delete _music;
	delete _sfx;
}

Sound::kType MixedSoundDriver::getMusicType() const {
	return _music->getMusicType();
}

Sound::kType MixedSoundDriver::getSfxType() const {
	return _sfx->getSfxType();
}

bool MixedSoundDriver::init() {
	return (_music->init() && _sfx->init());
}

void MixedSoundDriver::process() {
	_music->process();
	_sfx->process();
}

void MixedSoundDriver::updateVolumeSettings() {
	_music->updateVolumeSettings();
	_sfx->updateVolumeSettings();
}

void MixedSoundDriver::initAudioResourceInfo(int set, void *info) {
	_music->initAudioResourceInfo(set, info);
	_sfx->initAudioResourceInfo(set, info);
}

void MixedSoundDriver::selectAudioResourceSet(int set) {
	_music->selectAudioResourceSet(set);
	_sfx->selectAudioResourceSet(set);
}

bool MixedSoundDriver::hasSoundFile(uint file) const {
	return _music->hasSoundFile(file) && _sfx->hasSoundFile(file);
}

void MixedSoundDriver::loadSoundFile(uint file) {
	_music->loadSoundFile(file);
	_sfx->loadSoundFile(file);
}

void MixedSoundDriver::loadSoundFile(const lol::Path &file) {
	_music->loadSoundFile(file);
	_sfx->loadSoundFile(file);
}

void MixedSoundDriver::loadSfxFile(const lol::Path &file) {
	_sfx->loadSoundFile(file);
}

void MixedSoundDriver::playTrack(uint8 track) {
	_music->playTrack(track);
}

void MixedSoundDriver::haltTrack() {
	_music->haltTrack();
}

bool MixedSoundDriver::isPlaying() const {
	return _music->isPlaying() || _sfx->isPlaying();
}

void MixedSoundDriver::playSoundEffect(uint16 track, uint8 volume) {
	_sfx->playSoundEffect(track, volume);
}

void MixedSoundDriver::stopAllSoundEffects() {
	_sfx->stopAllSoundEffects();
}

void MixedSoundDriver::beginFadeOut() {
	_music->beginFadeOut();
}

void MixedSoundDriver::pause(bool paused) {
	_music->pause(paused);
	_sfx->pause(paused);
}

#pragma mark -

void KyraEngine_v1::snd_playTheme(int file, int track) {
	if (_curMusicTheme == file)
		return;

	_curSfxFile = _curMusicTheme = file;
	_sound->loadSoundFile(_curMusicTheme);

	// Kyrandia 2 uses a special file for
	// MIDI sound effects, so we load
	// this here
	if (_flags.gameID == lol::kGameKyra2)
		_sound->loadSfxFile("K2SFX");

	if (track != -1)
		_sound->playTrack(track);
}

void KyraEngine_v1::snd_playSoundEffect(int track, int volume) {
	_sound->playSoundEffect(track, volume);
}

void KyraEngine_v1::snd_playWanderScoreViaMap(int command, int restart) {
	if (restart)
		_lastMusicCommand = -1;

	// no track mapping given
	// so don't do anything here
	if (!_trackMap || !_trackMapSize)
		return;

	if (_flags.platform == lol::kPlatformDos) {
		assert(command * 2 + 1 < _trackMapSize);
		if (_curMusicTheme != _trackMap[command * 2]) {
			if (_trackMap[command * 2] != -1 && _trackMap[command * 2] != -2)
				snd_playTheme(_trackMap[command * 2], -1);
		}

		if (command != 1) {
			if (_lastMusicCommand != command) {
				_sound->haltTrack();
				_sound->playTrack(_trackMap[command * 2 + 1]);
			}
		} else {
			_sound->beginFadeOut();
		}

	} else if (_flags.platform == lol::kPlatformFMTowns || _flags.platform == lol::kPlatformPC98) {
		if (command == -1) {
			_sound->haltTrack();
		} else {
			assert(command * 2 + 1 < _trackMapSize);
			if (_trackMap[command * 2] != -2 && command != _lastMusicCommand) {
				_sound->haltTrack();
				_sound->playTrack(command);
			}
		}
	} else if (_flags.platform == lol::kPlatformMacintosh || _flags.platform == lol::kPlatformAmiga) {
		if (_curMusicTheme != 1)
			snd_playTheme(1, -1);

		assert(command < _trackMapSize);
		if (_lastMusicCommand == -1 || _trackMap[_lastMusicCommand] != _trackMap[command])
			_sound->playTrack(_trackMap[command]);
	}

	_lastMusicCommand = command;
}

void KyraEngine_v1::snd_stopVoice() {
	_sound->voiceStop(&_speechHandle);
}

bool KyraEngine_v1::snd_voiceIsPlaying() {
	return _sound->voiceIsPlaying(&_speechHandle);
}

// static res

namespace {

// A simple wrapper to create VOC streams the way like creating MP3, OGG/Vorbis and FLAC streams.
// Possible TODO: Think of making this complete and moving it to sound/voc.cpp ?
lol::AudioBuffer *makeVOCStream(lol::ReadStream *stream, DisposeAfterUse::Flag disposeAfterUse) {
	lol::AudioBuffer *as = lol::makeVOCStream(stream);
	return as;
}

} // end of anonymous namespace

const Sound::SpeechCodecs Sound::_supportedCodecs[] = {
	{ ".VOC", makeVOCStream },
	{ "", makeVOCStream },

#ifdef USE_MAD
	{ ".VO3", lol::makeMP3Stream },
	{ ".MP3", lol::makeMP3Stream },
#endif // USE_MAD

#ifdef USE_VORBIS
	{ ".VOG", lol::makeVorbisStream },
	{ ".OGG", lol::makeVorbisStream },
#endif // USE_VORBIS

#ifdef USE_FLAC
	{ ".VOF", lol::makeFLACStream },
	{ ".FLA", lol::makeFLACStream },
#endif // USE_FLAC

	{ nullptr, nullptr }
};

} // End of namespace Kyra
