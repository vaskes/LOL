/*
 * port shim: standalone port file, not part of upstream ScummVM.
 *
 * Engine-data registration - see engine_data.h for the rationale.
 */

#include "port/engine_data.h"

#include "common/archive.h"
#include "common/config-manager.h"
#include "common/fs.h"
#include "common/path.h"
#include "common/util.h"

#include <cstdio>
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
// R013: the wide module path is converted with WideCharToMultiByte; the
// declaration (stringapiset.h) and CP_UTF8 (winnls.h) are kept out of
// windows.h by WIN32_LEAN_AND_MEAN and by common/scummsys.h, which defines
// NONLS under WIN32 and winnls.h wraps its content in #ifndef NONLS (the
// _WINNLS_ guard is set even then, so NONLS must go before the first
// windows.h). Re-allow NLS around the two includes, then restore NONLS.
#ifdef NONLS
#undef NONLS
#define C020_NONLS_RESTORE
#endif
#include <windows.h>
#include <stringapiset.h>
#ifdef C020_NONLS_RESTORE
#define NONLS
#undef C020_NONLS_RESTORE
#endif
#else
#include <unistd.h>
#endif

namespace {

/**
 * Remember a directory in the configuration manager.
 *
 * Upstream's ADD_DEFAULT_PATH macro (base/commandLine.cpp:2366) does the same:
 * it only stores the path when the directory actually exists and is readable.
 */
bool storeSearchPath(const char *key, const Common::Path &directory) {
	Common::FSNode node(directory);
	if (!node.exists() || !node.isDirectory() || !node.isReadable()) {
		printf("lolport: engine-data directory '%s' not found or not readable\n",
		       directory.toString().c_str());
		return false;
	}

	ConfMan.setPath(key, directory, Common::ConfigManager::kSessionDomain);
	return true;
}

/** True when the directory looks like the port root (it holds the engine data). */
bool looksLikePortRoot(const Common::Path &candidate) {
	Common::FSNode node(candidate);
	return node.exists() && node.isDirectory();
}

} // end of anonymous namespace

Common::Path portFindRoot(const Common::Path &repoRoot) {
	// The port lives next to the extracted tree, i.e. <repo>/port.
	Common::Path candidate = repoRoot.join("port");
	if (looksLikePortRoot(candidate))
		return candidate;

	// Fall back to the location of the running binary: <port>/build/bin/lolport
	// -> <port>. This keeps the port usable when it is invoked from anywhere.
#ifdef _WIN32
	// R013: the wide form. The ANSI one (GetModuleFileNameA) converts a
	// non-ASCII exe path through the active ANSI code page - unmappable
	// characters become '?' - which would break this root fallback; the
	// wide path is converted to UTF-8, the encoding Common::Path carries.
	// For an ASCII path (the kit) the result is the ANSI form's one.
	WCHAR wbuf[4096];
	const DWORD wlen = GetModuleFileNameW(nullptr, wbuf, sizeof(wbuf) / sizeof(wbuf[0]) - 1);
	if (wlen > 0) {
		wbuf[wlen] = L'\0';
		char buf[4096 * 3 + 4];
		const int blen = WideCharToMultiByte(CP_UTF8, 0, wbuf, (int)wlen, buf, sizeof(buf) - 1, nullptr, nullptr);
		if (blen > 0) {
			buf[blen] = '\0';
			Common::Path exePath(buf);
			// build/bin/lolport.exe -> build/bin -> build -> <port>
			for (int i = 0; i < 3; ++i)
				exePath = exePath.getParent();
			if (looksLikePortRoot(exePath))
				return exePath;
		}
	}
#else
	char buf[4096];
	ssize_t len = readlink("/proc/self/exe", buf, sizeof(buf) - 1);
	if (len > 0) {
		buf[len] = '\0';
		Common::Path exePath(buf);
		// build/bin/lolport -> build/bin -> build -> <port>
		for (int i = 0; i < 3; ++i)
			exePath = exePath.getParent();
		if (looksLikePortRoot(exePath))
			return exePath;
	}
#endif

	return Common::Path();
}

void portSetupEngineData(const Common::Path &portRoot) {
	if (portRoot.empty()) {
		printf("lolport: could not locate the port directory holding engine-data\n");
		return;
	}

	// Extrapath: engine data files (KYRA.DAT and friends). Upstream default is
	// "dists/engine-data/", the port keeps its copy in "data/".
	const Common::Path extrapath = portRoot.join("data");
	if (storeSearchPath("extrapath", extrapath)) {
		// Only the extrapath goes into the search manager (base/main.cpp:280-291).
		// The Kyra engine queries the search manager for game files, so the theme
		// directory below deliberately stays out of it.
		SearchMan.addDirectory(Common::FSNode(extrapath));
		printf("lolport: engine-data extrapath set to '%s'\n", extrapath.toString().c_str());
	}

	// Themepath: GUI themes plus translations.dat and gui-icons.dat. Upstream
	// default is "gui/themes/"; the port tree keeps them next to the GUI code.
	const Common::Path themepath = portRoot.join("src").join("gui").join("themes");
	if (storeSearchPath("themepath", themepath))
		printf("lolport: engine-data themepath set to '%s'\n", themepath.toString().c_str());
}
