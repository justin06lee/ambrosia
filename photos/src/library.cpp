#include "library.h"
#include "shot.h"
#include "thumbs.h"
#include "video.h"

#include <QClipboard>
#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QDirIterator>
#include <QElapsedTimer>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImage>
#include <QImageReader>
#include <QImageWriter>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QMimeData>
#include <QPointer>
#include <QProcess>
#include <QQmlEngine>
#include <QSaveFile>
#include <QStandardPaths>
#include <QThreadPool>
#include <QTransform>
#include <QUuid>

#include <algorithm>
#include <cerrno>
#include <cstdio>
#include <functional>

Library *Library::s_instance = nullptr;

namespace
{
// The kinds of file that are pictures here: those Qt can read on this
// machine (HEIF, AVIF and a camera's raw files come with KDE's plugins),
// and films where ffmpeg is (src/video.h).
const QSet<QString> &kinds()
{
    static const QSet<QString> set = [] {
        QSet<QString> readable;
        for (const QByteArray &format : QImageReader::supportedImageFormats())
            readable.insert(QString::fromLatin1(format).toLower());
        QSet<QString> set;
        for (const char *each : {"jpg", "jpeg", "png", "heic", "heif", "webp", "gif", "tif", "tiff", "bmp", "avif", "jxl",
                                 "dng", "cr2", "cr3", "nef", "arw", "raf", "orf", "rw2"}) {
            if (readable.contains(QLatin1String(each)))
                set.insert(QLatin1String(each));
        }
        if (Video::available()) {
            for (const QString &each : Video::kinds())
                set.insert(each);
        }
        return set;
    }();
    return set;
}

bool earlier(const Photo &a, const Photo &b)
{
    return a.taken != b.taken ? a.taken < b.taken : a.path < b.path;
}

// What the file says of itself. False where it is no picture after all.
bool read(Photo &photo, const QFileInfo &info)
{
    const QDateTime born = info.birthTime();
    photo.added = born.isValid() ? born.toMSecsSinceEpoch() : photo.modified;
    if (Video::is(photo.path)) {
        Video::Facts facts;
        if (!Video::probe(photo.path, facts))
            return false;
        photo.width = facts.width;
        photo.height = facts.height;
        photo.duration = facts.duration;
        photo.taken = facts.taken > 0 ? facts.taken : photo.modified;
        return true;
    }
    QImageReader reader(photo.path);
    if (!reader.canRead())
        return false;
    QSize size = reader.size();
    if (reader.transformation() & QImageIOHandler::TransformationRotate90)
        size.transpose();
    photo.width = std::max(0, size.width());
    photo.height = std::max(0, size.height());
    const qint64 taken = Shot::taken(photo.path);
    photo.taken = taken > 0 ? taken : photo.modified;
    return true;
}

// A name not yet taken in a folder: "a.jpg", then "a 2.jpg".
QString unique(const QString &folder, const QString &name)
{
    const QFileInfo wanted(name);
    QString path = folder + QLatin1Char('/') + name;
    for (int n = 2; QFileInfo::exists(path); ++n) {
        path = folder + QLatin1Char('/') + wanted.completeBaseName() + QLatin1Char(' ') + QString::number(n)
            + (wanted.suffix().isEmpty() ? QString() : QLatin1Char('.') + wanted.suffix());
    }
    return path;
}

// A copy that keeps the file's time (an undated picture is placed by it).
bool copyKeeping(const QString &from, const QString &to)
{
    if (!QFile::copy(from, to))
        return false;
    QFile made(to);
    if (made.open(QIODevice::ReadWrite))
        made.setFileTime(QFileInfo(from).lastModified(), QFileDevice::FileModificationTime);
    return true;
}

// "2.1 MB", as a Mac counts (a thousand bytes to the KB).
QString bytes(qint64 count)
{
    if (count < 1000)
        return QStringLiteral("%1 bytes").arg(count);
    if (count < 1000 * 1000)
        return QStringLiteral("%1 KB").arg(qRound(count / 1000.0));
    if (count < 1000LL * 1000 * 1000)
        return QStringLiteral("%1 MB").arg(QString::number(count / 1e6, 'f', 1));
    return QStringLiteral("%1 GB").arg(QString::number(count / 1e9, 'f', 2));
}

QString kindName(const QString &suffix)
{
    static const QHash<QString, QString> names = {
        {QStringLiteral("jpg"), QStringLiteral("JPEG")}, {QStringLiteral("jpeg"), QStringLiteral("JPEG")},
        {QStringLiteral("heic"), QStringLiteral("HEIF")}, {QStringLiteral("heif"), QStringLiteral("HEIF")},
        {QStringLiteral("tif"), QStringLiteral("TIFF")}, {QStringLiteral("tiff"), QStringLiteral("TIFF")},
        {QStringLiteral("webp"), QStringLiteral("WebP")}, {QStringLiteral("jxl"), QStringLiteral("JPEG XL")},
        {QStringLiteral("dng"), QStringLiteral("RAW")}, {QStringLiteral("cr2"), QStringLiteral("RAW")},
        {QStringLiteral("cr3"), QStringLiteral("RAW")}, {QStringLiteral("nef"), QStringLiteral("RAW")},
        {QStringLiteral("arw"), QStringLiteral("RAW")}, {QStringLiteral("raf"), QStringLiteral("RAW")},
        {QStringLiteral("orf"), QStringLiteral("RAW")}, {QStringLiteral("rw2"), QStringLiteral("RAW")},
        {QStringLiteral("mp4"), QStringLiteral("MPEG-4")}, {QStringLiteral("m4v"), QStringLiteral("MPEG-4")},
        {QStringLiteral("mov"), QStringLiteral("QuickTime")}, {QStringLiteral("mkv"), QStringLiteral("Matroska")},
        {QStringLiteral("webm"), QStringLiteral("WebM")}, {QStringLiteral("mpg"), QStringLiteral("MPEG")},
        {QStringLiteral("mpeg"), QStringLiteral("MPEG")}, {QStringLiteral("ogv"), QStringLiteral("Ogg")},
    };
    const QString lower = suffix.toLower();
    return names.value(lower, lower.toUpper());
}

// The picture at path a quarter turn, in its place: a JPEG's blocks
// turned as they are where its sides are whole blocks (jpegtran; nothing
// decoded, the camera's notes kept), else read and written again whole.
bool turnWhole(const QString &path, bool left)
{
    const QFileInfo info(path);
    const QString suffix = info.suffix().toLower();
    static const QHash<QString, QByteArray> formats = {{QStringLiteral("jpg"), "jpeg"}, {QStringLiteral("jpeg"), "jpeg"},
                                                       {QStringLiteral("png"), "png"},  {QStringLiteral("tif"), "tiff"},
                                                       {QStringLiteral("tiff"), "tiff"}, {QStringLiteral("bmp"), "bmp"},
                                                       {QStringLiteral("webp"), "webp"}};
    const QByteArray format = formats.value(suffix);
    if (format.isEmpty() || !QImageWriter::supportedImageFormats().contains(format))
        return false;
    const QString made = info.absolutePath() + QStringLiteral("/.") + info.fileName() + QStringLiteral(".turning");
    QFile::remove(made);
    bool ok = false;
    if (format == "jpeg") {
        ok = QProcess::execute(QStringLiteral("jpegtran"), {QStringLiteral("-rotate"), left ? QStringLiteral("270") : QStringLiteral("90"),
                                                             QStringLiteral("-copy"), QStringLiteral("all"), QStringLiteral("-perfect"),
                                                             QStringLiteral("-outfile"), made, path}) == 0
            && QFileInfo(made).size() > 0;
    }
    if (!ok) {
        QImageReader reader(path);
        reader.setAutoTransform(true);
        const QImage picture = reader.read();
        if (picture.isNull())
            return false;
        QFile::remove(made);
        QImageWriter writer(made, format);
        if (format == "jpeg")
            writer.setQuality(95);
        if (!writer.write(picture.transformed(QTransform().rotate(left ? -90 : 90)))) {
            QFile::remove(made);
            return false;
        }
    }
    QFile::setPermissions(made, info.permissions());
    if (std::rename(QFile::encodeName(made).constData(), QFile::encodeName(path).constData()) != 0) {
        QFile::remove(made);
        return false;
    }
    return true;
}
}

