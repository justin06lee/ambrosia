#pragma once

#include <QCryptographicHash>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLockFile>
#include <QSaveFile>
#include <QSettings>
#include <QString>
#include <QTimer>
#include <QUrl>
#include <QUuid>
#include <QVariantList>
#include <QVariantMap>

#include <cstdio>
#include <fcntl.h>
#include <unistd.h>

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

inline QJsonObject loadJsonObject(const QSettings &settings, const QString &settingsKey, bool *okOut = nullptr)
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

// Resolve symlink chains to the real target path (including dangling symlinks)
// so atomic rename updates the target instead of replacing a dotfiles symlink
// with a plain file. Refuses symlink loops (>40 hops).
inline QString resolveTargetPath(const QString &path, bool *okOut = nullptr)
{
    if (okOut) *okOut = false;
    if (path.isEmpty())
        return {};
    QString cur = path;
    for (int hops = 0; ; ++hops) {
        const QFileInfo fi(cur);
        if (!fi.isSymLink()) {
            if (okOut) *okOut = true;
            return cur;
        }
        if (hops >= 40)
            return {};
        const QString next = fi.symLinkTarget();
        if (next.isEmpty())
            return {};
        cur = next;
    }
}

// Compute a SHA-256 content digest of `confPath` (following symlinks to the
// real target) so a QFileSystemWatcher on the parent config directory only
// reloads and emits signals when `files.conf`'s actual bytes changed — never
// on sibling files like settings.json or transient .lock/.stage-* files.
inline QByteArray fileContentHash(const QString &confPath, bool *okOut = nullptr)
{
    if (okOut) *okOut = false;
    bool resolvedOk = false;
    const QString targetPath = resolveTargetPath(confPath, &resolvedOk);
    if (!resolvedOk || targetPath.isEmpty())
        return {};
    const QFileInfo fi(targetPath);
    if (!fi.exists()) {
        if (okOut) *okOut = true;
        return QByteArrayLiteral("<missing>");
    }
    if (!fi.isFile() || fi.size() > (16LL << 20))
        return {};
    QFile f(targetPath);
    if (!f.open(QIODevice::ReadOnly))
        return {};
    QCryptographicHash hasher(QCryptographicHash::Sha256);
    while (!f.atEnd()) {
        const QByteArray chunk = f.read(65536);
        if (chunk.isEmpty()) {
            if (f.error() != QFileDevice::NoError)
                return {};
            break;
        }
        hasher.addData(chunk);
    }
    if (f.error() != QFileDevice::NoError)
        return {};
    if (okOut) *okOut = true;
    return hasher.result();
}

// Keep `watcher` attached to `confPath`, its parent dir, and (when symlinked)
// its real target + target parent dir.
inline void ensureWatched(QFileSystemWatcher &watcher, const QString &confPath)
{
    if (confPath.isEmpty())
        return;
    auto addDir = [&watcher](const QString &d) {
        if (!d.isEmpty() && QFileInfo::exists(d) && !watcher.directories().contains(d))
            watcher.addPath(d);
    };
    auto addFile = [&watcher](const QString &f) {
        if (!f.isEmpty() && QFileInfo::exists(f) && !watcher.files().contains(f))
            watcher.addPath(f);
    };
    addDir(QFileInfo(confPath).absolutePath());
    addFile(confPath);
    bool resolvedOk = false;
    const QString targetPath = resolveTargetPath(confPath, &resolvedOk);
    if (resolvedOk && !targetPath.isEmpty() && targetPath != confPath) {
        addDir(QFileInfo(targetPath).absolutePath());
        addFile(targetPath);
    }
}

// Check whether `confPath`'s contents actually differ from `lastHash`; if so,
// update `lastHash`, sync `settings` from disk, and return true.
inline bool syncIfContentsChanged(QFileSystemWatcher &watcher, QSettings &settings, QByteArray &lastHash)
{
    const QString confPath = settings.fileName();
    ensureWatched(watcher, confPath);
    bool ok = false;
    const QByteArray curHash = fileContentHash(confPath, &ok);
    if (!ok || curHash == lastHash)
        return false;
    lastHash = curHash;
    settings.sync();
    return true;
}

// Optional hash tracker passed into commitKey() so the caller:
// 1. compares the exact bytes read UNDER THE LOCK against `*lastHash` (setting
//    `externalChanged = true` if another process already changed files.conf
//    before our watcher fired), and
// 2. updates `*lastHash` from the exact staged bytes WE wrote (never by
//    re-reading targetPath after unlock, which could swallow a write by another
//    process racing right after unlock).
struct CommitHashSync {
    QByteArray *lastHash = nullptr;
    bool externalChanged = false;
};

