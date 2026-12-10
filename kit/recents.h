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

inline QString kitRecentsFile(const QString &app)
{
    QString state = QStandardPaths::writableLocation(QStandardPaths::GenericStateLocation);
    if (state.isEmpty())
        state = QDir::homePath() + QStringLiteral("/.local/state");
    return state + QStringLiteral("/ambrosia/") + app + QStringLiteral("-recents.json");
}

inline QStringList kitRecents(const QString &app)
{
    QFile file(kitRecentsFile(app));
    if (!file.open(QIODevice::ReadOnly))
        return {};
    QStringList out;
    const QJsonArray files = QJsonDocument::fromJson(file.readAll()).object().value(QStringLiteral("files")).toArray();
    for (const QJsonValue &one : files) {
        const QUrl url(one.toString());
        if (url.isLocalFile() && QFileInfo::exists(url.toLocalFile()) && !out.contains(url.toString()))
            out.append(url.toString());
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
    QDir().mkpath(QFileInfo(path).absolutePath());
    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly))
        return;
    file.write(QJsonDocument(QJsonObject{{QStringLiteral("files"), QJsonArray::fromStringList(files)}}).toJson(QJsonDocument::Compact));
    file.commit();
}

inline void kitNoteRecent(const QString &app, const QUrl &file)
{
    if (!file.isLocalFile())
        return;
    QStringList files = kitRecents(app);
    files.removeAll(file.toString());
    files.prepend(file.toString());
    while (files.size() > 10)
        files.removeLast();
    kitWriteRecents(app, files);
}

inline void kitClearRecents(const QString &app)
{
    kitWriteRecents(app, {});
}