Library::Library(const QString &root, bool own)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    kinds();
    m_root = QDir(root).absolutePath();
    if (own) {
        m_kept = m_root + QStringLiteral("/.photos/library.json");
        m_cache = m_root + QStringLiteral("/.photos/cache");
    } else {
        m_kept = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation) + QStringLiteral("/ambrosia/photos/library.json");
        m_cache = QStandardPaths::writableLocation(QStandardPaths::GenericCacheLocation) + QStringLiteral("/ambrosia/photos");
    }
    QDir().mkpath(QFileInfo(m_kept).absolutePath());
    QDir().mkpath(m_cache);
    load();
    // What was known when last here shows at once; the walk puts it right.
    loadIndex();
    m_settle.setSingleShot(true);
    m_settle.setInterval(700);
    connect(&m_settle, &QTimer::timeout, this, &Library::rescan);
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [this] { m_settle.start(); });
    m_scanning = true;
    rescan();
}

Library::~Library()
{
    // A walk under way stops at its next file.
    ++*m_walk;
    QThreadPool::globalInstance()->waitForDone(3000);
    s_instance = nullptr;
}

Library *Library::create(QQmlEngine *, QJSEngine *)
{
    return s_instance;
}

QString Library::keyOf(const Photo &photo)
{
    return QString::number(photo.modified) + QLatin1Char('/')
        + QString::fromLatin1(photo.path.toUtf8().toBase64(QByteArray::Base64UrlEncoding | QByteArray::OmitTrailingEquals));
}

