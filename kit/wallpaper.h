// Shared macOS "Set Desktop Picture" helper for Ambrosia native apps.
// Atomically updates ~/.config/ambrosia/settings.json (`wallpaper` and
// `wallpaperRecent`, max 12 entries), which the shell's Settings singleton
// watches and applies live.
#pragma once

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSaveFile>
#include <QStandardPaths>
#include <QString>
#include <QUrl>

inline bool kitSetDesktopPicture(const QString &filePath)
{
    const QFileInfo info(filePath);
    if (filePath.isEmpty() || !info.exists() || !info.isFile())
        return false;
    const QString canonical = info.canonicalFilePath();
    const QString path = canonical.isEmpty() ? info.absoluteFilePath() : canonical;

    QString cfgDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgDir.isEmpty())
        cfgDir = QDir::homePath() + QStringLiteral("/.config");
    const QString settingsPath = cfgDir + QStringLiteral("/ambrosia/settings.json");
    QDir().mkpath(QFileInfo(settingsPath).path());

    QJsonObject obj;
    const QFileInfo settingsInfo(settingsPath);
    if (settingsInfo.exists()) {
        if (!settingsInfo.isFile())
            return false;
        QFile in(settingsPath);
        if (!in.open(QIODevice::ReadOnly) || in.size() > (8 << 20))
            return false;
        const QByteArray raw = in.read(8 << 20);
        if (!raw.trimmed().isEmpty()) {
            QJsonParseError err;
            const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
            if (err.error != QJsonParseError::NoError || !doc.isObject())
                return false;
            obj = doc.object();
        }
    }

    QJsonArray recent;
    recent.append(path);
    const QJsonArray prev = obj.value(QStringLiteral("wallpaperRecent")).toArray();
    for (const QJsonValue &v : prev) {
        const QString s = v.toString();
        if (!s.isEmpty() && s != path && recent.size() < 12)
            recent.append(s);
    }
    obj.insert(QStringLiteral("wallpaper"), path);
    obj.insert(QStringLiteral("wallpaperRecent"), recent);

    QSaveFile out(settingsPath);
    if (!out.open(QIODevice::WriteOnly))
        return false;
    const QByteArray payload = QJsonDocument(obj).toJson();
    if (out.write(payload) != payload.size()) {
        out.cancelWriting();
        return false;
    }
    return out.commit();
}

inline bool kitSetDesktopPicture(const QUrl &url)
{
    if (!url.isValid())
        return false;
    return kitSetDesktopPicture(url.isLocalFile() ? url.toLocalFile() : url.toString());
}
