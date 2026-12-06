/*
 * port shim: standalone port file, not part of upstream ScummVM.
 *
 * Engine-data registration.
 *
 * Upstream ScummVM ships a set of engine data files that are not part of any
 * game: dists/engine-data/*.dat (KYRA.DAT and friends) and gui/themes/*.dat
 * (translations.dat, gui-icons.dat). The Kyra engine needs KYRA.DAT
 * (StaticResource::staticDataFilename()), the GUI needs the two theme files.
 *
 * Upstream wires this up with two configuration keys:
 *
 *   base/commandLine.cpp:2369   ADD_DEFAULT_PATH("themepath", "gui/themes/")
 *   base/commandLine.cpp:2370   ADD_DEFAULT_PATH("extrapath", "dists/engine-data/")
 *
 * and only the extrapath is added to the search manager
 * (base/main.cpp:280-291):
 *
 *     // Add extrapath (if any) to the directory search list
 *     if (ConfMan.hasKey("extrapath")) {
 *         dir = Common::FSNode(ConfMan.getPath("extrapath"));
 *         SearchMan.addDirectory(dir);
 *     }
 *
 * The themepath is not in the search manager - the GUI reads it directly from
 * the configuration manager. That distinction matters here: the search manager
 * is also what the Kyra engine queries for game files, so the theme directory
 * must not be visible to it.
 *
 * The port keeps the same layout:
 *
 *     port/data/          -> extrapath  (engine data, e.g. KYRA.DAT)
 *     port/src/gui/themes -> themepath  (GUI themes, translations.dat, gui-icons.dat)
 *
 * Nothing here opens or assembles a game container: the engine data files are
 * ScummVM's own blobs, read from disk as plain files.
 */

#ifndef PORT_ENGINE_DATA_H
#define PORT_ENGINE_DATA_H

#include "common/path.h"

/**
 * Locate the port's own root directory (the one holding data/ and src/).
 *
 * @param repoRoot  the directory the port was told to run with (--path)
 * @return the port root, or an empty path when it cannot be found
 */
Common::Path portFindRoot(const Common::Path &repoRoot);

/**
 * Register the engine-data and theme directories.
 *
 * @param portRoot  the port's own root directory
 */
void portSetupEngineData(const Common::Path &portRoot);

#endif