// ---- what is kept ----

void Library::load()
{
    QFile file(m_kept);
    if (!file.open(QIODevice::ReadOnly))
        return;
    const QJsonObject kept = QJsonDocument::fromJson(file.readAll()).object();
    for (const QJsonValue each : kept.value(QLatin1String("favorites")).toArray())
        m_favorites.insert(each.toString());
    for (const QJsonValue each : kept.value(QLatin1String("hidden")).toArray())
        m_hidden.insert(each.toString());
    const QJsonObject titles = kept.value(QLatin1String("titles")).toObject();
    for (auto it = titles.begin(); it != titles.end(); ++it)
        m_titles.insert(it.key(), it.value().toString());
    for (const QJsonValue each : kept.value(QLatin1String("albums")).toArray()) {
        const QJsonObject said = each.toObject();
        Album album{said.value(QLatin1String("id")).toString(), said.value(QLatin1String("name")).toString(), {}};
        for (const QJsonValue photo : said.value(QLatin1String("photos")).toArray())
            album.photos.append(photo.toString());
        if (!album.id.isEmpty())
            m_albums.append(album);
    }
}

void Library::save() const
{
    QJsonObject kept;
    QStringList favorites(m_favorites.begin(), m_favorites.end()), hidden(m_hidden.begin(), m_hidden.end());
    favorites.sort();
    hidden.sort();
    kept.insert(QLatin1String("favorites"), QJsonArray::fromStringList(favorites));
    kept.insert(QLatin1String("hidden"), QJsonArray::fromStringList(hidden));
    QJsonObject titles;
    for (auto it = m_titles.begin(); it != m_titles.end(); ++it)
        titles.insert(it.key(), it.value());
    kept.insert(QLatin1String("titles"), titles);
    QJsonArray albums;
    for (const Album &album : m_albums) {
        albums.append(QJsonObject{{QLatin1String("id"), album.id},
                                  {QLatin1String("name"), album.name},
                                  {QLatin1String("photos"), QJsonArray::fromStringList(album.photos)}});
    }
    kept.insert(QLatin1String("albums"), albums);
    QSaveFile file(m_kept);
    if (file.open(QIODevice::WriteOnly)) {
        file.write(QJsonDocument(kept).toJson());
        file.commit();
    }
}

void Library::loadIndex()
{
    QFile file(m_cache + QStringLiteral("/index.json"));
    if (!file.open(QIODevice::ReadOnly))
        return;
    const QJsonObject said = QJsonDocument::fromJson(file.readAll()).object();
    if (said.value(QLatin1String("version")).toInt() != 1 || said.value(QLatin1String("root")).toString() != m_root)
        return;
    const QJsonArray photos = said.value(QLatin1String("photos")).toArray();
    m_photos.reserve(photos.size());
    for (const QJsonValue each : photos) {
        const QJsonArray row = each.toArray();
        if (row.size() < 7)
            continue;
        Photo photo;
        photo.path = row.at(0).toString();
        photo.modified = qint64(row.at(1).toDouble());
        photo.size = qint64(row.at(2).toDouble());
        photo.taken = qint64(row.at(3).toDouble());
        photo.added = qint64(row.at(4).toDouble());
        photo.width = row.at(5).toInt();
        photo.height = row.at(6).toInt();
        // (Rows written before there were films have no length.)
        photo.duration = row.size() > 7 ? qint64(row.at(7).toDouble()) : 0;
        m_photos.append(photo);
    }
    std::sort(m_photos.begin(), m_photos.end(), earlier);
    for (int i = 0; i < m_photos.size(); ++i)
        m_rows.insert(m_photos.at(i).path, i);
}

void Library::saveIndex() const
{
    QJsonArray photos;
    for (const Photo &photo : m_photos) {
        photos.append(QJsonArray{photo.path, double(photo.modified), double(photo.size), double(photo.taken), double(photo.added),
                                 photo.width, photo.height, double(photo.duration)});
    }
    QSaveFile file(m_cache + QStringLiteral("/index.json"));
    if (file.open(QIODevice::WriteOnly)) {
        file.write(QJsonDocument(QJsonObject{{QLatin1String("version"), 1}, {QLatin1String("root"), m_root}, {QLatin1String("photos"), photos}})
                       .toJson(QJsonDocument::Compact));
        file.commit();
    }
}

// ---- the walk ----

