#pragma once

#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDesktopServices>
#include <QFileInfo>
#include <QProcess>
#include <QStandardPaths>
#include <QString>
#include <QStringList>
#include <QUrl>

// Reveal a local file or folder in Ambrosia Files (preferring our running
// org.ambrosia.files D-Bus daemon over org.freedesktop.FileManager1 so another
// file manager like Dolphin never steals Show in Files), with CLI & desktop
// fallbacks.
inline void kitRevealInFiles(const QString &rawPath, bool openFolderIfDir = false)
{
    const QString trimmed = rawPath.trimmed();
    if (trimmed.isEmpty())
        return;
    const QUrl parsed(trimmed);
    const QString local = parsed.isLocalFile()
        ? parsed.toLocalFile()
        : (parsed.scheme().isEmpty() ? trimmed : QString());
    if (local.isEmpty())
        return;

    const QFileInfo fi(local);
    const QString abs = fi.absoluteFilePath();
    if (abs.isEmpty())
        return;

    const bool asFolder = openFolderIfDir && fi.isDir();
    const QString method = asFolder ? QStringLiteral("ShowFolders") : QStringLiteral("ShowItems");
    const QString uri = QUrl::fromLocalFile(abs).toString();
    const QString token = qEnvironmentVariable("XDG_ACTIVATION_TOKEN");

    QDBusConnection bus = QDBusConnection::sessionBus();
    if (bus.isConnected() && bus.interface()
        && bus.interface()->isServiceRegistered(QStringLiteral("org.ambrosia.files"))) {
        QDBusMessage call = QDBusMessage::createMethodCall(
            QStringLiteral("org.ambrosia.files"),
            QStringLiteral("/org/freedesktop/FileManager1"),
            QStringLiteral("org.freedesktop.FileManager1"),
            method);
        call << QStringList{uri} << token;
        bus.asyncCall(call);
        return;
    }

    if (!QStandardPaths::findExecutable(QStringLiteral("ambrosia-files")).isEmpty()) {
        if (asFolder)
            QProcess::startDetached(QStringLiteral("ambrosia-files"), {QStringLiteral("--"), abs});
        else
            QProcess::startDetached(QStringLiteral("ambrosia-files"),
                                    {QStringLiteral("--select"), fi.fileName(), QStringLiteral("--"), fi.absolutePath()});
        return;
    }

    if (bus.isConnected()) {
        QDBusMessage call = QDBusMessage::createMethodCall(
            QStringLiteral("org.freedesktop.FileManager1"),
            QStringLiteral("/org/freedesktop/FileManager1"),
            QStringLiteral("org.freedesktop.FileManager1"),
            method);
        call << QStringList{uri} << token;
        bus.asyncCall(call);
        return;
    }

    QDesktopServices::openUrl(QUrl::fromLocalFile(asFolder ? abs : fi.absolutePath()));
}
