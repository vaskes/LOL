
#include "lol_progress_linux.h"
#include <cstdio>
using namespace lol;
int main() {
    ProgressTracker t;
    const char *lines[] = {
        "LoLEngine::olol_drawScene(0x55f0e1c2d4c0) (3)",
        "LoLEngine::olol_setGameFlag(0x55f0e1c2d4c0) (12, 1)",
        "LoLEngine::olol_setGameFlag(0x55f0e1c2d4c0) (14, 0)",
        "LoLEngine::olol_giveItem(0x55f0e1c2d4c0) (1004, 2, 3)",
        "LoLEngine::olol_loadLevelGraphics(0x55f0e1c2d4c0) (GLASTON.WSA, 1, 2, -1, -1, 0)",
        "LoLEngine::olol_loadNewLevel(0x55f0e1c2d4c0) (2, 1, 0)",
        "TIMInterpreter::cmd_wsaDisplayFrame(0x55f0e1c2d4c0)"
    };
    for (unsigned i = 0; i < sizeof(lines)/sizeof(lines[0]); ++i)
        t.onGameLine(lines[i], 100 + i, 200 + i);
    printf("%s", t.journal().c_str());
    return 0;
}