void Library::rescan()
{
    if (m_walking) {
        m_again = true;
        return;
    }
    m_walking = true;
    const int mine = ++*m_walk;
    QHash<QString, Photo> known;
    known.reserve(m_photos.size());
    for (const Photo &photo : m_photos)
        known.insert(photo.path, photo);
    const QString root = m_root;
    const auto walk = m_walk;
    const QPointer<Library> self(this);
    QThreadPool::globalInstance()->start([=] {
        QList<Photo> found;
        QStringList folders{root};
        QElapsedTimer since;
        since.start();
        bool fresh = false;
        const auto say = [&](bool done) {
            QList<Photo> sorted = found;
            std::sort(sorted.begin(), sorted.end(), earlier);
            QMetaObject::invokeMethod(qApp, [self, sorted, folders, done, walk, mine] {
                if (self && *walk == mine)
                    self->take(sorted, folders, done);
            }, Qt::QueuedConnection);
        };
        QDirIterator all(root, QDir::Files | QDir::Dirs | QDir::NoDotAndDotDot, QDirIterator::Subdirectories);
        while (all.hasNext()) {
            if (*walk != mine)
                return;
            const QFileInfo info = all.nextFileInfo();
            if (info.isDir()) {
                folders.append(info.filePath());
                continue;
            }
            if (!kinds().contains(info.suffix().toLower()))
                continue;
            Photo photo;
            photo.path = info.filePath();
            photo.modified = info.lastModified().toMSecsSinceEpoch();
            photo.size = info.size();
            const auto was = known.constFind(photo.path);
            if (was != known.constEnd() && was->modified == photo.modified && was->size == photo.size) {
                photo = *was;
            } else {
                if (!read(photo, info))
                    continue;
                fresh = true;
            }
            found.append(photo);
            // A long first walk shows what it has as it goes.
            if (fresh && since.elapsed() > 400) {
                say(false);
                since.restart();
                fresh = false;
            }
        }
        say(true);
    });
}

void Library::take(const QList<Photo> &found, const QStringList &folders, bool done)
{
    if (found != m_photos) {
        m_photos = found;
        m_rows.clear();
        m_rows.reserve(m_photos.size());
        for (int i = 0; i < m_photos.size(); ++i)
            m_rows.insert(m_photos.at(i).path, i);
        m_indexStale = true;
        tell(true);
    }
    if (!done)
        return;
    m_walking = false;
    if (m_scanning) {
        m_scanning = false;
        Q_EMIT scanningChanged();
    }
    // (Once a session, and whenever the pictures changed.)
    if (m_indexStale || !m_swept) {
        m_swept = true;
        sweep();
    }
    if (m_indexStale) {
        m_indexStale = false;
        saveIndex();
    }
    QStringList watched = m_watcher.directories(), wanted = folders;
    watched.sort();
    wanted.sort();
    if (watched != wanted) {
        if (!watched.isEmpty())
            m_watcher.removePaths(watched);
        m_watcher.addPaths(wanted);
    }
    if (m_again) {
        m_again = false;
        rescan();
    }
}

void Library::sweep() const
{
    const QList<Photo> photos = m_photos;
    const QString kept = m_cache + QStringLiteral("/thumbs");
    QThreadPool::globalInstance()->start([photos, kept] {
        QSet<QString> wanted;
        wanted.reserve(photos.size());
        for (const Photo &photo : photos)
            wanted.insert(Thumbs::nameOf(photo.path, QString::number(photo.modified)));
        // (One being written is left alone; one left half-written is not.)
        const QDateTime stale = QDateTime::currentDateTime().addSecs(-600);
        const QStringList sizes = QDir(kept).entryList(QDir::Dirs | QDir::NoDotAndDotDot);
        for (const QString &size : sizes) {
            QDirIterator all(kept + QLatin1Char('/') + size, QDir::Files);
            while (all.hasNext()) {
                const QFileInfo info = all.nextFileInfo();
                const bool making = info.suffix() == QLatin1String("tmp");
                if (making ? info.lastModified() < stale : !wanted.contains(info.fileName()))
                    QFile::remove(info.filePath());
            }
        }
    });
}

void Library::setRoot(const QString &path)
{
    const QString root = QDir(path).absolutePath();
    if (root == m_root || !QFileInfo(root).isDir())
        return;
    m_root = root;
    // (A walk of the old folder says nothing more.)
    ++*m_walk;
    m_walking = false;
    m_again = false;
    m_photos.clear();
    m_rows.clear();
    m_scanning = true;
    Q_EMIT scanningChanged();
    Q_EMIT rootChanged();
    tell(true);
    rescan();
}

void Library::tell(bool all, const QStringList &paths)
{
    ++m_revision;
    for (Shelf *shelf : std::as_const(m_shelves)) {
        if (all || shelf->source() == QLatin1String("favorites"))
            shelf->refill();
        else
            shelf->retell(paths);
    }
    Q_EMIT changed();
}

// ---- what a row holds ----

