/*
 * port shim (era form): compact inert OpenGL surface (no GL in the headless port).
 */
#ifndef GRAPHICS_OPENGL_CONTEXT_H
#define GRAPHICS_OPENGL_CONTEXT_H

#include "common/scummsys.h"

namespace OpenGL {
enum ContextType {
	kContextNone = 0,
};
} // End of namespace OpenGL

namespace Graphics {

struct OpenGLContext {
	int versionMajor;
	int versionMinor;
	int profileMask;
};

class OpenGLManager {
public:
	virtual ~OpenGLManager() {}
};

} // End of namespace Graphics

#endif
