/*
 * port shim: standalone port file, not part of upstream ScummVM.
 *
 * Headless mixer manager: drives the real MixerImpl with a null output
 * device so the engine's digital+MIDI plumbing runs unchanged; update()
 * pumps mixCallback in realtime, mirroring the reference null mixer.
 */

#ifndef PORT_SOUND_H
#define PORT_SOUND_H

#include "backends/mixer/mixer.h"

class PortMixerManager : public MixerManager {
public:
	PortMixerManager();
	~PortMixerManager() override;

	void init() override;
	void update(uint8 callbackPeriod = 10);

	/**
	 * Mix the audio of the time that passed on the virtual clock.
	 *
	 * On the wall clock the mixer consumes the samples as the time
	 * passes; on the virtual clock the samples that the virtual time has
	 * brought are consumed, so that a sound ends after the same number of
	 * ticks of the game as it does in the game.
	 */
	void updateVirtual(uint32 millis);

	void suspendAudio() override;
	int resumeAudio() override;

	bool isNullDevice() const override { return true; }

private:
	uint32 _outputRate;
	uint32 _callsCounter;
	uint32 _samples;
	uint8 *_samplesBuf;
};

#endif