bool Library::holds(const QString &source, const Photo &photo) const
{
    const bool hidden = m_hidden.contains(photo.path);
    if (source == QLatin1String("hidden"))
        return hidden;
    if (hidden)
        return false;
    if (source == QLatin1String("library"))
        return true;
    if (source == QLatin1String("favorites"))
        return m_favorites.contains(photo.path);
    if (source == QLatin1String("recents"))
        return photo.added >= QDateTime::currentMSecsSinceEpoch() - 30LL * 24 * 3600 * 1000;
    if (source == QLatin1String("videos"))
        return photo.duration > 0;
    if (source == QLatin1String("screenshots")) {
        return photo.path.section(QLatin1Char('/'), -1).startsWith(QLatin1String("screenshot"), Qt::CaseInsensitive)
            || photo.path.contains(QLatin1String("/Screenshots/"), Qt::CaseInsensitive);
    }
    // (A folder's pictures, and those of the folders inside it.)
    if (source.startsWith(QLatin1String("folder:")))
        return photo.path.size() > source.size() - 7 && photo.path.at(source.size() - 7) == QLatin1Char('/') && photo.path.startsWith(QStringView(source).mid(7));
    if (source.startsWith(QLatin1String("album:"))) {
        const Album *which = album(source.mid(6));
        return which && which->photos.contains(photo.path);
    }
    return false;
}

int Library::countOf(const QString &source) const
{
    if (source.startsWith(QLatin1String("album:"))) {
        // (By the album's own list: not every picture asked of it.)
        const Album *which = album(source.mid(6));
        int count = 0;
        if (which) {
            for (const QString &path : which->photos) {
                if (m_rows.contains(path) && !m_hidden.contains(path))
                    ++count;
            }
        }
        return count;
    }
    int count = 0;
    for (const Photo &photo : m_photos) {
        if (holds(source, photo))
            ++count;
    }
    return count;
}

QVariantList Library::albums() const
{
    QVariantList list;
    for (const Album &album : m_albums) {
        int count = 0;
        QString cover;
        for (const QString &path : album.photos) {
            const int at = m_rows.value(path, -1);
            if (at < 0 || m_hidden.contains(path))
                continue;
            if (count++ == 0)
                cover = keyOf(m_photos.at(at));
        }
        list.append(QVariantMap{{QStringLiteral("id"), album.id}, {QStringLiteral("name"), album.name},
                                {QStringLiteral("count"), count}, {QStringLiteral("cover"), cover}});
    }
    return list;
}

QVariantList Library::folders() const
{
    // Every folder under the pictures folder with a picture somewhere in
    // it, a folder before what is inside it, by name whatever the case
    // (the key: the path in small letters, its strokes the lowest sign).
    struct Folder {
        QString path;
        int count = 0;
    };
    QMap<QString, Folder> found;
    for (const Photo &photo : m_photos) {
        if (m_hidden.contains(photo.path))
            continue;
        QString folder = photo.path.left(photo.path.lastIndexOf(QLatin1Char('/')));
        while (folder.size() > m_root.size() && folder.startsWith(m_root)) {
            Folder &entry = found[folder.toLower().replace(QLatin1Char('/'), QChar(1))];
            entry.path = folder;
            ++entry.count;
            folder.truncate(folder.lastIndexOf(QLatin1Char('/')));
        }
    }
    QVariantList list;
    for (const Folder &folder : std::as_const(found)) {
        list.append(QVariantMap{{QStringLiteral("path"), folder.path},
                                {QStringLiteral("name"), folder.path.section(QLatin1Char('/'), -1)},
                                {QStringLiteral("depth"), int(folder.path.mid(m_root.size() + 1).count(QLatin1Char('/')))},
                                {QStringLiteral("count"), folder.count}});
    }
    return list;
}

// ---- changes ----

void Library::setFavorite(const QStringList &paths, bool on)
{
    QStringList changed;
    for (const QString &path : paths) {
        if (on == m_favorites.contains(path))
            continue;
        on ? void(m_favorites.insert(path)) : void(m_favorites.remove(path));
        changed.append(path);
    }
    if (changed.isEmpty())
        return;
    save();
    tell(false, changed);
}

void Library::setHidden(const QStringList &paths, bool on)
{
    bool any = false;
    for (const QString &path : paths) {
        if (on == m_hidden.contains(path))
            continue;
        on ? void(m_hidden.insert(path)) : void(m_hidden.remove(path));
        any = true;
    }
    if (!any)
        return;
    save();
    tell(true);
}

void Library::setTitle(const QString &path, const QString &title)
{
    const QString said = title.trimmed();
    if (said == m_titles.value(path))
        return;
    said.isEmpty() ? void(m_titles.remove(path)) : void(m_titles.insert(path, said));
    save();
    tell(true);
}

const Library::Album *Library::album(const QString &id) const
{
    for (const Album &album : m_albums) {
        if (album.id == id)
            return &album;
    }
    return nullptr;
}

Library::Album *Library::album(const QString &id)
{
    return const_cast<Album *>(std::as_const(*this).album(id));
}