// Action returned by a commitKeyTransform() callback running under the lock
// against the live on-disk stage:
// - Write:    write `valueOut` to `settingsKey`, verify, fsync, and rename.
// - Remove:   remove `settingsKey`, verify, fsync, and rename.
// - NoChange: live on-disk file is already in the desired state; leave disk
//             untouched (no rename) and still report externalChanged if needed.
// - Abort:    refuse without touching disk (e.g. corrupt value or failed backup).
enum class TransformAction {
    Write,
    Remove,
    NoChange,
    Abort,
};

// Commit a single key to `settings.fileName()` via an isolated staging INI file
// + atomic rename under a cross-process lock, computing the value under the
// lock from the live on-disk stage so concurrent writers can merge safely:
// - a failed or aborted write (read-only dir/file, full disk, corrupt JSON)
//   NEVER touches the live file, NEVER poisons the caller's QSettings instance
//   with a sticky AccessError, and NEVER leaves failed dirty values in Qt's
//   process-wide QConfFile cache;
// - an oversized (>16 MiB) or short/errored read is refused without truncating;
// - a symlinked files.conf (e.g. dotfiles) stays a symlink and writes its target;
// - two concurrent Files processes keep both keys (and merge lists/maps) instead
//   of clobbering each other.
template <typename TransformFn>
inline bool commitKeyTransform(QSettings &settings, const QString &settingsKey, TransformFn &&compute,
                               int lockTimeoutMs = 5000, CommitHashSync *hashSync = nullptr)
{
    if (hashSync)
        hashSync->externalChanged = false;
    constexpr qint64 kMaxConfBytes = 16LL << 20;
    const QString confPath = settings.fileName();
    if (confPath.isEmpty() || settingsKey.isEmpty())
        return false;
    bool resolvedOk = false;
    const QString targetPath = resolveTargetPath(confPath, &resolvedOk);
    if (!resolvedOk || targetPath.isEmpty())
        return false;
    const QFileInfo targetInfo(targetPath);
    if (targetInfo.exists() && (targetInfo.isDir() || !targetInfo.isWritable()))
        return false;
    const QString dir = targetInfo.absolutePath();
    if (!QDir().mkpath(dir))
        return false;

    QLockFile lock(dir + QLatin1Char('/') + QLatin1Char('.') + targetInfo.fileName() + QStringLiteral(".lock"));
    lock.setStaleLockTime(10000);
    if (!lock.tryLock(lockTimeoutMs))
        return false;

    const QFileInfo liveInfo(targetPath);
    if (liveInfo.exists() && (!liveInfo.isFile() || !liveInfo.isWritable()))
        return false;
    const bool hadLive = liveInfo.exists();
    const qint64 oldSize = hadLive ? liveInfo.size() : -1;
    const QDateTime oldMtime = hadLive ? liveInfo.lastModified() : QDateTime();

    const QString stagePath = dir + QLatin1Char('/') + QLatin1Char('.') + targetInfo.fileName()
        + QStringLiteral(".stage-") + QUuid::createUuid().toString(QUuid::Id128) + QStringLiteral(".ini");
    QByteArray preHash = QByteArrayLiteral("<missing>");
    if (hadLive) {
        if (oldSize < 0 || oldSize > kMaxConfBytes)
            return false;
        QFile src(targetPath);
        if (!src.open(QIODevice::ReadOnly))
            return false;
        const qint64 expectedSize = src.size();
        if (expectedSize < 0 || expectedSize > kMaxConfBytes)
            return false;
        QByteArray curBytes;
        curBytes.reserve(static_cast<qsizetype>(expectedSize));
        while (true) {
            char buf[65536];
            const qint64 n = src.read(buf, sizeof(buf));
            if (n < 0)
                return false;
            if (n == 0)
                break;
            if (curBytes.size() + n > kMaxConfBytes)
                return false;
            curBytes.append(buf, static_cast<qsizetype>(n));
        }
        if (src.error() != QFileDevice::NoError || !src.atEnd() || curBytes.size() != expectedSize)
            return false;
        src.close();
        preHash = QCryptographicHash::hash(curBytes, QCryptographicHash::Sha256);
        QFile dst(stagePath);
        if (!dst.open(QIODevice::WriteOnly | QIODevice::Truncate))
            return false;
        dst.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
        if (dst.write(curBytes) != curBytes.size() || !dst.flush() || dst.error() != QFileDevice::NoError) {
            dst.close();
            QFile::remove(stagePath);
            return false;
        }
        dst.close();
    }
    bool stageOk = false;
    TransformAction action = TransformAction::Abort;
    QVariant value;
    {
        QSettings stage(stagePath, settings.format());
        if (stage.status() == QSettings::NoError) {
            action = compute(stage, value);
            if (action == TransformAction::Write) {
                stage.setValue(settingsKey, value);
                stage.sync();
                stageOk = (stage.status() == QSettings::NoError);
            } else if (action == TransformAction::Remove) {
                stage.remove(settingsKey);
                stage.sync();
                stageOk = (stage.status() == QSettings::NoError);
            }
        }
    }
    if (action == TransformAction::Abort) {
        QFile::remove(stagePath);
        return false;
    }
    if (action == TransformAction::NoChange) {
        QFile::remove(stagePath);
        if (hadLive)
            settings.sync();
        if (hashSync && hashSync->lastHash) {
            if (!hashSync->lastHash->isEmpty() && preHash != *hashSync->lastHash)
                hashSync->externalChanged = true;
            *hashSync->lastHash = preHash;
        }
        return true;
    }
    const bool removeKey = (action == TransformAction::Remove);
    if (!stageOk) {
        QFile::remove(stagePath);
        return false;
    }
    {
        QSettings verify(stagePath, settings.format());
        if (verify.status() != QSettings::NoError) {
            QFile::remove(stagePath);
            return false;
        }
        auto variantMatches = [](const QVariant &got, const QVariant &expected) {
            switch (expected.metaType().id()) {
            case QMetaType::Bool:
                return got.toBool() == expected.toBool();
            case QMetaType::Int:
                return got.toInt() == expected.toInt();
            case QMetaType::QString:
                return got.toString() == expected.toString();
            case QMetaType::QStringList:
                return got.toStringList() == expected.toStringList();
            default:
                return got == expected;
            }
        };
        const bool matched = removeKey
            ? !verify.contains(settingsKey)
            : (verify.contains(settingsKey) && variantMatches(verify.value(settingsKey), value));
        if (!matched) {
            QFile::remove(stagePath);
            return false;
        }
    }
    QByteArray writtenHash;
    bool writtenHashOk = false;
    if (hashSync && hashSync->lastHash)
        writtenHash = fileContentHash(stagePath, &writtenHashOk);
    if (hadLive)
        QFile::setPermissions(stagePath, liveInfo.permissions());
    // Flush the staged file's data and metadata to stable storage before atomic
    // rename so a power cut cannot leave an empty or zero-length files.conf.
    {
        const QByteArray stageEnc = QFile::encodeName(stagePath);
        int fd = ::open(stageEnc.constData(), O_RDWR);
        if (fd < 0)
            fd = ::open(stageEnc.constData(), O_RDONLY);
        const bool synced = (fd >= 0 && ::fsync(fd) == 0);
        if (fd >= 0)
            ::close(fd);
        if (!synced) {
            QFile::remove(stagePath);
            return false;
        }
    }
    if (std::rename(QFile::encodeName(stagePath).constData(),
                    QFile::encodeName(targetPath).constData()) != 0) {
        QFile::remove(stagePath);
        return false;
    }
    {
        const int dfd = ::open(QFile::encodeName(dir).constData(), O_RDONLY | O_DIRECTORY);
        if (dfd >= 0) {
            (void)::fsync(dfd);
            ::close(dfd);
        }
    }
    // Ensure QSettings' QConfFile mtime+size check always sees a change so a
    // read-only settings.sync() reloads the new value without writing through
    // QSettings (which could race or clobber a symlink).
    const QFileInfo afterInfo(targetPath);
    if (hadLive && afterInfo.size() == oldSize && afterInfo.lastModified() == oldMtime) {
        QFile touch(targetPath);
        if (touch.open(QIODevice::ReadWrite | QIODevice::ExistingOnly))
            touch.setFileTime(oldMtime.addSecs(1), QFileDevice::FileModificationTime);
    }
    settings.sync();
    if (hashSync && hashSync->lastHash) {
        if (!hashSync->lastHash->isEmpty() && preHash != *hashSync->lastHash)
            hashSync->externalChanged = true;
        if (writtenHashOk)
            *hashSync->lastHash = writtenHash;
    }
    return true;
}

