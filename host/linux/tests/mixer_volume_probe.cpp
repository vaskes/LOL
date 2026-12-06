/**
 * The law of the volume of the mixer of the host: is the sound heard at the
 * volume of the game?
 *
 * The defect of 21.11.2026 (A2): the interface of the mixer had lost the
 * parameter `id` of the framework, so the call of the game
 * (playStream(type, handle, stream, -1, volume)) put the volume of the sound
 * into the slot of the balance, and the backend ignored it: every sound was
 * heard at the full scale of its category.
 *
 * This probe plays a constant signal through the real mixer of the host and
 * measures what came out of it:
 *
 *   the amplitude of the output = the amplitude of the signal
 *                               * the volume of the category / 256
 *                               * the volume of the sound / 256
 *
 * The signal is a constant, so the peak of the dump is the amplitude.  The
 * dump is the file of the mixer itself (--dump-audio), it holds exactly the
 * samples that went to the device.
 *
 * The control is the same probe against the tree before the fix: there the
 * volume of the sound does not change the amplitude at all.
 *
 * The usage:
 *   mixer_volume_probe --dump=PATH [--value=N] [--category=N] [--volume=N]
 */
#include "lol_host_linux.h"

#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <unistd.h>
#include <vector>

namespace {

/** A buffer of a constant signal: the amplitude of it is known. */
class ConstantBuffer : public lol::AudioBuffer {
public:
	ConstantBuffer(int16_t value, uint32_t rate, uint32_t msec) {
		_count = (uint32_t)((uint64_t)rate * msec / 1000);
		_data.resize((size_t)_count * 2);
		for (uint32_t i = 0; i < _count; ++i) {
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

/** The peak of the dump of the mixer: the amplitude of the signal. */
int peakOfDump(const std::string &path, uint32_t *samples) {
	FILE *f = fopen(path.c_str(), "rb");
	if (!f)
		return -1;
	uint8_t header[44];
	if (fread(header, 1, sizeof(header), f) != sizeof(header)) {
		fclose(f);
		return -1;
	}
	int peak = 0;
	uint32_t count = 0;
	std::array<uint8_t, 2> pair;
	while (fread(pair.data(), 1, 2, f) == 2) {
		const int16_t value = (int16_t)((uint16_t)pair[0] | ((uint16_t)pair[1] << 8));
		const int absolute = value < 0 ? -value : value;
		if (absolute > peak)
			peak = absolute;
		++count;
	}
	fclose(f);
	*samples = count;
	return peak;
}

} // namespace

int main(int argc, char **argv) {
	int value = 10000;
	int category = 256;
	int volume = 256;
	uint32_t msec = 1500;
	std::string dump = "/tmp/mixer_volume_probe.wav";

	for (int i = 1; i < argc; ++i) {
		const std::string arg = argv[i];
		if (arg == "--value" && i + 1 < argc)
			value = atoi(argv[++i]);
		else if (arg == "--category" && i + 1 < argc)
			category = atoi(argv[++i]);
		else if (arg == "--volume" && i + 1 < argc)
			volume = atoi(argv[++i]);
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
	mixer.setVolumeForSoundType(lol::AudioMixer::kSFXSoundType, category);
	mixer.setDumpPath(dump);

	lol::SoundHandle handle;
	ConstantBuffer *buffer = new ConstantBuffer((int16_t)value, 22050, msec);
#ifdef MAVIS_PRE_FIX
	// the interface before the fix of 21.11.2026: the fourth argument is the
	// id of the framework, the fifth is the balance, and the volume of the
	// sound does not exist at all
	mixer.playStream(lol::AudioMixer::kSFXSoundType, &handle, buffer, -1,
	                 (uint8_t)volume);
#else
	mixer.playStream(lol::AudioMixer::kSFXSoundType, &handle, buffer, -1, volume, 0);
#endif
	usleep(400000);
	mixer.stopHandle(handle);
	usleep(400000);

	uint32_t samples = 0;
	const int peak = peakOfDump(dump, &samples);

	printf("the signal      : %d\n", value);
	printf("the category    : %d\n", category);
	printf("the sound       : %d\n", volume);
	printf("the samples     : %u\n", samples);
	// the law with the volume of the sound, and the law without it: the
	// measurement must say which one the mixer follows
	const int expectedWith = (int)((double)value * ((double)category / 256.0) *
	                               ((double)volume / 256.0) + 0.5);
	const int expectedWithout = (int)((double)value * ((double)category / 256.0) + 0.5);
	const char *verdict = "THE LAW IS ANOTHER ONE";
	if (peak == expectedWith)
		verdict = "the volume of the sound is applied";
	else if (peak == expectedWithout)
		verdict = "THE VOLUME OF THE SOUND IS LOST";
	printf("the peak        : %d\n", peak);
	printf("the law with the volume of the sound : %d\n", expectedWith);
	printf("the law without it                    : %d\n", expectedWithout);
	printf("the law         : %s\n", verdict);
	return strcmp(verdict, "THE LAW IS ANOTHER ONE") == 0 ? 1 : 0;
}