QString Library::newAlbum(const QString &name, const QStringList &paths)
{
    Album made{QUuid::createUuid().toString(QUuid::WithoutBraces).left(8), name.trimmed(), {}};
    for (const QString &path : paths) {
        if (!made.photos.contains(path))
            made.photos.append(path);
    }
    m_albums.append(made);
    save();
    tell(true);
    return made.id;
}

void Library::renameAlbum(const QString &id, const QString &name)
{
    Album *which = album(id);
    if (!which || name.trimmed().isEmpty() || which->name == name.trimmed())
        return;
    which->name = name.trimmed();
    save();
    tell(true);
}

void Library::deleteAlbum(const QString &id)
{
    const qsizetype before = m_albums.size();
    m_albums.removeIf([&](const Album &album) { return album.id == id; });
    if (m_albums.size() == before)
        return;
    save();
    tell(true);
}

void Library::addToAlbum(const QString &id, const QStringList &paths)
{
    Album *which = album(id);
    if (!which)
        return;
    bool any = false;
    for (const QString &path : paths) {
        if (which->photos.contains(path))
            continue;
        which->photos.append(path);
        any = true;
    }
    if (!any)
        return;
    save();
    tell(true);
}

void Library::removeFromAlbum(const QString &id, const QStringList &paths)
{
    Album *which = album(id);
    if (!which)
        return;
    const qsizetype before = which->photos.size();
    which->photos.removeIf([&](const QString &path) { return paths.contains(path); });
    if (which->photos.size() == before)
        return;
    save();
    tell(true);
}

QString Library::albumName(const QString &id) const
{
    const Album *which = album(id);
    return which ? which->name : QString();
}

int Library::trash(const QStringList &paths)
{
    int gone = 0;
    for (const QString &path : paths) {
        if (!QFile::moveToTrash(path))
            continue;
        ++gone;
        // Nothing is kept about a picture that is no longer here.
        m_favorites.remove(path);
        m_hidden.remove(path);
        m_titles.remove(path);
        for (Album &album : m_albums)
            album.photos.removeAll(path);
    }
    if (gone > 0) {
        save();
        // At once, not when the walk has seen it: the grid closes up.
        QList<Photo> left;
        left.reserve(m_photos.size());
        for (const Photo &photo : std::as_const(m_photos)) {
            if (!paths.contains(photo.path) || QFileInfo::exists(photo.path))
                left.append(photo);
        }
        m_photos = left;
        m_rows.clear();
        for (int i = 0; i < m_photos.size(); ++i)
            m_rows.insert(m_photos.at(i).path, i);
        m_indexStale = true;
        tell(true);
        rescan();
    }
    return gone;
}

int Library::rotate(const QStringList &paths, bool left)
{
    int turned = 0;
    for (const QString &path : paths) {
        const QDateTime was = QFileInfo(path).lastModified();
        if (!Shot::turn(path, left) && !turnWhole(path, left))
            continue;
        ++turned;
        // The file's time a second on: a picture with no date of its own
        // keeps its place among the others, and is seen to have changed.
        QFile file(path);
        if (file.open(QIODevice::ReadWrite))
            file.setFileTime(was.addSecs(1), QFileDevice::FileModificationTime);
    }
    if (turned > 0)
        rescan();
    return turned;
}

void Library::copy(const QStringList &paths)
{
    if (paths.isEmpty())
        return;
    auto *mime = new QMimeData;
    QList<QUrl> urls;
    for (const QString &path : paths)
        urls.append(QUrl::fromLocalFile(path));
    mime->setUrls(urls);
    if (paths.size() == 1) {
        QImageReader reader(paths.first());
        reader.setAutoTransform(true);
        const QImage picture = reader.read();
        if (!picture.isNull())
            mime->setImageData(picture);
    }
    QGuiApplication::clipboard()->setMimeData(mime);
}

QStringList Library::addresses(const QStringList &paths) const
{
    QStringList all;
    all.reserve(paths.size());
    for (const QString &path : paths)
        all.append(QUrl::fromLocalFile(path).toString(QUrl::FullyEncoded));
    return all;
}

void Library::bringIn(const QList<QUrl> &files)
{
    const QString root = m_root;
    const QPointer<Library> self(this);
    QThreadPool::globalInstance()->start([=] {
        QStringList sources;
        for (const QUrl &url : files) {
            const QFileInfo info(url.isLocalFile() ? url.toLocalFile() : url.toString());
            if (info.isDir()) {
                QDirIterator inside(info.filePath(), QDir::Files, QDirIterator::Subdirectories);
                while (inside.hasNext())
                    sources.append(inside.next());
            } else if (info.isFile()) {
                sources.append(info.filePath());
            }
        }
        const QString folder = root + QStringLiteral("/Imports");
        int count = 0;
        for (const QString &source : std::as_const(sources)) {
            // (What is already under the pictures folder is in the library.)
            if (!kinds().contains(QFileInfo(source).suffix().toLower()) || source.startsWith(root + QLatin1Char('/')))
                continue;
            QDir().mkpath(folder);
            if (copyKeeping(source, unique(folder, QFileInfo(source).fileName())))
                ++count;
        }
        QMetaObject::invokeMethod(qApp, [self, count] {
            if (!self)
                return;
            if (count > 0)
                self->rescan();
            Q_EMIT self->brought(count);
        }, Qt::QueuedConnection);
    });
}

