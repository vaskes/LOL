/*
 * lolcore — the audio mixer.
 *
 * The game keeps a set of sound channels and asks the mixer to play a
 * stream on one of them, to stop it, and whether it is still playing.
 *
 * ScummVM's Audio::Mixer is a full mixer: it mixes N channels of 16-bit
 * samples at a sample rate, with per-type volumes and a queue. The game
 * uses five of its operations.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_AUDIO_H
#define LOLCORE_AUDIO_H

#include "host/lol_host.h"
#include "platform/lol_stream.h"
#include "platform/lol_types.h"

#include <memory>
#include <vector>

namespace lol {


/**
 * Decode a Creative Voice File into samples.
 *
 * The game ships its sounds in this format (the .VOC and .ADL members of
 * the tree), so the decoder belongs to the game, not to the host.
 *
 * @param stream  the bytes of the sound file
 * @return the decoded samples, or null when the file is not a VOC
 */
AudioBuffer *makeVOCStream(ReadStream *stream);

/**
 * Read a RIFF/WAVE file into samples.
 *
 * The sounds of the game are converted into this format before the game
 * is run: the runtime does not decode the sounds of 1994 anymore. The
 * rate of the samples is the one of the header of the file.
 *
 * @param stream  the bytes of the sound file
 * @return the samples of the file, or null when it is not a WAV
 */
AudioBuffer *makeWAVStream(ReadStream *stream);

/** The same, for the compressed formats the game does not ship. */
AudioBuffer *makeMP3Stream(ReadStream *stream);
AudioBuffer *makeVorbisStream(ReadStream *stream);
AudioBuffer *makeFLACStream(ReadStream *stream);

} // namespace lol

#endif // LOLCORE_AUDIO_H
