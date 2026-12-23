// Performs the user's configured System Settings -> Desktop & Dock ->
// "Window title bar double-click action" (~/.config/kwinrc [Windows]
// TitlebarDoubleClickCommand: "Maximize", "Minimize", or "Nothing")
// on frameless native Qt Quick windows.
#pragma once

#include <QDir>
#include <QProcess>
#include <QSettings>
#include <QStandardPaths>
#include <QString>
#include <QWindow>

inline void kitOfferWindowMenu(int localX, int localY)
{
    QProcess::startDetached(QStringLiteral("/usr/bin/ambrosia"),
                            {QStringLiteral("window-menu-local"), QString::number(localX), QString::number(localY)});
}

inline void kitTitleBarDoubleClick(QWindow *window, bool zoomable = true)
{
    if (!window || window->visibility() == QWindow::FullScreen)
        return;
    QString cmd = QStringLiteral("Maximize");
    QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        cfg = QDir::homePath() + QStringLiteral("/.config");
    if (!cfg.isEmpty()) {
        QSettings ini(cfg + QStringLiteral("/kwinrc"), QSettings::IniFormat);
        ini.beginGroup(QStringLiteral("Windows"));
        cmd = ini.value(QStringLiteral("TitlebarDoubleClickCommand"), cmd).toString();
        ini.endGroup();
    }
    if (cmd == QStringLiteral("Nothing"))
        return;
    if (cmd == QStringLiteral("Minimize")) {
        window->showMinimized();
        return;
    }
    if (!zoomable)
        return;
    if (window->visibility() == QWindow::Maximized)
        window->showNormal();
    else
        window->showMaximized();
}
