#pragma once

#include <algorithm>
#include <cmath>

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
}