inline bool commitKey(QSettings &settings, const QString &settingsKey, const QVariant &value,
                      bool removeKey = false, int lockTimeoutMs = 5000, CommitHashSync *hashSync = nullptr)
{
    return commitKeyTransform(
        settings,
        settingsKey,
        [&value, removeKey](const QSettings &, QVariant &valueOut) -> TransformAction {
            if (removeKey)
                return TransformAction::Remove;
            valueOut = value;
            return TransformAction::Write;
        },
        lockTimeoutMs,
        hashSync);
}

inline bool saveJsonObject(QSettings &settings, const QString &settingsKey, const QJsonObject &map,
                           CommitHashSync *hashSync = nullptr)
{
    if (map.isEmpty())
        return commitKey(settings, settingsKey, QVariant(), true, 5000, hashSync);
    return commitKey(settings, settingsKey,
                     QString::fromUtf8(QJsonDocument(map).toJson(QJsonDocument::Compact)), false, 5000, hashSync);
}

inline QVariantList loadSmartFolders(const QSettings &settings, bool *okOut = nullptr)
{
    if (okOut)
        *okOut = true;
    const QByteArray raw = settings.value(QStringLiteral("sidebar/smartFolders")).toString().toUtf8();
    QVariantList out;
    if (raw.trimmed().isEmpty())
        return out;
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray()) {
        if (okOut)
            *okOut = false;
        return out;
    }
    for (const QJsonValue &v : doc.array()) {
        const QJsonObject obj = v.toObject();
        const QString name = obj.value(QStringLiteral("name")).toString().trimmed();
        const QString urlStr = obj.value(QStringLiteral("url")).toString().trimmed();
        if (!name.isEmpty() && urlStr.startsWith(QStringLiteral("search:")))
            out << QVariantMap{{QStringLiteral("name"), name}, {QStringLiteral("url"), urlStr}};
    }
    return out;
}

