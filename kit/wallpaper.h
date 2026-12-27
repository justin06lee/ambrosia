// Shared macOS "Set Desktop Picture" helper for Ambrosia native apps.
// Atomically updates ~/.config/ambrosia/settings.json (`wallpaper` and
// `wallpaperRecent`, max 12 entries), which the shell's Settings singleton
// watches and applies live.
#pragma once

#include <QCryptographicHash>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSaveFile>
#include <QSet>
#include <QStandardPaths>
#include <QString>
#include <QUrl>

inline QString kitWallpaperConfigDir()
{
    QString cfgDir = qEnvironmentVariable("XDG_CONFIG_HOME").trimmed();
    if (cfgDir.isEmpty())
        cfgDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgDir.isEmpty())
        cfgDir = QDir::homePath() + QStringLiteral("/.config");
    return cfgDir;
}

inline QString kitManagedWallpapersDir()
{
    QString dataDir = qEnvironmentVariable("XDG_DATA_HOME").trimmed();
    if (dataDir.isEmpty())
        dataDir = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (dataDir.isEmpty())
        dataDir = QDir::homePath() + QStringLiteral("/.local/share");
    return dataDir + QStringLiteral("/ambrosia/wallpapers");
}

inline bool kitSetDesktopPicture(const QString &filePath, bool persistCopy = false)
{
    const QFileInfo info(filePath);
    if (filePath.isEmpty() || !info.exists() || !info.isFile())
        return false;
    const QString canonical = info.canonicalFilePath();
    QString path = canonical.isEmpty() ? info.absoluteFilePath() : canonical;

    const QString cfgDir = kitWallpaperConfigDir();
    const QString settingsPath = cfgDir + QStringLiteral("/ambrosia/settings.json");
    if (!QDir().mkpath(QFileInfo(settingsPath).path()))
        return false;

    QJsonObject obj;
    const QFileInfo settingsInfo(settingsPath);
    if (settingsInfo.exists()) {
        if (!settingsInfo.isFile())
            return false;
        QFile in(settingsPath);
        if (!in.open(QIODevice::ReadOnly) || in.size() > (8 << 20))
            return false;
        const qint64 expectedSize = in.size();
        const QByteArray raw = in.read(8 << 20);
        if (in.error() != QFileDevice::NoError || raw.size() != expectedSize)
            return false;
        if (!raw.trimmed().isEmpty()) {
            QJsonParseError err;
            const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
            if (err.error != QJsonParseError::NoError || !doc.isObject())
                return false;
            obj = doc.object();
        }
    }

    QString createdCopyPath;
    if (persistCopy) {
        constexpr qint64 kMaxWallpaperBytes = 256LL << 20;
        QFile src(path);
        if (!src.open(QIODevice::ReadOnly) || src.size() <= 0 || src.size() > kMaxWallpaperBytes)
            return false;
        QCryptographicHash hasher(QCryptographicHash::Sha256);
        qint64 totalHashed = 0;
        while (!src.atEnd()) {
            const QByteArray chunk = src.read(65536);
            if (chunk.isEmpty()) {
                if (src.error() != QFileDevice::NoError)
                    return false;
                break;
            }
            totalHashed += chunk.size();
            if (totalHashed > kMaxWallpaperBytes)
                return false;
            hasher.addData(chunk);
        }
        if (src.error() != QFileDevice::NoError || totalHashed != src.size())
            return false;
        const QString hex = QString::fromLatin1(hasher.result().toHex().left(24));
        QString ext = info.suffix().toLower();
        if (ext != QLatin1String("png") && ext != QLatin1String("jpg")
            && ext != QLatin1String("jpeg") && ext != QLatin1String("webp")
            && ext != QLatin1String("heic") && ext != QLatin1String("tiff")) {
            ext = QStringLiteral("png");
        }
        const QString wpDir = kitManagedWallpapersDir();
        if (!QDir().mkpath(wpDir))
            return false;
        const QString destPath = wpDir + QStringLiteral("/edited-") + hex + QLatin1Char('.') + ext;
        const bool existedBefore = QFileInfo::exists(destPath);
        if (!existedBefore || QFileInfo(destPath).size() != totalHashed) {
            if (!src.seek(0))
                return false;
            QSaveFile copyOut(destPath);
            if (!copyOut.open(QIODevice::WriteOnly))
                return false;
            copyOut.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
            qint64 copied = 0;
            while (!src.atEnd()) {
                const QByteArray chunk = src.read(65536);
                if (chunk.isEmpty())
                    break;
                if (copyOut.write(chunk) != chunk.size()) {
                    copyOut.cancelWriting();
                    return false;
                }
                copied += chunk.size();
            }
            if (src.error() != QFileDevice::NoError || copied != totalHashed || !copyOut.commit()) {
                copyOut.cancelWriting();
                return false;
            }
            if (!existedBefore)
                createdCopyPath = destPath;
        }
        const QString destCanon = QFileInfo(destPath).canonicalFilePath();
        path = destCanon.isEmpty() ? QFileInfo(destPath).absoluteFilePath() : destCanon;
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
    if (!out.open(QIODevice::WriteOnly)) {
        if (!createdCopyPath.isEmpty())
            QFile::remove(createdCopyPath);
        return false;
    }
    const QByteArray payload = QJsonDocument(obj).toJson();
    if (out.write(payload) != payload.size() || !out.commit()) {
        out.cancelWriting();
        if (!createdCopyPath.isEmpty())
            QFile::remove(createdCopyPath);
        return false;
    }

    // Prune managed copies in ~/.local/share/ambrosia/wallpapers/ that are no
    // longer named by `wallpaper` or `wallpaperRecent` so copies never pile up.
    const QDir wpDir(kitManagedWallpapersDir());
    if (wpDir.exists()) {
        QSet<QString> keep;
        auto addKeep = [&keep](const QString &p) {
            if (p.isEmpty())
                return;
            keep.insert(p);
            const QFileInfo fi(p);
            keep.insert(fi.absoluteFilePath());
            const QString c = fi.canonicalFilePath();
            if (!c.isEmpty())
                keep.insert(c);
        };
        addKeep(path);
        for (const QJsonValue &v : recent)
            addKeep(v.toString());
        const QFileInfoList entries = wpDir.entryInfoList(QStringList{QStringLiteral("edited-*")},
                                                          QDir::Files | QDir::NoDotAndDotDot);
        for (const QFileInfo &entry : entries) {
            const QString abs = entry.absoluteFilePath();
            const QString canon = entry.canonicalFilePath();
            if (!keep.contains(abs) && (canon.isEmpty() || !keep.contains(canon)))
                QFile::remove(abs);
        }
    }
    return true;
}

inline bool kitSetDesktopPicture(const QUrl &url)
{
    if (!url.isValid())
        return false;
    return kitSetDesktopPicture(url.isLocalFile() ? url.toLocalFile() : url.toString(), false);
}
