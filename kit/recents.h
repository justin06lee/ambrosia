// File ▸ Open Recent: the documents an app last opened or saved, newest
// first, ten of them as a Mac keeps, in
// ~/.local/state/ambrosia/<app>-recents.json ({ "files": [url, ...] }).
// One that is no longer where it was is not listed (and is forgotten at
// the next change).
//
//     opened or saved:   kitNoteRecent("textedit", url);
//     the menu:          kitRecentRows("textedit")  →  [{ url, name }], newest first
//     Clear Menu:        kitClearRecents("textedit");
#pragma once

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSaveFile>
#include <QStandardPaths>
#include <QHash>
#include <QStringList>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>
#include <cmath>

inline QString kitRecentsFile(const QString &app)
{
    if (app.isEmpty() || app.contains(QLatin1Char('/')) || app.contains(QLatin1Char('\\')) || app.contains(QLatin1String("..")) || app.contains(QChar(0)))
        return {};
    QString state = QStandardPaths::writableLocation(QStandardPaths::GenericStateLocation);
    if (state.isEmpty())
        state = QDir::homePath() + QStringLiteral("/.local/state");
    return state + QStringLiteral("/ambrosia/") + app + QStringLiteral("-recents.json");
}

// Read System Settings ▸ Desktop & Dock ▸ Recent documents, applications, and servers
// (~/.config/ambrosia/settings.json "recentItemsLimit", default 10, clamped 0..50).
inline int kitRecentItemsLimit()
{
    QString cfgDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgDir.isEmpty())
        cfgDir = QDir::homePath() + QStringLiteral("/.config");
    const QString cfg = cfgDir + QStringLiteral("/ambrosia/settings.json");
    if (!QFileInfo(cfg).isFile())
        return 10;
    QFile f(cfg);
    if (!f.open(QIODevice::ReadOnly))
        return 10;
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(f.read(1 << 20), &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject())
        return 10;
    const QJsonValue v = doc.object().value(QStringLiteral("recentItemsLimit"));
    if (!v.isDouble())
        return 10;
    const double raw = v.toDouble(10.0);
    return std::isfinite(raw) ? qBound(0, int(raw), 50) : 10;
}

inline QStringList kitRecents(const QString &app, bool *okOut = nullptr)
{
    if (okOut) *okOut = true;
    const int limit = kitRecentItemsLimit();
    const QString path = kitRecentsFile(app);
    if (limit <= 0 || path.isEmpty() || !QFileInfo::exists(path))
        return {};
    if (!QFileInfo(path).isFile()) {
        if (okOut) *okOut = false;
        return {};
    }
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly) || file.size() > (4 << 20)) {
        if (okOut) *okOut = false;
        return {};
    }
    const QByteArray raw = file.read((4 << 20) + 1);
    if (raw.size() > (4 << 20)) {
        if (okOut) *okOut = false;
        return {};
    }
    QStringList out;
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        if (okOut) *okOut = false;
        return {};
    }
    const QJsonArray files = doc.object().value(QStringLiteral("files")).toArray();
    for (const QJsonValue &one : files) {
        const QUrl url(one.toString());
        if (url.isLocalFile() && QFileInfo::exists(url.toLocalFile()) && !out.contains(url.toString())) {
            out.append(url.toString());
            if (out.size() >= limit)
                break;
        }
    }
    return out;
}

// The menu's rows, each { url, name }: a document's name, and its
// folder's after it where two of them have one name, as a Mac's menu says.
inline QVariantList kitRecentRows(const QString &app)
{
    const QStringList files = kitRecents(app);
    QHash<QString, int> named;
    for (const QString &file : files)
        ++named[QUrl(file).fileName()];
    QVariantList out;
    for (const QString &file : files) {
        const QUrl url(file);
        QString shown = url.fileName();
        if (named.value(shown) > 1)
            shown += QStringLiteral(" — ") + QFileInfo(QFileInfo(url.toLocalFile()).absolutePath()).fileName();
        out.append(QVariantMap{{QStringLiteral("url"), file}, {QStringLiteral("name"), shown}});
    }
    return out;
}

inline void kitWriteRecents(const QString &app, const QStringList &files)
{
    const QString path = kitRecentsFile(app);
    if (path.isEmpty())
        return;
    QDir().mkpath(QFileInfo(path).absolutePath());
    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly))
        return;
    const QByteArray payload = QJsonDocument(QJsonObject{{QStringLiteral("files"), QJsonArray::fromStringList(files)}}).toJson(QJsonDocument::Compact);
    if (file.write(payload) != payload.size()) {
        file.cancelWriting();
        return;
    }
    file.commit();
}

inline bool kitNoteRecent(const QString &app, const QUrl &file, QString *corruptPathOut = nullptr)
{
    if (!file.isLocalFile())
        return true;
    const int limit = kitRecentItemsLimit();
    if (limit <= 0)
        return true;
    bool ok = true;
    QStringList files = kitRecents(app, &ok);
    if (!ok) {
        if (corruptPathOut)
            *corruptPathOut = kitRecentsFile(app);
        return false;
    }
    files.removeAll(file.toString());
    files.prepend(file.toString());
    while (files.size() > limit)
        files.removeLast();
    kitWriteRecents(app, files);
    return true;
}

inline void kitClearRecents(const QString &app)
{
    kitWriteRecents(app, {});
}