inline bool isKeyValueCorrupt(const QSettings &stage, const QString &settingsKey)
{
    if (settingsKey == QLatin1String("folderViewsJson") || settingsKey == QLatin1String("folderOptionsJson")) {
        bool ok = true;
        (void)loadJsonObject(stage, settingsKey, &ok);
        return !ok;
    }
    if (settingsKey == QLatin1String("sidebar/smartFolders")) {
        bool ok = true;
        (void)loadSmartFolders(stage, &ok);
        return !ok;
    }
    return stage.contains(settingsKey);
}

// Back up a single corrupt key's LIVE on-disk raw value beside `settings.fileName()`
// under the lock before removing ONLY that key, leaving every other setting in
// the .conf file intact. If another process already repaired or removed the key,
// does nothing (writes no backup, leaves the repaired value intact). Returns
// false (and leaves `settings` untouched) if the backup cannot be written/verified.
inline bool backupAndResetKey(QSettings &settings, const QString &settingsKey, QString *backupPathOut = nullptr,
                              CommitHashSync *hashSync = nullptr)
{
    if (backupPathOut)
        backupPathOut->clear();
    const QString confPath = settings.fileName();
    if (confPath.isEmpty() || settingsKey.isEmpty())
        return false;
    QString safeKey = settingsKey;
    for (QChar &ch : safeKey) {
        if (!ch.isLetterOrNumber() && ch != QLatin1Char('-') && ch != QLatin1Char('_'))
            ch = QLatin1Char('-');
    }
    const QFileInfo confInfo(confPath);
    const QString dir = confInfo.absolutePath();
    QString writtenBakPath;
    const bool ok = commitKeyTransform(
        settings,
        settingsKey,
        [&](const QSettings &stage, QVariant &) -> TransformAction {
            if (!isKeyValueCorrupt(stage, settingsKey))
                return TransformAction::NoChange;
            const QByteArray raw = stage.value(settingsKey).toString().toUtf8();
            if (!QDir().mkpath(dir))
                return TransformAction::Abort;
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
                return TransformAction::Abort;
            out.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
            if (out.write(raw) != raw.size() || !out.commit()) {
                out.cancelWriting();
                return TransformAction::Abort;
            }
            QFile verify(bakPath);
            if (!verify.open(QIODevice::ReadOnly) || verify.read(raw.size() + 1) != raw)
                return TransformAction::Abort;
            writtenBakPath = bakPath;
            return TransformAction::Remove;
        },
        5000,
        hashSync);
    if (!ok)
        return false;
    if (backupPathOut)
        *backupPathOut = writtenBakPath;
    return true;
}

inline QJsonObject loadMap(const QSettings &settings, bool *okOut = nullptr)
{
    return loadJsonObject(settings, QStringLiteral("folderViewsJson"), okOut);
}

inline bool saveMap(QSettings &settings, const QJsonObject &map, CommitHashSync *hashSync = nullptr)
{
    return saveJsonObject(settings, QStringLiteral("folderViewsJson"), map, hashSync);
}

inline QVariantMap get(const QSettings &settings, const QUrl &url)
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

inline bool set(QSettings &settings, const QUrl &url, const QString &view, bool browseIn,
                bool *corruptOut = nullptr, CommitHashSync *hashSync = nullptr)
{
    if (corruptOut)
        *corruptOut = false;
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return true;
    return commitKeyTransform(
        settings,
        QStringLiteral("folderViewsJson"),
        [&](const QSettings &stage, QVariant &valueOut) -> TransformAction {
            bool ok = true;
            QJsonObject map = loadMap(stage, &ok);
            if (!ok) {
                if (corruptOut)
                    *corruptOut = true;
                return TransformAction::Abort;
            }
            if (!isValidView(view)) {
                if (!map.contains(key))
                    return TransformAction::NoChange;
                map.remove(key);
            } else {
                const QJsonObject entry{{QStringLiteral("view"), view}, {QStringLiteral("browseIn"), browseIn}};
                if (map.contains(key) && map.value(key).toObject() == entry)
                    return TransformAction::NoChange;
                map.insert(key, entry);
            }
            if (map.isEmpty())
                return TransformAction::Remove;
            valueOut = QString::fromUtf8(QJsonDocument(map).toJson(QJsonDocument::Compact));
            return TransformAction::Write;
        },
        5000,
        hashSync);
}

