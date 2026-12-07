/*
 * lolcore — the game's view of the platform.
 *
 * The game code was written inside the Kyra namespace, where the framework
 * names were visible unqualified: warning(), error(), TimeDate, and the
 * like. This header puts them back in scope for the game code.
 *
 * It is the only place where the framework's unqualified names are
 * restored, and it restores them by pulling our own types in - there is
 * no framework behind them.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_GAME_COMPAT_H
#define LOLCORE_GAME_COMPAT_H

#include "data/lol_settings.h"
#include "host/lol_host.h"
#include "platform/lol_base_types.h"
#include "platform/lol_container.h"
#include "platform/lol_endian.h"
#include "platform/lol_stream.h"
#include "platform/lol_string.h"
#include "platform/lol_text.h"
#include "platform/lol_types.h"
#include "platform/lol_util.h"

namespace Kyra {

using lol::warning;
using lol::error;

// The debug channels of the game code: a message with a level and a
// channel, and a message with a level.
using lol::debug;
using lol::debugC;

// The standard algorithms the game code calls by name.
using lol::find;
using lol::find_if;
using lol::for_each;
using lol::sort;

using lol::TimeDate;

// The flags that describe the running game, and the way it is rendered.
// The game code names them the way the framework's code did: without a
// qualifier, from inside the engine's own namespace.
using lol::GameFlags;
using lol::GameId;
using lol::PlatformId;
using lol::RenderMode;

} // namespace Kyra

#endif // LOLCORE_GAME_COMPAT_H