int Library::sendOut(const QStringList &paths, const QUrl &folder)
{
    const QString to = folder.isLocalFile() ? folder.toLocalFile() : folder.toString();
    if (!QFileInfo(to).isDir())
        return 0;
    int count = 0;
    for (const QString &path : paths) {
        if (copyKeeping(path, unique(to, QFileInfo(path).fileName())))
            ++count;
    }
    return count;
}

QVariantMap Library::info(const QString &path) const
{
    const QFileInfo file(path);
    if (!file.isFile())
        return {};
    QVariantMap info = Shot::values(path);
    info.insert(QStringLiteral("path"), path);
    info.insert(QStringLiteral("name"), file.fileName());
    info.insert(QStringLiteral("folder"), file.absolutePath());
    info.insert(QStringLiteral("title"), m_titles.value(path));
    info.insert(QStringLiteral("bytes"), bytes(file.size()));
    info.insert(QStringLiteral("kind"), kindName(file.suffix()));
    const int at = m_rows.value(path, -1);
    if (at >= 0) {
        const Photo &photo = m_photos.at(at);
        info.insert(QStringLiteral("taken"), double(photo.taken));
        info.insert(QStringLiteral("width"), photo.width);
        info.insert(QStringLiteral("height"), photo.height);
        info.insert(QStringLiteral("duration"), double(photo.duration));
        info.insert(QStringLiteral("favorite"), m_favorites.contains(path));
    }
    return info;
}

// ---- a shelf ----

Shelf::Shelf(QObject *parent)
    : QAbstractListModel(parent)
{
    if (Library *library = Library::instance()) {
        library->enlist(this);
        refill();
    }
}

Shelf::~Shelf()
{
    if (Library *library = Library::instance())
        library->delist(this);
}

void Shelf::setSource(const QString &source)
{
    if (source == m_source)
        return;
    m_source = source;
    Q_EMIT sourceChanged();
    refill();
}

void Shelf::setQuery(const QString &query)
{
    if (query == m_query)
        return;
    m_query = query;
    Q_EMIT queryChanged();
    refill();
}

const Photo *Shelf::photo(int row) const
{
    const Library *library = Library::instance();
    if (!library || row < 0 || row >= m_rows.size())
        return nullptr;
    const int at = m_rows.at(row);
    return at >= 0 && at < library->photos().size() ? &library->photos().at(at) : nullptr;
}

void Shelf::refill()
{
    const Library *library = Library::instance();
    if (!library)
        return;
    const QList<Photo> &all = library->photos();
    const QStringList words = m_query.toLower().split(QLatin1Char(' '), Qt::SkipEmptyParts);
    const QLocale english(QLocale::English);
    QList<int> rows;
    int videos = 0;
    for (int i = 0; i < all.size(); ++i) {
        const Photo &photo = all.at(i);
        if (!library->holds(m_source, photo))
            continue;
        if (!words.isEmpty()) {
            // A picture is found by its name, its title, its folder's
            // name, and the month and year it was taken.
            const QDate day = QDateTime::fromMSecsSinceEpoch(photo.taken).date();
            const QString said = (photo.path.section(QLatin1Char('/'), -2) + QLatin1Char(' ') + library->title(photo.path) + QLatin1Char(' ')
                                  + english.monthName(day.month()) + QLatin1Char(' ') + QString::number(day.year()))
                                     .toLower();
            bool fits = true;
            for (const QString &word : words) {
                if (!said.contains(word)) {
                    fits = false;
                    break;
                }
            }
            if (!fits)
                continue;
        }
        rows.append(i);
        if (photo.duration > 0)
            ++videos;
    }
    m_videos = videos;
    // Recently Saved: as they came, not as they were taken.
    if (m_source == QLatin1String("recents")) {
        std::stable_sort(rows.begin(), rows.end(), [&](int a, int b) { return all.at(a).added < all.at(b).added; });
    } else if (m_source.startsWith(QLatin1String("album:"))) {
        // (An album's are oldest first too: as the library's.)
    }
    // The same pictures as before, in the same places: nothing moves,
    // each only says itself again.
    bool same = rows.size() == m_rows.size() && rows.size() == m_at.size();
    if (same) {
        for (int row = 0; row < rows.size(); ++row) {
            if (m_at.value(all.at(rows.at(row)).path, -1) != row) {
                same = false;
                break;
            }
        }
    }
    if (same) {
        m_rows = rows;
        if (!rows.isEmpty())
            Q_EMIT dataChanged(index(0), index(int(rows.size()) - 1));
        return;
    }
    beginResetModel();
    m_rows = rows;
    m_at.clear();
    m_at.reserve(rows.size());
    for (int row = 0; row < rows.size(); ++row)
        m_at.insert(all.at(rows.at(row)).path, row);
    ++m_revision;
    endResetModel();
    Q_EMIT countChanged();
    Q_EMIT refilled();
}

