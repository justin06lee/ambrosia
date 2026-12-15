#pragma once

#include <QMargins>

class QQuickWindow;

namespace MessagesShadow {
QMargins margins();
void install(QQuickWindow *window, int radius);
}
