/**
 * The rate of the mixer of the host: what comes out of it?
 *
 * The defect A4 (the report of the operator of 01.12.2026): the mixer of the
 * host played at 22050 Hz, and the music of the pack is at 44100 Hz, so the
 * mixer read every second sample of the music and the band above 11 kHz was
 * folded down into it.  A tone of 15 kHz was heard as 7,05 kHz.
 *
 * This probe plays a tone through the REAL mixer of the host and leaves the
 * dump of the mixer on the disk (the samples that went to the device).  The
 * frequency of the tone in that dump is the frequency that was heard.
 *
 * The rate of the mixer is the rate of the game: the music of the pack goes
 * to the device as it is (44100 Hz), and the voices of 1994 (22050 Hz) are
 * interpolated.  The probe measures both cases:
 *
 *   --src-rate 44100 --freq 15000   the music: at 44100 Hz the tone stays
 *                                    15 kHz, at 22050 Hz it folds to 7050 Hz
 *   --src-rate 22050 --freq 5000    the voice: at 44100 Hz it must stay
 *                                    5 kHz (an interpolation must not double
 *                                    the pitch), at 22050 Hz it is 1:1
 *
 * The rate of the mixer is chosen by the environment (LOL_MIXER_RATE), so the
 * same binary is the control of itself: the same probe, the same tone, the
 * only difference is the rate.
 *
 * The usage:
 *   mixer_tone_probe --dump=PATH [--freq=N] [--src-rate=N] [--msec=N]
 *                    [--value=N]
 */
#include "lol_host_linux.h"

#include <array>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <unistd.h>
#include <vector>

namespace {

/** A buffer of a tone: the frequency of it is known. */
class SineBuffer : public lol::AudioBuffer {
public:
	SineBuffer(double freq, int16_t amplitude, uint32_t rate, uint32_t msec) {
		_count = (uint32_t)((uint64_t)rate * msec / 1000);
		_data.resize((size_t)_count * 2);
		for (uint32_t i = 0; i < _count; ++i) {
			const double phase = 2.0 * M_PI * freq * (double)i / (double)rate;
			const int16_t value = (int16_t)lround((double)amplitude * sin(phase));
			_data[i * 2] = (uint8_t)((uint16_t)value & 0xff);
			_data[i * 2 + 1] = (uint8_t)(((uint16_t)value >> 8) & 0xff);
		}
		_rate = rate;
	}

	const uint8_t *data() const override { return _data.data(); }
	uint32_t read(void *, uint32_t) override { return 0; }
	uint32_t seek(int64_t, int) override { return 0; }
	uint32_t pos() const override { return 0; }
	uint32_t size() const override { return (uint32_t)_data.size(); }
	uint32_t rate() const override { return _rate; }
	uint32_t lengthMsec() const override {
		return (uint32_t)((uint64_t)_count * 1000 / _rate);
	}

private:
	std::vector<uint8_t> _data;
	uint32_t _count = 0;
	uint32_t _rate = 22050;
};

/** The rate of the mixer: the header of the dump says it. */
uint32_t rateOfDump(const std::string &path) {
	FILE *f = fopen(path.c_str(), "rb");
	if (!f)
		return 0;
	uint8_t header[44];
	uint32_t rate = 0;
	if (fread(header, 1, sizeof(header), f) == sizeof(header))
		rate = (uint32_t)header[24] | ((uint32_t)header[25] << 8) |
		       ((uint32_t)header[26] << 16) | ((uint32_t)header[27] << 24);
	fclose(f);
	return rate;
}

} // namespace

int main(int argc, char **argv) {
	double freq = 15000.0;
	uint32_t srcRate = 44100;
	int value = 12000;
	uint32_t msec = 2000;
	std::string dump = "/tmp/mixer_tone_probe.wav";

	for (int i = 1; i < argc; ++i) {
		const std::string arg = argv[i];
		if (arg == "--freq" && i + 1 < argc)
			freq = atof(argv[++i]);
		else if (arg == "--src-rate" && i + 1 < argc)
			srcRate = (uint32_t)atoi(argv[++i]);
		else if (arg == "--value" && i + 1 < argc)
			value = atoi(argv[++i]);
		else if (arg == "--msec" && i + 1 < argc)
			msec = (uint32_t)atoi(argv[++i]);
		else if (arg == "--dump" && i + 1 < argc)
			dump = argv[++i];
		else {
			fprintf(stderr, "unknown argument: %s\n", arg.c_str());
			return 2;
		}
	}

	lol::LinuxMixer mixer;
	mixer.setVolumeForSoundType(lol::AudioMixer::kSFXSoundType, 256);
	mixer.setDumpPath(dump);

	lol::SoundHandle handle;
	SineBuffer *buffer = new SineBuffer(freq, (int16_t)value, srcRate, msec);
	mixer.playStream(lol::AudioMixer::kSFXSoundType, &handle, buffer, -1, 256, 0);
	usleep((useconds_t)msec * 1000 + 400000);
	mixer.stopHandle(handle);
	usleep(400000);

	printf("the tone        : %.0f Hz\n", freq);
	printf("the source rate : %u Hz\n", srcRate);
	printf("the dump        : %s\n", dump.c_str());
	printf("the rate of the mixer : %u Hz\n", rateOfDump(dump));
	return 0;
}
