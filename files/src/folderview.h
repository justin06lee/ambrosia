#pragma once

#include <QDir>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSettings>
#include <QString>
#include <QUrl>
#include <QVariantMap>

namespace FolderViewPrefs {

inline bool isValidView(const QString &view)
{
    return view == QLatin1String("icon") || view == QLatin1String("list")
        || view == QLatin1String("column") || view == QLatin1String("gallery");
}

inline QString normalizeKey(const QUrl &url)
{
    if (!url.isValid() || url.isEmpty())
        return {};
    if (url.isLocalFile()) {
        const QString clean = QDir::cleanPath(url.toLocalFile());
        if (clean.isEmpty())
            return {};
        const QString canon = QFileInfo(clean).canonicalFilePath();
        return canon.isEmpty() ? clean : canon;
    }
    return url.toString();
}

inline QJsonObject loadMap(QSettings &settings)
{
    const QByteArray raw = settings.value(QStringLiteral("folderViewsJson")).toString().toUtf8();
    if (raw.isEmpty())
        return {};
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    return (err.error == QJsonParseError::NoError && doc.isObject()) ? doc.object() : QJsonObject{};
}

inline void saveMap(QSettings &settings, const QJsonObject &map)
{
    if (map.isEmpty())
        settings.remove(QStringLiteral("folderViewsJson"));
    else
        settings.setValue(QStringLiteral("folderViewsJson"),
                          QString::fromUtf8(QJsonDocument(map).toJson(QJsonDocument::Compact)));
    settings.sync();
}

inline QVariantMap get(QSettings &settings, const QUrl &url)
{
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return {{QStringLiteral("view"), QString{}}, {QStringLiteral("browseIn"), false}};
    const QJsonObject obj = loadMap(settings).value(key).toObject();
    const QString view = obj.value(QStringLiteral("view")).toString();
    if (!isValidView(view))
        return {{QStringLiteral("view"), QString{}}, {QStringLiteral("browseIn"), false}};
    return {{QStringLiteral("view"), view}, {QStringLiteral("browseIn"), obj.value(QStringLiteral("browseIn")).toBool(false)}};
}

inline void set(QSettings &settings, const QUrl &url, const QString &view, bool browseIn)
{
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return;
    QJsonObject map = loadMap(settings);
    if (!isValidView(view)) {
        map.remove(key);
    } else {
        map.insert(key, QJsonObject{{QStringLiteral("view"), view}, {QStringLiteral("browseIn"), browseIn}});
    }
    saveMap(settings, map);
}

inline void clear(QSettings &settings, const QUrl &url)
{
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return;
    QJsonObject map = loadMap(settings);
    if (!map.contains(key))
        return;
    map.remove(key);
    saveMap(settings, map);
}

// Effective view for navigating to `url`:
// 1. If `url` itself has "Always open in <view>", return that view.
// 2. Otherwise walk ancestor directories; the nearest ancestor with
//    "Browse in <view>" enabled wins.
// 3. Otherwise return "" (keep the window's current view).
inline QString effectiveView(QSettings &settings, const QUrl &url)
{
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return {};
    const QJsonObject map = loadMap(settings);
    if (map.isEmpty())
        return {};
    const QJsonObject direct = map.value(key).toObject();
    const QString directView = direct.value(QStringLiteral("view")).toString();
    if (isValidView(directView))
        return directView;
    if (!url.isLocalFile())
        return {};
    QString cur = key;
    for (;;) {
        const int slash = cur.lastIndexOf(QLatin1Char('/'));
        if (slash < 0 || cur == QLatin1String("/"))
            break;
        const QString parent = slash == 0 ? QStringLiteral("/") : cur.left(slash);
        if (parent == cur)
            break;
        cur = parent;
        const QJsonObject anc = map.value(cur).toObject();
        const QString ancView = anc.value(QStringLiteral("view")).toString();
        if (isValidView(ancView) && anc.value(QStringLiteral("browseIn")).toBool(false))
            return ancView;
    }
    return {};
}

} // namespace FolderViewPrefs
