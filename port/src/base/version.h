/*
 * port shim (era form): standalone port file.
 */
#ifndef BASE_VERSION_H
#define BASE_VERSION_H
#include "common/str.h"
extern const Common::String gScummVMFeatures;
extern const Common::String gScummVMFullVersion;
extern const char gScummVMVersion[];  // port shim (era form): compact version surface
extern const char gScummVMBuildDate[];
extern const char gScummVMCompiler[];
#define SCUMMVM_VERSION "port-1.0.0"
#define VERSION_NUMBER 0x010000
#endif