inline bool clear(QSettings &settings, const QUrl &url,
                  bool *corruptOut = nullptr, CommitHashSync *hashSync = nullptr)
{
    if (corruptOut)
        *corruptOut = false;
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return true;
    return commitKeyTransform(
        settings,
        QStringLiteral("folderViewsJson"),
        [&](const QSettings &stage, QVariant &valueOut) -> TransformAction {
            bool ok = true;
            QJsonObject map = loadMap(stage, &ok);
            if (!ok) {
                if (corruptOut)
                    *corruptOut = true;
                return TransformAction::Abort;
            }
            if (!map.contains(key))
                return TransformAction::NoChange;
            map.remove(key);
            if (map.isEmpty())
                return TransformAction::Remove;
            valueOut = QString::fromUtf8(QJsonDocument(map).toJson(QJsonDocument::Compact));
            return TransformAction::Write;
        },
        5000,
        hashSync);
}

// Resolve effective view + browseIn flag for navigating to `url`:
// 1. If `url` itself has "Always open in <view>", return { view, browseIn }.
// 2. Otherwise walk ancestor directories; the nearest ancestor with
//    "Browse in <view>" enabled returns { view: ancView, browseIn: true }.
// 3. Otherwise return { view: "", browseIn: false } so the caller reverts
//    to the window's browsing view (matching macOS 27.3 Finder).
inline QVariantMap resolve(const QSettings &settings, const QUrl &url)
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

inline QString effectiveView(const QSettings &settings, const QUrl &url)
{
    return resolve(settings, url).value(QStringLiteral("view")).toString();
}

// Per-folder Icon View options (label position, background mode/color/picture,
// icon size, grid spacing, text size, item info, icon preview) stored in
// folderOptionsJson until "Use as Defaults" promotes them globally.
inline QVariantMap getOptions(const QSettings &settings, const QUrl &url)
{
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return {};
    const QJsonObject obj = loadJsonObject(settings, QStringLiteral("folderOptionsJson")).value(key).toObject();
    return obj.toVariantMap();
}

inline bool setOption(QSettings &settings, const QUrl &url, const QString &optKey, const QVariant &value,
                      bool *corruptOut = nullptr, CommitHashSync *hashSync = nullptr)
{
    if (corruptOut)
        *corruptOut = false;
    const QString key = normalizeKey(url);
    if (key.isEmpty() || optKey.isEmpty())
        return true;
    return commitKeyTransform(
        settings,
        QStringLiteral("folderOptionsJson"),
        [&](const QSettings &stage, QVariant &valueOut) -> TransformAction {
            bool ok = true;
            QJsonObject map = loadJsonObject(stage, QStringLiteral("folderOptionsJson"), &ok);
            if (!ok) {
                if (corruptOut)
                    *corruptOut = true;
                return TransformAction::Abort;
            }
            QJsonObject entry = map.value(key).toObject();
            const QJsonValue nextVal = QJsonValue::fromVariant(value);
            if (entry.contains(optKey) && entry.value(optKey) == nextVal)
                return TransformAction::NoChange;
            entry.insert(optKey, nextVal);
            map.insert(key, entry);
            valueOut = QString::fromUtf8(QJsonDocument(map).toJson(QJsonDocument::Compact));
            return TransformAction::Write;
        },
        5000,
        hashSync);
}

inline bool clearOptions(QSettings &settings, const QUrl &url,
                         bool *corruptOut = nullptr, CommitHashSync *hashSync = nullptr)
{
    if (corruptOut)
        *corruptOut = false;
    const QString key = normalizeKey(url);
    if (key.isEmpty())
        return true;
    return commitKeyTransform(
        settings,
        QStringLiteral("folderOptionsJson"),
        [&](const QSettings &stage, QVariant &valueOut) -> TransformAction {
            bool ok = true;
            QJsonObject map = loadJsonObject(stage, QStringLiteral("folderOptionsJson"), &ok);
            if (!ok) {
                if (corruptOut)
                    *corruptOut = true;
                return TransformAction::Abort;
            }
            if (!map.contains(key))
                return TransformAction::NoChange;
            map.remove(key);
            if (map.isEmpty())
                return TransformAction::Remove;
            valueOut = QString::fromUtf8(QJsonDocument(map).toJson(QJsonDocument::Compact));
            return TransformAction::Write;
        },
        5000,
        hashSync);
}

