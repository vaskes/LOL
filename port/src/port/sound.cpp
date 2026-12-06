/*
 * port shim: standalone port file, not part of upstream ScummVM.
 */

#define FORBIDDEN_SYMBOL_ALLOW_ALL

#include "port/sound.h"

#include "audio/mixer.h"

PortMixerManager::PortMixerManager() : MixerManager() {
	_outputRate = 22050;
	_callsCounter = 0;
	_samples = 8192;
	while (_samples * 16 > _outputRate * 2)
		_samples >>= 1;
	_samplesBuf = new uint8[_samples * 4];
}

PortMixerManager::~PortMixerManager() {
	delete[] _samplesBuf;
}

void PortMixerManager::init() {
	_mixer = new Audio::MixerImpl(_outputRate, true, _samples);
	assert(_mixer);
	_mixer->setReady(true);
}

void PortMixerManager::suspendAudio() {
	_audioSuspended = true;
}

int PortMixerManager::resumeAudio() {
	if (!_audioSuspended)
		return -2;
	_audioSuspended = false;
	return 0;
}

void PortMixerManager::updateVirtual(uint32 millis) {
	if (_audioSuspended || !millis)
		return;
	assert(_mixer);
	uint32 samples = (uint32)((uint64)millis * _outputRate / 1000);
	while (samples) {
		uint32 chunk = samples > _samples ? _samples : samples;
		_mixer->mixCallback(_samplesBuf, chunk);
		samples -= chunk;
	}
}

void PortMixerManager::update(uint8 callbackPeriod) {
	if (_audioSuspended)
		return;
	_callsCounter++;
	if ((_callsCounter % callbackPeriod) == 0) {
		assert(_mixer);
		_mixer->mixCallback(_samplesBuf, _samples);
	}
}