void Shelf::retell(const QStringList &paths)
{
    for (const QString &path : paths) {
        const int row = m_at.value(path, -1);
        if (row >= 0)
            Q_EMIT dataChanged(index(row), index(row), {FavoriteRole});
    }
}

int Shelf::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : int(m_rows.size());
}

QHash<int, QByteArray> Shelf::roleNames() const
{
    return {{PathRole, "path"}, {KeyRole, "key"},   {StampRole, "stamp"},      {RatioRole, "ratio"},
            {FavoriteRole, "favorite"}, {NameRole, "name"}, {DurationRole, "duration"}};
}

QVariant Shelf::data(const QModelIndex &index, int role) const
{
    const Photo *which = photo(index.row());
    if (!which)
        return {};
    switch (role) {
    case PathRole: return which->path;
    case KeyRole: return Library::keyOf(*which);
    case StampRole: return double(which->taken);
    case RatioRole: return which->width > 0 && which->height > 0 ? double(which->width) / which->height : 1.0;
    case FavoriteRole: return Library::instance()->isFavorite(which->path);
    case NameRole: return which->path.section(QLatin1Char('/'), -1);
    case DurationRole: return double(which->duration);
    }
    return {};
}

QVariantMap Shelf::get(int row) const
{
    const Photo *which = photo(row);
    if (!which)
        return {};
    return {{QStringLiteral("path"), which->path},
            {QStringLiteral("key"), Library::keyOf(*which)},
            {QStringLiteral("stamp"), double(which->taken)},
            {QStringLiteral("ratio"), which->width > 0 && which->height > 0 ? double(which->width) / which->height : 1.0},
            {QStringLiteral("favorite"), Library::instance()->isFavorite(which->path)},
            {QStringLiteral("name"), which->path.section(QLatin1Char('/'), -1)},
            {QStringLiteral("width"), which->width},
            {QStringLiteral("height"), which->height},
            {QStringLiteral("duration"), double(which->duration)}};
}

int Shelf::videosAmong(const QStringList &paths) const
{
    int count = 0;
    for (const QString &path : paths) {
        const Photo *which = photo(m_at.value(path, -1));
        if (which && which->duration > 0)
            ++count;
    }
    return count;
}

QString Shelf::pathAt(int row) const
{
    const Photo *which = photo(row);
    return which ? which->path : QString();
}

double Shelf::stampAt(int row) const
{
    const Photo *which = photo(row);
    return which ? double(which->taken) : 0;
}

int Shelf::rowFrom(double stamp) const
{
    for (int row = 0; row < m_rows.size(); ++row) {
        const Photo *which = photo(row);
        if (which && double(which->taken) >= stamp)
            return row;
    }
    return int(m_rows.size()) - 1;
}

QStringList Shelf::paths(int from, int to) const
{
    QStringList list;
    for (int row = std::max(0, std::min(from, to)); row <= std::max(from, to) && row < m_rows.size(); ++row)
        list.append(pathAt(row));
    return list;
}

QVariantList Shelf::groups(bool byMonth) const
{
    const Library *library = Library::instance();
    QVariantList list;
    if (!library)
        return list;
    QString key;
    int first = 0, count = 0, favorite = -1, year = 0, month = 0;
    const auto close = [&] {
        if (count == 0)
            return;
        const Photo *cover = photo(favorite >= 0 ? favorite : first + count / 2);
        list.append(QVariantMap{{QStringLiteral("key"), key}, {QStringLiteral("year"), year}, {QStringLiteral("month"), month},
                                {QStringLiteral("count"), count}, {QStringLiteral("row"), first},
                                {QStringLiteral("stamp"), stampAt(first)},
                                {QStringLiteral("cover"), cover ? Library::keyOf(*cover) : QString()}});
    };
    for (int row = 0; row < m_rows.size(); ++row) {
        const Photo *which = photo(row);
        if (!which)
            continue;
        const QDate day = QDateTime::fromMSecsSinceEpoch(which->taken).date();
        const QString here = byMonth ? QStringLiteral("%1-%2").arg(day.year()).arg(day.month(), 2, 10, QLatin1Char('0')) : QString::number(day.year());
        if (here != key) {
            close();
            key = here;
            first = row;
            count = 0;
            favorite = -1;
            year = day.year();
            month = byMonth ? day.month() : 0;
        }
        ++count;
        if (favorite < 0 && library->isFavorite(which->path))
            favorite = row;
    }
    close();
    return list;
}