// Smart Folders persistence (sidebar/smartFolders): read-modify-write under the
// cross-process lock so concurrent processes never drop each other's folders,
// corrupt values are refused untouched, and no-op edits skip rewriting.
inline bool writeSmartFoldersArray(QSettings &settings, const QJsonArray &arr, CommitHashSync *hashSync = nullptr)
{
    const QString key = QStringLiteral("sidebar/smartFolders");
    return commitKey(settings, key, QString::fromUtf8(QJsonDocument(arr).toJson(QJsonDocument::Compact)), false, 5000, hashSync);
}

inline bool saveSmartFolder(QSettings &settings, const QString &name, const QUrl &url,
                            const QUrl &replaceUrl = {}, bool *corruptOut = nullptr, CommitHashSync *hashSync = nullptr)
{
    if (corruptOut)
        *corruptOut = false;
    const QString clean = name.trimmed();
    const QString urlStr = url.toString().trimmed();
    if (clean.isEmpty() || !urlStr.startsWith(QStringLiteral("search:")))
        return false;
    const QString replaceStr = replaceUrl.toString().trimmed();
    return commitKeyTransform(
        settings,
        QStringLiteral("sidebar/smartFolders"),
        [&](const QSettings &stage, QVariant &valueOut) -> TransformAction {
            bool ok = true;
            const QVariantList cur = loadSmartFolders(stage, &ok);
            if (!ok) {
                if (corruptOut)
                    *corruptOut = true;
                return TransformAction::Abort;
            }
            QJsonArray arr;
            bool inserted = false;
            for (const QVariant &item : cur) {
                const QVariantMap m = item.toMap();
                const QString existingName = m.value(QStringLiteral("name")).toString();
                const QString existingUrl = m.value(QStringLiteral("url")).toString();
                const bool isTarget = (!replaceStr.isEmpty() && existingUrl == replaceStr)
                    || existingUrl == urlStr
                    || existingName.compare(clean, Qt::CaseInsensitive) == 0;
                if (isTarget) {
                    if (!inserted) {
                        arr.append(QJsonObject{{QStringLiteral("name"), clean}, {QStringLiteral("url"), urlStr}});
                        inserted = true;
                    }
                    continue;
                }
                arr.append(QJsonObject{{QStringLiteral("name"), existingName}, {QStringLiteral("url"), existingUrl}});
            }
            if (!inserted)
                arr.append(QJsonObject{{QStringLiteral("name"), clean}, {QStringLiteral("url"), urlStr}});
            const QString nextJson = QString::fromUtf8(QJsonDocument(arr).toJson(QJsonDocument::Compact));
            if (stage.contains(QStringLiteral("sidebar/smartFolders"))
                && stage.value(QStringLiteral("sidebar/smartFolders")).toString() == nextJson)
                return TransformAction::NoChange;
            valueOut = nextJson;
            return TransformAction::Write;
        },
        5000,
        hashSync);
}

inline bool removeSmartFolder(QSettings &settings, const QUrl &url,
                              bool *corruptOut = nullptr, CommitHashSync *hashSync = nullptr)
{
    if (corruptOut)
        *corruptOut = false;
    const QString urlStr = url.toString().trimmed();
    return commitKeyTransform(
        settings,
        QStringLiteral("sidebar/smartFolders"),
        [&](const QSettings &stage, QVariant &valueOut) -> TransformAction {
            bool ok = true;
            const QVariantList cur = loadSmartFolders(stage, &ok);
            if (!ok) {
                if (corruptOut)
                    *corruptOut = true;
                return TransformAction::Abort;
            }
            QJsonArray arr;
            bool removed = false;
            for (const QVariant &item : cur) {
                const QVariantMap m = item.toMap();
                if (m.value(QStringLiteral("url")).toString() == urlStr) {
                    removed = true;
                    continue;
                }
                arr.append(QJsonObject{{QStringLiteral("name"), m.value(QStringLiteral("name")).toString()},
                                       {QStringLiteral("url"), m.value(QStringLiteral("url")).toString()}});
            }
            if (!removed)
                return TransformAction::NoChange;
            valueOut = QString::fromUtf8(QJsonDocument(arr).toJson(QJsonDocument::Compact));
            return TransformAction::Write;
        },
        5000,
        hashSync);
}

