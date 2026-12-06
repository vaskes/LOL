/*
 * port shim: standalone port file, not part of upstream ScummVM.
 *
 * The headless port never opens the game launcher dialog; only the chain
 * include cascade (options.cpp referencing _launcher->rebuild()) requires a
 * definition, so provide an inert one.
 */

#include "gui/launcher.h"

namespace GUI {

void LauncherDialog::rebuild() {}

} // End of namespace GUI
