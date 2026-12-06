/*
 * port shim (era form): compact inert scaler surface (native 320x200, no scaler chain).
 */
#ifndef GRAPHICS_SCALER_H
#define GRAPHICS_SCALER_H

#include "common/str.h"
#include "common/array.h"
#include "common/plugins.h"
#include "base/plugins.h"
#include "graphics/surface.h"
#include "graphics/managed_surface.h"

struct ScalerPluginObject : public Common::PluginObject {
public:
	virtual Common::Array<uint> getFactors() const { return Common::Array<uint>(); }
	virtual ~ScalerPluginObject() {}
	virtual const char *getName() const { return "normal"; }
	virtual uint extraPixels() const { return 0; }
	virtual bool hasFactor(int factor) const { (void)factor; return false; }
	virtual uint getFactor() const { return 1; }
	virtual uint getDefaultFactor() const { return 1; }
	virtual const char *getPrettyName() const { return getName(); }
};

class ScalerManager {
public:
	// port shim (era form): inert — native 320x200, scaler chain stripped.
	const PluginList &getPlugins() const;
	Plugin *findScalerPlugin(const char *name) const { (void)name; return nullptr; }
	uint findScalerPluginIndex(const char *name) const { (void)name; return 0; }
	uint getMaxExtraPixels() const { return 0; }
	static bool isOldGraphicsSetting(const Common::String &gfxMode);
	void updateOldSettings();
	static ScalerManager *instance();
};

inline ScalerManager *ScalerManager::instance() {
	static ScalerManager *sInstance = new ScalerManager();
	return sInstance;
}

#define ScalerMan (*ScalerManager::instance())

// port shim (era form): compact theme thumbnail surface (fixed sizes, no scaler chain).
const int kThumbnailWidth = 80;
const int kThumbnailHeight1 = 60;
const int kThumbnailHeight2 = 120;

// port shim (era form): inert thumbnail capture — fills the surface, no scaler chain.
bool createThumbnailFromScreen(Graphics::Surface *surf);
bool createThumbnail(Graphics::Surface *surf, const uint8 *pixels, int w, int h, const uint8 *palette);
bool createThumbnail(Graphics::Surface *surf, Graphics::ManagedSurface *in);

#endif