// Locked list mutators for Files Prefs (sidebarItems, sidebar/customFavorites,
// quickActionsDisabled): read and mutate the live on-disk list under QLockFile
// so concurrent Files windows/processes never drop each other's list entries.
inline bool setSidebarItem(QSettings &settings, const QStringList &defaultSidebar, const QString &id, bool shows,
                           bool *changedOut = nullptr, CommitHashSync *hashSync = nullptr)
{
    if (changedOut)
        *changedOut = false;
    return commitKeyTransform(
        settings,
        QStringLiteral("sidebarItems"),
        [&](const QSettings &stage, QVariant &valueOut) -> TransformAction {
            QStringList items = stage.value(QStringLiteral("sidebarItems"), defaultSidebar).toStringList();
            if (items.contains(id) == shows)
                return TransformAction::NoChange;
            if (shows)
                items << id;
            else
                items.removeAll(id);
            if (changedOut)
                *changedOut = true;
            valueOut = items;
            return TransformAction::Write;
        },
        5000,
        hashSync);
}

inline bool addCustomFavorite(QSettings &settings, const QString &canonicalPath,
                              bool *changedOut = nullptr, CommitHashSync *hashSync = nullptr)
{
    if (changedOut)
        *changedOut = false;
    if (canonicalPath.isEmpty() || canonicalPath == QLatin1String("/"))
        return false;
    return commitKeyTransform(
        settings,
        QStringLiteral("sidebar/customFavorites"),
        [&](const QSettings &stage, QVariant &valueOut) -> TransformAction {
            QStringList list = stage.value(QStringLiteral("sidebar/customFavorites")).toStringList();
            if (list.contains(canonicalPath))
                return TransformAction::NoChange;
            list << canonicalPath;
            if (changedOut)
                *changedOut = true;
            valueOut = list;
            return TransformAction::Write;
        },
        5000,
        hashSync);
}

inline bool removeCustomFavorite(QSettings &settings, const QString &raw, const QString &canonicalPath,
                                 bool *changedOut = nullptr, CommitHashSync *hashSync = nullptr)
{
    if (changedOut)
        *changedOut = false;
    return commitKeyTransform(
        settings,
        QStringLiteral("sidebar/customFavorites"),
        [&](const QSettings &stage, QVariant &valueOut) -> TransformAction {
            QStringList list = stage.value(QStringLiteral("sidebar/customFavorites")).toStringList();
            const int before = list.size();
            list.removeAll(raw);
            if (!canonicalPath.isEmpty())
                list.removeAll(canonicalPath);
            if (list.size() == before)
                return TransformAction::NoChange;
            if (changedOut)
                *changedOut = true;
            if (list.isEmpty())
                return TransformAction::Remove;
            valueOut = list;
            return TransformAction::Write;
        },
        5000,
        hashSync);
}

inline bool setQuickActionEnabled(QSettings &settings, const QString &id, bool on,
                                  bool *changedOut = nullptr, CommitHashSync *hashSync = nullptr)
{
    if (changedOut)
        *changedOut = false;
    return commitKeyTransform(
        settings,
        QStringLiteral("quickActionsDisabled"),
        [&](const QSettings &stage, QVariant &valueOut) -> TransformAction {
            QStringList disabled = stage.value(QStringLiteral("quickActionsDisabled")).toStringList();
            const bool has = disabled.contains(id);
            if (on && has) {
                disabled.removeAll(id);
            } else if (!on && !has) {
                disabled.append(id);
            } else {
                return TransformAction::NoChange;
            }
            if (changedOut)
                *changedOut = true;
            valueOut = disabled;
            return TransformAction::Write;
        },
        5000,
        hashSync);
}

// Debounced in-memory buffer for recentFolders: updates the menu immediately
// on folder navigation with zero disk I/O or fsync on the GUI thread, coalescing
// rapid navigation into one fsynced commitKey() write after a short pause and
// flushing any pending update on normal quit.
class RecentFoldersBuffer
{
public:
    explicit RecentFoldersBuffer(int debounceMs = 1500, int retryDelayMs = 500, int maxRetries = 5)
        : m_debounceMs(debounceMs)
        , m_retryDelayMs(retryDelayMs)
        , m_maxRetries(maxRetries)
    {
        m_timer.setSingleShot(true);
        m_timer.setInterval(m_debounceMs);
    }

    QTimer &timer() { return m_timer; }
    const QStringList &list() const { return m_list; }
    bool isDirty() const { return m_dirty; }
    int writeCount() const { return m_writeCount; }
    int retryCount() const { return m_retryCount; }

    void loadFrom(QSettings &settings)
    {
        m_list = settings.value(QStringLiteral("recentFolders")).toStringList();
        m_pendingAdded.clear();
        m_dirty = false;
        m_retryCount = 0;
        m_timer.stop();
    }

    bool reloadIfClean(QSettings &settings)
    {
        const QStringList disk = settings.value(QStringLiteral("recentFolders")).toStringList();
        const QStringList next = m_pendingAdded.isEmpty() ? disk : mergeAddedOver(disk, m_pendingAdded);
        if (next == m_list)
            return false;
        m_list = next;
        return true;
    }

