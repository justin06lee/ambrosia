#pragma once

#include <algorithm>
#include <cmath>
#include <string>
#include <string_view>

namespace ambrosia::access
{
// kaccessrc [Mouse] MKDelay: 100 ms (Short, slider 0.0) .. 1000 ms (Long, slider 1.0);
// KDE default is 160 ms.
inline int mouseKeysDelayToMs(double slider)
{
    const double v = std::isfinite(slider) ? std::clamp(slider, 0.0, 1.0) : 0.0667;
    return std::clamp(int(std::lround(100.0 + v * 900.0)), 100, 1000);
}

inline double mouseKeysMsToDelay(int ms)
{
    return std::clamp((double(ms) - 100.0) / 900.0, 0.0, 1.0);
}

// kaccessrc [Mouse] MKMaxSpeed: 5 px/step (Slow, slider 0.0) .. 100 px/step (Fast, slider 1.0);
// KDE default is 30.
inline int mouseKeysSpeedToSteps(double slider)
{
    const double v = std::isfinite(slider) ? std::clamp(slider, 0.0, 1.0) : 0.2632;
    return std::clamp(int(std::lround(5.0 + v * 95.0)), 5, 100);
}

inline double mouseKeysStepsToSpeed(int steps)
{
    return std::clamp((double(steps) - 5.0) / 95.0, 0.0, 1.0);
}

// Mirrors KWin src/utils/keys.h stringToKeyboardModifiers() used by
// src/plugins/zoom/zoom.cpp on [Effect-zoom] PointerAxisGestureModifiers.
// Empty string clears m_zoomInAxisAction / m_zoomOutAxisAction (disabling
// scroll-wheel zoom while keeping keyboard zoom intact).
inline bool hasScrollZoomModifier(std::string_view raw)
{
    size_t pos = 0;
    while (pos < raw.size()) {
        size_t plus = raw.find('+', pos);
        if (plus == std::string_view::npos)
            plus = raw.size();
        std::string_view part = raw.substr(pos, plus - pos);
        while (!part.empty() && (part.front() == ' ' || part.front() == '\t'))
            part.remove_prefix(1);
        while (!part.empty() && (part.back() == ' ' || part.back() == '\t'))
            part.remove_suffix(1);
        if (part == "Meta" || part == "Ctrl" || part == "Control" || part == "Alt" || part == "Shift")
            return true;
        pos = plus + 1;
    }
    return false;
}

inline std::string kwinModifierToChoice(std::string_view raw)
{
    bool hasAlt = false;
    bool hasMeta = false;
    bool hasCtrl = false;
    size_t pos = 0;
    while (pos < raw.size()) {
        size_t plus = raw.find('+', pos);
        if (plus == std::string_view::npos)
            plus = raw.size();
        std::string_view part = raw.substr(pos, plus - pos);
        while (!part.empty() && (part.front() == ' ' || part.front() == '\t'))
            part.remove_prefix(1);
        while (!part.empty() && (part.back() == ' ' || part.back() == '\t'))
            part.remove_suffix(1);
        if (part == "Alt")
            hasAlt = true;
        else if (part == "Meta")
            hasMeta = true;
        else if (part == "Control" || part == "Ctrl")
            hasCtrl = true;
        pos = plus + 1;
    }
    if (hasAlt && !hasCtrl)
        return "option";
    if (hasMeta && !hasCtrl)
        return "command";
    return "control";
}

inline std::string choiceToKwinModifier(std::string_view choice)
{
    if (choice == "option")
        return "Alt";
    if (choice == "command")
        return "Meta";
    return "Control";
}

// Verified against upstream KWin 6 (src/plugins/zoom/zoom.kcfg, zoom.cpp:442,
// shaders/upscaler.frag:9-12):
// - [Effect-zoom] UsePatternUpscaler (Bool, default true) enables KWin's xBRZ
//   smooth pattern upscaler (smoothstep edge reconstruction); false falls back
//   to plain bilinear MapTexture.
// - Legacy PixelGridEnabled is no longer in zoom.kcfg (replaced by PixelGridZoom)
//   and is deleted when writing UsePatternUpscaler.
inline bool resolveZoomSmoothImages(bool hasUsePatternUpscaler, bool usePatternUpscaler, bool legacyPixelGridEnabled)
{
    if (hasUsePatternUpscaler)
        return usePatternUpscaler;
    return !legacyPixelGridEnabled;
}
}
