/*
 * port shim (era form): compact plugin object base (static registration chain).
 */
#ifndef COMMON_PLUGINS_H
#define COMMON_PLUGINS_H

#include "common/str.h"

namespace Common {

class PluginObject {
public:
	virtual ~PluginObject() {}
};

} // End of namespace Common

#endif