    void cancelPending()
    {
        m_timer.stop();
        m_pendingAdded.clear();
        m_dirty = false;
        m_retryCount = 0;
    }

    void setListClean(const QStringList &next)
    {
        m_timer.stop();
        m_pendingAdded.clear();
        m_dirty = false;
        m_retryCount = 0;
        m_list = next;
    }

    bool record(const QUrl &url)
    {
        if (!url.isLocalFile())
            return false;
        const QString clean = QDir::cleanPath(url.toLocalFile());
        if (clean.isEmpty() || !QFileInfo(clean).isDir())
            return false;
        const QString entry = QUrl::fromLocalFile(clean).toString();
        if (!m_list.isEmpty() && m_list.first() == entry)
            return false;
        m_list.removeAll(entry);
        m_list.prepend(entry);
        while (m_list.size() > 10)
            m_list.removeLast();
        m_pendingAdded.removeAll(entry);
        m_pendingAdded.prepend(entry);
        while (m_pendingAdded.size() > 10)
            m_pendingAdded.removeLast();
        m_dirty = true;
        m_retryCount = 0;
        m_timer.start(m_debounceMs);
        return true;
    }

    // Merge ONLY the folders visited by this process since its last flush/clear
    // (`m_pendingAdded`) into the live on-disk `recentFolders` UNDER THE LOCK,
    // so another process adding folders or clearing the menu during our pause
    // is preserved rather than overwritten or resurrected. When a timed flush
    // fails (e.g. busy lock after 50 ms) and `scheduleRetryOnFail` is true,
    // schedules a bounded retry (up to `m_maxRetries`) after `m_retryDelayMs`.
    bool flush(QSettings &settings, CommitHashSync *hashSync = nullptr, int lockTimeoutMs = 50,
               bool *listChangedOut = nullptr, bool scheduleRetryOnFail = false)
    {
        if (listChangedOut)
            *listChangedOut = false;
        m_timer.stop();
        if (!m_dirty || m_pendingAdded.isEmpty()) {
            m_dirty = false;
            m_retryCount = 0;
            return false;
        }
        QStringList committed;
        const bool ok = commitKeyTransform(
            settings,
            QStringLiteral("recentFolders"),
            [this, &committed](const QSettings &stage, QVariant &valueOut) -> TransformAction {
                const QStringList onDisk = stage.value(QStringLiteral("recentFolders")).toStringList();
                committed = mergeAddedOver(onDisk, m_pendingAdded);
                if (committed.isEmpty())
                    return TransformAction::Remove;
                valueOut = committed;
                return TransformAction::Write;
            },
            lockTimeoutMs,
            hashSync);
        if (!ok) {
            if (scheduleRetryOnFail && m_retryCount < m_maxRetries) {
                ++m_retryCount;
                m_timer.start(m_retryDelayMs);
            }
            return false;
        }
        const bool listChanged = (committed != m_list);
        m_list = committed;
        m_pendingAdded.clear();
        m_dirty = false;
        m_retryCount = 0;
        ++m_writeCount;
        if (listChangedOut)
            *listChangedOut = listChanged;
        return true;
    }

    // Explicit user "Clear Menu": cancels any pending debounced write so it can
    // never resurrect the cleared list, waits with the full user-action lock
    // timeout (default 5000 ms), and returns false if disk removal failed.
    bool clear(QSettings &settings, CommitHashSync *hashSync = nullptr, int lockTimeoutMs = 5000)
    {
        m_timer.stop();
        if (!commitKey(settings, QStringLiteral("recentFolders"), QVariant(), true, lockTimeoutMs, hashSync)) {
            if (m_dirty && !m_pendingAdded.isEmpty())
                m_timer.start(m_debounceMs);
            return false;
        }
        m_pendingAdded.clear();
        m_dirty = false;
        m_retryCount = 0;
        m_list.clear();
        ++m_writeCount;
        return true;
    }

private:
    static QStringList mergeAddedOver(const QStringList &base, const QStringList &addedNewestFirst)
    {
        QStringList merged = base;
        for (int i = addedNewestFirst.size() - 1; i >= 0; --i) {
            const QString &entry = addedNewestFirst.at(i);
            merged.removeAll(entry);
            merged.prepend(entry);
        }
        while (merged.size() > 10)
            merged.removeLast();
        return merged;
    }

    QStringList m_list;
    QStringList m_pendingAdded;
    bool m_dirty = false;
    int m_writeCount = 0;
    int m_debounceMs = 1500;
    int m_retryDelayMs = 500;
    int m_maxRetries = 5;
    int m_retryCount = 0;
    QTimer m_timer;
};

} // namespace FolderViewPrefs
