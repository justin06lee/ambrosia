#pragma once

#include <QMargins>
#include <QtGlobal>

class KWindowShadow;
class QQuickWindow;

KWindowShadow *makeShadow(QQuickWindow *window, int radius, qreal dpr);

namespace MessagesShadow {
QMargins margins();
void install(QQuickWindow *window, int radius);
}
