#pragma once

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSaveFile>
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

inline QJsonObject loadJsonObject(QSettings &settings, const QString &settingsKey, bool *okOut = nullptr)
{
    if (okOut) *okOut = true;
    const QByteArray raw = settings.value(settingsKey).toString().toUtf8();
    if (raw.trimmed().isEmpty())
        return {};
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        if (okOut) *okOut = false;
        return {};
    }
    return doc.object();
}

inline void saveJsonObject(QSettings &settings, const QString &settingsKey, const QJsonObject &map)
{
    if (map.isEmpty())
        settings.remove(settingsKey);
    else
        settings.setValue(settingsKey,
                          QString::fromUtf8(QJsonDocument(map).toJson(QJsonDocument::Compact)));
    settings.sync();
}

// Back up a single corrupt key's raw value beside `settings.fileName()` before
// removing ONLY that key, leaving every other setting in the .conf file intact.
// Returns false (and leaves `settings` completely untouched) if the backup
// cannot be written and verified.
inline bool backupAndResetKey(QSettings &settings, const QString &settingsKey, QString *backupPathOut = nullptr)
{
    if (backupPathOut)
        backupPathOut->clear();
    const QString confPath = settings.fileName();
    if (confPath.isEmpty() || settingsKey.isEmpty())
        return false;
    const QByteArray raw = settings.value(settingsKey).toString().toUtf8();
    QString safeKey = settingsKey;
    for (QChar &ch : safeKey) {
        if (!ch.isLetterOrNumber() && ch != QLatin1Char('-') && ch != QLatin1Char('_'))
            ch = QLatin1Char('-');
    }
    const QFileInfo confInfo(confPath);
    const QString dir = confInfo.absolutePath();
    if (!QDir().mkpath(dir))
        return false;
    const QString stamp = QDateTime::currentDateTimeUtc().toString(QStringLiteral("yyyyMMdd-HHmmss-zzz"));
    QString bakPath = dir + QLatin1Char('/') + confInfo.fileName()
        + QStringLiteral(".corrupt-") + safeKey + QLatin1Char('-') + stamp + QStringLiteral(".txt");
    for (int n = 2; QFileInfo::exists(bakPath); ++n) {
        bakPath = dir + QLatin1Char('/') + confInfo.fileName()
            + QStringLiteral(".corrupt-") + safeKey + QLatin1Char('-') + stamp
            + QLatin1Char('-') + QString::number(n) + QStringLiteral(".txt");
    }
    QSaveFile out(bakPath);
    if (!out.open(QIODevice::WriteOnly))
        return false;
    out.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (out.write(raw) != raw.size() || !out.commit()) {
        out.cancelWriting();
        return false;
    }
    QFile verify(bakPath);
    if (!verify.open(QIODevice::ReadOnly) || verify.read(raw.size() + 1) != raw)
        return false;
    settings.remove(settingsKey);
    settings.sync();
    if (settings.status() != QSettings::NoError)
        return false;
    if (backupPathOut)
        *backupPathOut = bakPath;
    return true;
}

inline QJsonObject loadMap(QSettings &settings, bool *okOut = nullptr)
{
    return loadJsonObject(settings, QStringLiteral("folderViewsJson"), okOut);
}

inline void saveMap(QSettings &settings, const QJsonObject &map)
{
    saveJsonObject(settings, QStringLiteral("folderViewsJson"), map);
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

inline bool set(QSettings &settings, const QUrl &url, const QString &view, bool browseIn)
{
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return true;
    bool ok = true;
    QJsonObject map = loadMap(settings, &ok);
    if (!ok)
        return false;
    if (!isValidView(view)) {
        map.remove(key);
    } else {
        map.insert(key, QJsonObject{{QStringLiteral("view"), view}, {QStringLiteral("browseIn"), browseIn}});
    }
    saveMap(settings, map);
    return true;
}

inline bool clear(QSettings &settings, const QUrl &url)
{
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return true;
    bool ok = true;
    QJsonObject map = loadMap(settings, &ok);
    if (!ok)
        return false;
    if (!map.contains(key))
        return true;
    map.remove(key);
    saveMap(settings, map);
    return true;
}

// Resolve effective view + browseIn flag for navigating to `url`:
// 1. If `url` itself has "Always open in <view>", return { view, browseIn }.
// 2. Otherwise walk ancestor directories; the nearest ancestor with
//    "Browse in <view>" enabled returns { view: ancView, browseIn: true }.
// 3. Otherwise return { view: "", browseIn: false } so the caller reverts
//    to the window's browsing view (matching macOS 27.3 Finder).
inline QVariantMap resolve(QSettings &settings, const QUrl &url)
{
    const QVariantMap empty{{QStringLiteral("view"), QString{}}, {QStringLiteral("browseIn"), false}};
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return empty;
    const QJsonObject map = loadMap(settings);
    if (map.isEmpty())
        return empty;
    const QJsonObject direct = map.value(key).toObject();
    const QString directView = direct.value(QStringLiteral("view")).toString();
    if (isValidView(directView))
        return {{QStringLiteral("view"), directView}, {QStringLiteral("browseIn"), direct.value(QStringLiteral("browseIn")).toBool(false)}};
    if (!url.isLocalFile())
        return empty;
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
            return {{QStringLiteral("view"), ancView}, {QStringLiteral("browseIn"), true}};
    }
    return empty;
}

inline QString effectiveView(QSettings &settings, const QUrl &url)
{
    return resolve(settings, url).value(QStringLiteral("view")).toString();
}

// Per-folder Icon View options (label position, background mode/color/picture,
// icon size, grid spacing, text size, item info, icon preview) stored in
// folderOptionsJson until "Use as Defaults" promotes them globally.
inline QVariantMap getOptions(QSettings &settings, const QUrl &url)
{
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return {};
    const QJsonObject obj = loadJsonObject(settings, QStringLiteral("folderOptionsJson")).value(key).toObject();
    return obj.toVariantMap();
}

inline bool setOption(QSettings &settings, const QUrl &url, const QString &optKey, const QVariant &value)
{
    const QString key = normalizeKey(url);
    if (key.isEmpty() || optKey.isEmpty())
        return true;
    bool ok = true;
    QJsonObject map = loadJsonObject(settings, QStringLiteral("folderOptionsJson"), &ok);
    if (!ok)
        return false;
    QJsonObject entry = map.value(key).toObject();
    entry.insert(optKey, QJsonValue::fromVariant(value));
    map.insert(key, entry);
    saveJsonObject(settings, QStringLiteral("folderOptionsJson"), map);
    return true;
}

inline bool clearOptions(QSettings &settings, const QUrl &url)
{
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return true;
    bool ok = true;
    QJsonObject map = loadJsonObject(settings, QStringLiteral("folderOptionsJson"), &ok);
    if (!ok)
        return false;
    if (!map.contains(key))
        return true;
    map.remove(key);
    saveJsonObject(settings, QStringLiteral("folderOptionsJson"), map);
    return true;
}

} // namespace FolderViewPrefs
