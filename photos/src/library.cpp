#include "library.h"
#include "shot.h"
#include "thumbs.h"
#include "video.h"

#include <QClipboard>
#include <QColorSpace>
#include <QCoreApplication>
#include <QCryptographicHash>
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
#include <QJsonParseError>
#include <QLocale>
#include <QMarginsF>
#include <QMimeData>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPdfWriter>
#include <QPointer>
#include <QProcess>
#include <QQmlEngine>
#include <QSaveFile>
#include <QStandardPaths>
#include <QThreadPool>
#include <QTransform>
#include <QUuid>

#include <algorithm>
#include <bit>
#include <cerrno>
#include <cmath>
#include <cstdio>
#include <functional>
#include <sys/stat.h>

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
                                 "dng", "cr2", "cr3", "nef", "arw", "raf", "orf", "rw2", "pef", "srw", "3fr", "rwl"}) {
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
    for (int n = 2; (QFileInfo::exists(path) || QFileInfo(path).isSymLink()) && n < 10000; ++n) {
        path = folder + QLatin1Char('/') + wanted.completeBaseName() + QLatin1Char(' ') + QString::number(n)
            + (wanted.suffix().isEmpty() ? QString() : QLatin1Char('.') + wanted.suffix());
    }
    return path;
}

// A copy that keeps the file's time (an undated picture is placed by it).
bool copyKeeping(const QString &from, const QString &to)
{
    const QString tmp = to + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    if (!QFile::copy(from, tmp)) {
        QFile::remove(tmp);
        return false;
    }
    QFile made(tmp);
    if (made.open(QIODevice::ReadWrite))
        made.setFileTime(QFileInfo(from).lastModified(), QFileDevice::FileModificationTime);
    made.close();
    if (!QFile::rename(tmp, to)) {
        QFile::remove(tmp);
        return false;
    }
    return true;
}

// "2.1 MB", as a Mac counts (a thousand bytes to the KB).
QString bytes(qint64 count)
{
    if (count < 0)
        count = 0;
    if (count < 1000)
        return count == 1 ? QStringLiteral("1 byte") : QStringLiteral("%1 bytes").arg(count);
    if (count < 1000 * 1000)
        return QStringLiteral("%1 KB").arg(qRound(count / 1000.0));
    if (count < 1000LL * 1000 * 1000)
        return QStringLiteral("%1 MB").arg(QString::number(count / 1e6, 'f', 1));
    if (count < 1000LL * 1000 * 1000 * 1000)
        return QStringLiteral("%1 GB").arg(QString::number(count / 1e9, 'f', 2));
    return QStringLiteral("%1 TB").arg(QString::number(count / 1e12, 'f', 2));
}

QString kindName(const QString &suffix)
{
    static const QHash<QString, QString> names = {
        {QStringLiteral("jpg"), QStringLiteral("JPEG")}, {QStringLiteral("jpeg"), QStringLiteral("JPEG")},
        {QStringLiteral("png"), QStringLiteral("PNG")}, {QStringLiteral("gif"), QStringLiteral("GIF")},
        {QStringLiteral("bmp"), QStringLiteral("BMP")}, {QStringLiteral("avif"), QStringLiteral("AVIF")},
        {QStringLiteral("heic"), QStringLiteral("HEIF")}, {QStringLiteral("heif"), QStringLiteral("HEIF")},
        {QStringLiteral("tif"), QStringLiteral("TIFF")}, {QStringLiteral("tiff"), QStringLiteral("TIFF")},
        {QStringLiteral("webp"), QStringLiteral("WebP")}, {QStringLiteral("jxl"), QStringLiteral("JPEG XL")},
        {QStringLiteral("dng"), QStringLiteral("RAW")}, {QStringLiteral("cr2"), QStringLiteral("RAW")},
        {QStringLiteral("cr3"), QStringLiteral("RAW")}, {QStringLiteral("nef"), QStringLiteral("RAW")},
        {QStringLiteral("arw"), QStringLiteral("RAW")}, {QStringLiteral("raf"), QStringLiteral("RAW")},
        {QStringLiteral("orf"), QStringLiteral("RAW")}, {QStringLiteral("rw2"), QStringLiteral("RAW")},
        {QStringLiteral("pef"), QStringLiteral("RAW")}, {QStringLiteral("srw"), QStringLiteral("RAW")},
        {QStringLiteral("3fr"), QStringLiteral("RAW")}, {QStringLiteral("rwl"), QStringLiteral("RAW")},
        {QStringLiteral("mp4"), QStringLiteral("MPEG-4")}, {QStringLiteral("m4v"), QStringLiteral("MPEG-4")},
        {QStringLiteral("mov"), QStringLiteral("QuickTime")}, {QStringLiteral("mkv"), QStringLiteral("Matroska")},
        {QStringLiteral("webm"), QStringLiteral("WebM")}, {QStringLiteral("avi"), QStringLiteral("AVI")},
        {QStringLiteral("3gp"), QStringLiteral("3GPP")}, {QStringLiteral("mts"), QStringLiteral("AVCHD")},
        {QStringLiteral("m2ts"), QStringLiteral("AVCHD")}, {QStringLiteral("mpg"), QStringLiteral("MPEG")},
        {QStringLiteral("mpeg"), QStringLiteral("MPEG")}, {QStringLiteral("ogv"), QStringLiteral("Ogg")},
    };
    const QString lower = suffix.toLower();
    return names.value(lower, lower.toUpper());
}

bool spliceExportJpegMetadata(const QString &srcPath, const QString &dstPath);

bool runBoundedProcess(const QString &program, const QStringList &args, int timeoutMs = 60000,
                       const std::shared_ptr<std::atomic<bool>> &cancelFlag = nullptr)
{
    if (cancelFlag && cancelFlag->load())
        return false;
    QProcess proc;
    proc.start(program, args);
    if (!proc.waitForStarted(5000))
        return false;
    QElapsedTimer timer;
    timer.start();
    while (proc.state() != QProcess::NotRunning) {
        if (cancelFlag && cancelFlag->load()) {
            proc.kill();
            proc.waitForFinished(1000);
            return false;
        }
        const qint64 rem = qint64(timeoutMs) - timer.elapsed();
        if (rem <= 0) {
            proc.kill();
            proc.waitForFinished(1000);
            return false;
        }
        if (proc.waitForFinished(static_cast<int>(std::min<qint64>(50, rem))))
            break;
    }
    if (cancelFlag && cancelFlag->load())
        return false;
    return proc.exitStatus() == QProcess::NormalExit && proc.exitCode() == 0;
}

// The picture at path a quarter turn, in its place: a JPEG's blocks
// turned as they are where its sides are whole blocks (jpegtran; nothing
// decoded, the camera's notes kept), else read and written again whole.
bool turnWhole(const QString &path, bool left)
{
    const QFileInfo info(path);
    if (!info.isFile())
        return false;
    const QString suffix = info.suffix().toLower();
    static const QHash<QString, QByteArray> formats = {{QStringLiteral("jpg"), "jpeg"}, {QStringLiteral("jpeg"), "jpeg"},
                                                       {QStringLiteral("png"), "png"},  {QStringLiteral("tif"), "tiff"},
                                                       {QStringLiteral("tiff"), "tiff"}, {QStringLiteral("bmp"), "bmp"},
                                                       {QStringLiteral("webp"), "webp"}};
    const QByteArray format = formats.value(suffix);
    if (format.isEmpty() || !QImageWriter::supportedImageFormats().contains(format))
        return false;
    const QString made = info.absolutePath() + QStringLiteral("/.") + info.fileName()
        + QStringLiteral(".turning-") + QUuid::createUuid().toString(QUuid::Id128);
    QFile::remove(made);
    bool ok = false;
    if (format == "jpeg") {
        ok = runBoundedProcess(QStringLiteral("jpegtran"), {QStringLiteral("-rotate"), left ? QStringLiteral("270") : QStringLiteral("90"),
                                                            QStringLiteral("-copy"), QStringLiteral("all"), QStringLiteral("-perfect"),
                                                            QStringLiteral("-outfile"), made, path}, 30000)
            && QFileInfo(made).size() > 0;
    }
    if (!ok) {
        QImageReader reader(path);
        reader.setAutoTransform(true);
        const QSize imgSize = reader.size();
        if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                                  || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL))
            return false;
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
        if (format == "jpeg")
            spliceExportJpegMetadata(path, made);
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
    m_editPool.setMaxThreadCount(2);
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    kinds();
    m_root = QDir(root).absolutePath();
    if (own) {
        m_kept = m_root + QStringLiteral("/.photos/library.json");
        m_cache = m_root + QStringLiteral("/.photos/cache");
    } else {
        QString data = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
        if (data.isEmpty())
            data = QDir::homePath() + QStringLiteral("/.local/share");
        QString cache = QStandardPaths::writableLocation(QStandardPaths::GenericCacheLocation);
        if (cache.isEmpty())
            cache = QDir::homePath() + QStringLiteral("/.cache");
        m_kept = data + QStringLiteral("/ambrosia/photos/library.json");
        m_cache = cache + QStringLiteral("/ambrosia/photos");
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
    if (QClipboard *cb = QGuiApplication::clipboard())
        connect(cb, &QClipboard::dataChanged, this, &Library::releaseClipboardPins);
    m_scanning = true;
    rescan();
}

Library::~Library()
{
    // Cancel any active/queued export or edit jobs and wait for m_editPool cleanly
    // so the process never lingers without a window or leaves .making-* temp files.
    cancelAllJobsAndWait();
    // Clean up any deferred old cached renders no longer referenced by m_editFiles.
    const QSet<QString> liveValues(m_editFiles.cbegin(), m_editFiles.cend());
    for (const QString &p : std::as_const(m_deferredDeleteEdits)) {
        if (!liveValues.contains(p))
            QFile::remove(p);
    }
    m_clipboardPinnedFiles.clear();
    m_deferredDeleteEdits.clear();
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
    const QFileInfo fi(m_kept);
    if (!fi.exists()) {
        m_corrupt = false;
        reconcileEditFiles();
        return;
    }
    constexpr qint64 kMaxBytes = 32ll << 20;
    QFile file(m_kept);
    if (!fi.isFile() || fi.size() > kMaxBytes || !file.open(QIODevice::ReadOnly)) {
        m_corrupt = true;
        return;
    }
    const QByteArray raw = file.read(kMaxBytes + 1);
    if (raw.size() > kMaxBytes) {
        m_corrupt = true;
        return;
    }
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        m_corrupt = true;
        return;
    }
    m_corrupt = false;
    const QJsonObject kept = doc.object();
    for (const QJsonValue each : kept.value(QLatin1String("favorites")).toArray())
        m_favorites.insert(each.toString());
    for (const QJsonValue each : kept.value(QLatin1String("hidden")).toArray())
        m_hidden.insert(each.toString());
    const QJsonObject titles = kept.value(QLatin1String("titles")).toObject();
    for (auto it = titles.begin(); it != titles.end(); ++it)
        m_titles.insert(it.key(), it.value().toString());
    const QJsonObject captions = kept.value(QLatin1String("captions")).toObject();
    for (auto it = captions.begin(); it != captions.end(); ++it)
        m_captions.insert(it.key(), it.value().toString());
    const QJsonObject keywords = kept.value(QLatin1String("keywords")).toObject();
    for (auto it = keywords.begin(); it != keywords.end(); ++it) {
        QStringList list;
        for (const QJsonValue kw : it.value().toArray()) {
            const QString s = kw.toString().trimmed();
            if (!s.isEmpty() && !list.contains(s, Qt::CaseInsensitive))
                list.append(s);
        }
        if (!list.isEmpty())
            m_keywords.insert(it.key(), list);
    }
    const QJsonObject adjDates = kept.value(QLatin1String("adjustedDates")).toObject();
    for (auto it = adjDates.begin(); it != adjDates.end(); ++it) {
        const double v = it.value().toDouble(std::numeric_limits<double>::quiet_NaN());
        if (std::isfinite(v) && v >= -62135596800000.0 && v <= 253402300799000.0)
            m_adjustedDates.insert(it.key(), qint64(v));
    }
    for (const QJsonValue each : kept.value(QLatin1String("albums")).toArray()) {
        const QJsonObject said = each.toObject();
        Album album{said.value(QLatin1String("id")).toString(), said.value(QLatin1String("name")).toString(), {},
                    said.value(QLatin1String("folderId")).toString()};
        for (const QJsonValue photo : said.value(QLatin1String("photos")).toArray())
            album.photos.append(photo.toString());
        if (!album.id.isEmpty())
            m_albums.append(album);
    }
    for (const QJsonValue each : kept.value(QLatin1String("albumFolders")).toArray()) {
        const QJsonObject said = each.toObject();
        AlbumFolder af{said.value(QLatin1String("id")).toString(), said.value(QLatin1String("name")).toString()};
        if (!af.id.isEmpty())
            m_albumFolders.append(af);
    }
    for (const QJsonValue each : kept.value(QLatin1String("smartAlbums")).toArray()) {
        const QJsonObject said = each.toObject();
        SmartAlbum smart{
            said.value(QLatin1String("id")).toString(),
            said.value(QLatin1String("name")).toString(),
            said.value(QLatin1String("matchMode")).toString(QStringLiteral("all")),
            {},
        };
        for (const QJsonValue rVal : said.value(QLatin1String("rules")).toArray()) {
            const QJsonObject rObj = rVal.toObject();
            smart.rules.append(SmartRule{
                rObj.value(QLatin1String("field")).toString(),
                rObj.value(QLatin1String("op")).toString(),
                rObj.value(QLatin1String("value")).toString(),
            });
        }
        if (!smart.id.isEmpty())
            m_smartAlbums.append(smart);
    }
    const QJsonObject edits = kept.value(QLatin1String("edits")).toObject();
    for (auto it = edits.begin(); it != edits.end(); ++it) {
        if (it.value().isObject())
            m_edits.insert(it.key(), it.value().toObject().toVariantMap());
    }
    reconcileEditFiles();
}

namespace {
// Deterministic cache stem tying rendered edit output to BOTH the photo path AND
// the canonical edit params JSON so a crash between commitSave() and std::rename()
// during a re-edit never causes the old rendered picture to be bound as current.
QString editFileStem(const QString &photoPath, const QVariantMap &params)
{
    const QString pathHash = QString::fromLatin1(
        QCryptographicHash::hash(photoPath.toUtf8(), QCryptographicHash::Sha1).toHex());
    const QByteArray canonicalParams =
        QJsonDocument(QJsonObject::fromVariantMap(params)).toJson(QJsonDocument::Compact);
    const QString paramsHash = QString::fromLatin1(
        QCryptographicHash::hash(canonicalParams, QCryptographicHash::Sha1).toHex().left(16));
    return pathHash + QLatin1Char('-') + paramsHash;
}
} // namespace

void Library::reconcileEditFiles()
{
    m_editFiles.clear();
    m_renderingEdits.clear();
    m_editRenderErrors.clear();
    const QString dir = m_cache + QStringLiteral("/edits");
    const QDir editDir(dir);
    QSet<QString> expectedFiles;

    // 1. Bind ONLY already-rendered files whose filename matches BOTH photo path
    // and current params hash (fast stat only — never blocks startup with image
    // decoding/encoding if cache was cleared or a re-edit crashed mid-rename;
    // missing renders are rebuilt lazily off the main thread when first needed).
    for (auto it = m_edits.constBegin(); it != m_edits.constEnd(); ++it) {
        const QString &photoPath = it.key();
        const QString stem = editFileStem(photoPath, it.value());
        const QString pngPath = dir + QLatin1Char('/') + stem + QStringLiteral(".png");
        const QString jpgPath = dir + QLatin1Char('/') + stem + QStringLiteral(".jpg");
        if (QFileInfo(pngPath).isFile()) {
            m_editFiles.insert(photoPath, pngPath);
            expectedFiles.insert(QFileInfo(pngPath).fileName());
        } else if (QFileInfo(jpgPath).isFile()) {
            m_editFiles.insert(photoPath, jpgPath);
            expectedFiles.insert(QFileInfo(jpgPath).fileName());
        }
    }

    // 2. Clean up stale *.ambrosia-tmp-* files and orphan/superseded rendered files
    // (including old-params renders left behind by a crash during a re-edit or revertEdits),
    // while keeping any cached render still pinned on the clipboard.
    if (editDir.exists()) {
        const QFileInfoList entries = editDir.entryInfoList(QDir::Files | QDir::NoDotAndDotDot);
        for (const QFileInfo &entry : entries) {
            const QString name = entry.fileName();
            const QString abs = entry.absoluteFilePath();
            if (m_clipboardPinnedFiles.contains(abs))
                continue;
            if (name.contains(QStringLiteral(".ambrosia-tmp-")) || !expectedFiles.contains(name))
                QFile::remove(abs);
        }
    }
}

void Library::removeSupersededEditFile(const QString &path)
{
    if (path.isEmpty())
        return;
    if (m_clipboardPinnedFiles.contains(path)) {
        m_deferredDeleteEdits.insert(path);
        return;
    }
    QFile::remove(path);
}

void Library::releaseClipboardPins()
{
    if (m_settingClipboard)
        return;
    if (QClipboard *cb = QGuiApplication::clipboard()) {
        if (const QMimeData *cur = cb->mimeData()) {
            if (m_clipboardGen != 0
                && cur->data(QStringLiteral("application/x-ambrosia-photos-clip-id")) == QByteArray::number(m_clipboardGen)) {
                return;
            }
        }
    }
    const QSet<QString> liveValues(m_editFiles.cbegin(), m_editFiles.cend());
    const QSet<QString> toDelete = m_deferredDeleteEdits;
    m_clipboardPinnedFiles.clear();
    m_deferredDeleteEdits.clear();
    for (const QString &p : toDelete) {
        if (!liveValues.contains(p))
            QFile::remove(p);
    }
}

bool Library::save() const
{
    if (m_corrupt) {
        Q_EMIT const_cast<Library *>(this)->saveError(
            QStringLiteral("Couldn’t save Photos library: library.json is unreadable or corrupt and was left unchanged."));
        return false;
    }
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
    QJsonObject captions;
    for (auto it = m_captions.begin(); it != m_captions.end(); ++it)
        captions.insert(it.key(), it.value());
    kept.insert(QLatin1String("captions"), captions);
    QJsonObject keywords;
    for (auto it = m_keywords.begin(); it != m_keywords.end(); ++it)
        keywords.insert(it.key(), QJsonArray::fromStringList(it.value()));
    kept.insert(QLatin1String("keywords"), keywords);
    QJsonObject adjDates;
    for (auto it = m_adjustedDates.begin(); it != m_adjustedDates.end(); ++it)
        adjDates.insert(it.key(), double(it.value()));
    kept.insert(QLatin1String("adjustedDates"), adjDates);
    QJsonArray albums;
    for (const Album &album : m_albums) {
        QJsonObject obj{{QLatin1String("id"), album.id},
                        {QLatin1String("name"), album.name},
                        {QLatin1String("photos"), QJsonArray::fromStringList(album.photos)}};
        if (!album.folderId.isEmpty())
            obj.insert(QLatin1String("folderId"), album.folderId);
        albums.append(obj);
    }
    kept.insert(QLatin1String("albums"), albums);
    QJsonArray albumFolders;
    for (const AlbumFolder &af : m_albumFolders) {
        albumFolders.append(QJsonObject{{QLatin1String("id"), af.id}, {QLatin1String("name"), af.name}});
    }
    kept.insert(QLatin1String("albumFolders"), albumFolders);
    QJsonArray smartAlbums;
    for (const SmartAlbum &smart : m_smartAlbums) {
        QJsonArray rulesArr;
        for (const SmartRule &r : smart.rules) {
            rulesArr.append(QJsonObject{{QLatin1String("field"), r.field},
                                        {QLatin1String("op"), r.op},
                                        {QLatin1String("value"), r.value}});
        }
        smartAlbums.append(QJsonObject{{QLatin1String("id"), smart.id},
                                       {QLatin1String("name"), smart.name},
                                       {QLatin1String("matchMode"), smart.matchMode},
                                       {QLatin1String("rules"), rulesArr}});
    }
    kept.insert(QLatin1String("smartAlbums"), smartAlbums);
    QJsonObject editsObj;
    for (auto it = m_edits.begin(); it != m_edits.end(); ++it)
        editsObj.insert(it.key(), QJsonObject::fromVariantMap(it.value()));
    kept.insert(QLatin1String("edits"), editsObj);
    QSaveFile file(m_kept);
    if (!file.open(QIODevice::WriteOnly))
        return false;
    file.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    const QByteArray payload = QJsonDocument(kept).toJson();
    if (file.write(payload) != payload.size()) {
        file.cancelWriting();
        return false;
    }
    return file.commit();
}

bool Library::commitSave(const QString &what)
{
    if (save())
        return true;
    Q_EMIT saveError(QStringLiteral("Couldn\u2019t save %1. Check disk space and permissions.").arg(what));
    return false;
}

void Library::loadIndex()
{
    const QString indexPath = m_cache + QStringLiteral("/index.json");
    const QFileInfo fi(indexPath);
    QFile file(indexPath);
    if (!fi.isFile() || fi.size() > (64 << 20) || !file.open(QIODevice::ReadOnly))
        return;
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(file.read(64 << 20), &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject())
        return;
    const QJsonObject said = doc.object();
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
        if (auto it = m_adjustedDates.constFind(photo.path); it != m_adjustedDates.cend())
            photo.taken = it.value();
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
        file.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
        const QByteArray payload = QJsonDocument(QJsonObject{{QLatin1String("version"), 1}, {QLatin1String("root"), m_root}, {QLatin1String("photos"), photos}})
                                       .toJson(QJsonDocument::Compact);
        if (file.write(payload) == payload.size())
            file.commit();
        else
            file.cancelWriting();
    }
}

// ---- the walk ----

void Library::rescan()
{
    if (m_walking) {
        m_again = true;
        return;
    }
    const QFileInfo rootInfo(m_root);
    if (!rootInfo.exists() || !rootInfo.isDir() || !rootInfo.isReadable()) {
        if (m_scanning) {
            m_scanning = false;
            Q_EMIT scanningChanged();
        }
        const QString err = QStringLiteral("The library folder “%1” couldn’t be read.").arg(m_root);
        if (auto *app = QCoreApplication::instance()) {
            const QPointer<Library> self(this);
            QMetaObject::invokeMethod(app, [self, err] {
                if (self)
                    Q_EMIT self->rescanFinished(false, 0, err);
            }, Qt::QueuedConnection);
        } else {
            Q_EMIT rescanFinished(false, 0, err);
        }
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
            if (auto *app = QCoreApplication::instance()) {
                QMetaObject::invokeMethod(app, [self, sorted, folders, done, walk, mine] {
                    if (self && *walk == mine)
                        self->take(sorted, folders, done);
                }, Qt::QueuedConnection);
            }
        };
        QDirIterator all(root, QDir::Files | QDir::Dirs | QDir::NoDotAndDotDot | QDir::NoSymLinks, QDirIterator::Subdirectories);
        int scanned = 0;
        while (all.hasNext() && scanned < 200000) {
            if (*walk != mine)
                return;
            ++scanned;
            const QFileInfo info = all.nextFileInfo();
            if (info.isDir()) {
                folders.append(info.filePath());
                continue;
            }
            if (!info.isFile() || !kinds().contains(info.suffix().toLower()))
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
    QList<Photo> adjusted = found;
    if (!m_adjustedDates.isEmpty()) {
        bool touched = false;
        for (Photo &photo : adjusted) {
            if (auto it = m_adjustedDates.constFind(photo.path); it != m_adjustedDates.cend()) {
                photo.taken = it.value();
                touched = true;
            }
        }
        if (touched)
            std::sort(adjusted.begin(), adjusted.end(), earlier);
    }
    if (adjusted != m_photos) {
        m_photos = adjusted;
        m_rows.clear();
        m_rows.reserve(m_photos.size());
        for (int i = 0; i < m_photos.size(); ++i)
            m_rows.insert(m_photos.at(i).path, i);
        m_indexStale = true;
        recomputeDuplicates();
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
        return;
    }
    Q_EMIT rescanFinished(true, int(m_photos.size()), QString());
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
    if (source == QLatin1String("duplicates"))
        return m_duplicatePaths.contains(photo.path);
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
    if (source.startsWith(QLatin1String("smart:"))) {
        const SmartAlbum *which = smartAlbum(source.mid(6));
        return which && matchesSmartAlbum(*which, photo);
    }
    if (source.startsWith(QLatin1String("albumFolder:"))) {
        const QString fid = source.mid(12);
        for (const Album &a : m_albums) {
            if (a.folderId == fid && a.photos.contains(photo.path))
                return true;
        }
        return false;
    }
    return false;
}

bool Library::matchesRule(const SmartRule &rule, const Photo &photo) const
{
    const QString field = rule.field.trimmed().toLower();
    const QString op = rule.op.trimmed().toLower();
    const QString val = rule.value.trimmed().toLower();

    auto matchStr = [&](const QString &haystack) -> bool {
        const QString h = haystack.toLower();
        if (op == QLatin1String("is")) return h == val;
        if (op == QLatin1String("is not")) return h != val;
        if (op == QLatin1String("does not contain")) return val.isEmpty() || !h.contains(val);
        if (op == QLatin1String("begins with")) return h.startsWith(val);
        if (op == QLatin1String("ends with")) return h.endsWith(val);
        return val.isEmpty() || h.contains(val);
    };

    if (field == QLatin1String("photo")) {
        bool hit = false;
        if (val == QLatin1String("favorite")) hit = m_favorites.contains(photo.path);
        else if (val == QLatin1String("video")) hit = photo.duration > 0;
        else if (val == QLatin1String("photo")) hit = photo.duration == 0;
        else if (val == QLatin1String("screenshot")) {
            const QString fname = photo.path.section(QLatin1Char('/'), -1);
            hit = fname.startsWith(QLatin1String("screenshot"), Qt::CaseInsensitive)
                || fname.startsWith(QLatin1String("screen shot"), Qt::CaseInsensitive)
                || photo.path.contains(QLatin1String("/Screenshots/"), Qt::CaseInsensitive);
        } else if (val == QLatin1String("raw")) {
            hit = kindName(QFileInfo(photo.path).suffix()) == QLatin1String("RAW");
        } else if (val == QLatin1String("edited")) {
            hit = !m_edits.value(photo.path).isEmpty();
        } else if (val == QLatin1String("panorama")) {
            hit = photo.duration == 0 && photo.width > 0 && photo.height > 0 && photo.width >= photo.height * 2;
        } else if (val == QLatin1String("hidden")) hit = m_hidden.contains(photo.path);
        else hit = true;
        return (op == QLatin1String("is not") || op == QLatin1String("does not contain")) ? !hit : hit;
    }
    if (field == QLatin1String("keyword")) {
        const QStringList kws = m_keywords.value(photo.path);
        if (op == QLatin1String("is not") || op == QLatin1String("does not contain")) {
            for (const QString &k : kws) {
                if (op == QLatin1String("is not") ? (k.compare(val, Qt::CaseInsensitive) == 0) : k.contains(val, Qt::CaseInsensitive))
                    return false;
            }
            return true;
        }
        for (const QString &k : kws) {
            if (matchStr(k))
                return true;
        }
        return false;
    }
    if (field == QLatin1String("title"))
        return matchStr(m_titles.value(photo.path));
    if (field == QLatin1String("caption"))
        return matchStr(m_captions.value(photo.path));
    if (field == QLatin1String("filename"))
        return matchStr(photo.path.section(QLatin1Char('/'), -1));
    if (field == QLatin1String("date captured"))
        return matchStr(QDateTime::fromMSecsSinceEpoch(photo.taken).date().toString(Qt::ISODate));
    return matchStr(photo.path);
}

bool Library::matchesSmartAlbum(const SmartAlbum &smart, const Photo &photo) const
{
    if (smart.rules.isEmpty())
        return false;
    const bool any = smart.matchMode.compare(QLatin1String("any"), Qt::CaseInsensitive) == 0;
    for (const SmartRule &rule : smart.rules) {
        const bool ok = matchesRule(rule, photo);
        if (any && ok)
            return true;
        if (!any && !ok)
            return false;
    }
    return !any;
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
                                {QStringLiteral("folderId"), album.folderId},
                                {QStringLiteral("count"), count}, {QStringLiteral("cover"), cover}});
    }
    return list;
}

QVariantList Library::albumFolders() const
{
    QVariantList list;
    for (const AlbumFolder &af : m_albumFolders) {
        int albumCount = 0;
        for (const Album &a : m_albums) {
            if (a.folderId == af.id)
                ++albumCount;
        }
        list.append(QVariantMap{{QStringLiteral("id"), af.id},
                                {QStringLiteral("name"), af.name},
                                {QStringLiteral("count"), albumCount}});
    }
    return list;
}

QVariantList Library::smartAlbums() const
{
    QVariantList list;
    for (const SmartAlbum &smart : m_smartAlbums) {
        int count = 0;
        QString cover;
        for (const Photo &photo : m_photos) {
            if (m_hidden.contains(photo.path) || !matchesSmartAlbum(smart, photo))
                continue;
            if (count++ == 0)
                cover = keyOf(photo);
        }
        QVariantList rulesList;
        for (const SmartRule &r : smart.rules) {
            rulesList.append(QVariantMap{{QStringLiteral("field"), r.field},
                                         {QStringLiteral("op"), r.op},
                                         {QStringLiteral("value"), r.value}});
        }
        list.append(QVariantMap{{QStringLiteral("id"), smart.id},
                                {QStringLiteral("name"), smart.name},
                                {QStringLiteral("matchMode"), smart.matchMode},
                                {QStringLiteral("rules"), rulesList},
                                {QStringLiteral("count"), count},
                                {QStringLiteral("cover"), cover}});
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
    const QSet<QString> prev = m_favorites;
    QStringList changed;
    for (const QString &path : paths) {
        if (on == m_favorites.contains(path))
            continue;
        on ? void(m_favorites.insert(path)) : void(m_favorites.remove(path));
        changed.append(path);
    }
    if (changed.isEmpty())
        return;
    if (!commitSave(QStringLiteral("favorites"))) {
        m_favorites = prev;
        return;
    }
    tell(false, changed);
}

void Library::setHidden(const QStringList &paths, bool on)
{
    const QSet<QString> prev = m_hidden;
    bool any = false;
    for (const QString &path : paths) {
        if (on == m_hidden.contains(path))
            continue;
        on ? void(m_hidden.insert(path)) : void(m_hidden.remove(path));
        any = true;
    }
    if (!any)
        return;
    if (!commitSave(QStringLiteral("hidden photos"))) {
        m_hidden = prev;
        return;
    }
    recomputeDuplicates();
    tell(true);
}

void Library::setTitle(const QString &path, const QString &title)
{
    const QString said = title.trimmed();
    const bool had = m_titles.contains(path);
    const QString prev = m_titles.value(path);
    if (said == prev)
        return;
    said.isEmpty() ? void(m_titles.remove(path)) : void(m_titles.insert(path, said));
    if (!commitSave(QStringLiteral("title"))) {
        had ? void(m_titles.insert(path, prev)) : void(m_titles.remove(path));
        return;
    }
    tell(true);
}

void Library::setCaption(const QString &path, const QString &caption)
{
    const QString said = caption.trimmed();
    const bool had = m_captions.contains(path);
    const QString prev = m_captions.value(path);
    if (said == prev)
        return;
    said.isEmpty() ? void(m_captions.remove(path)) : void(m_captions.insert(path, said));
    if (!commitSave(QStringLiteral("caption"))) {
        had ? void(m_captions.insert(path, prev)) : void(m_captions.remove(path));
        return;
    }
    tell(true);
}

void Library::setKeywords(const QString &path, const QStringList &keywords)
{
    QStringList clean;
    for (const QString &raw : keywords) {
        const QString s = raw.trimmed();
        if (!s.isEmpty() && !clean.contains(s, Qt::CaseInsensitive))
            clean.append(s);
    }
    const bool had = m_keywords.contains(path);
    const QStringList prev = m_keywords.value(path);
    if (clean == prev)
        return;
    clean.isEmpty() ? void(m_keywords.remove(path)) : void(m_keywords.insert(path, clean));
    if (!commitSave(QStringLiteral("keywords"))) {
        had ? void(m_keywords.insert(path, prev)) : void(m_keywords.remove(path));
        return;
    }
    tell(true);
}

QStringList Library::allKeywords() const
{
    QStringList out;
    for (auto it = m_keywords.constBegin(); it != m_keywords.constEnd(); ++it) {
        for (const QString &raw : it.value()) {
            const QString s = raw.trimmed();
            if (!s.isEmpty() && !out.contains(s, Qt::CaseInsensitive))
                out.append(s);
        }
    }
    out.sort(Qt::CaseInsensitive);
    return out;
}

int Library::renameKeywordEverywhere(const QString &oldName, const QString &newName)
{
    const QString from = oldName.trimmed();
    const QString to = newName.trimmed();
    if (from.isEmpty() || to.isEmpty())
        return 0;
    const QHash<QString, QStringList> prev = m_keywords;
    int updated = 0;
    for (auto it = m_keywords.begin(); it != m_keywords.end(); ++it) {
        const QStringList &orig = it.value();
        QStringList next;
        bool touched = false;
        for (const QString &raw : orig) {
            const QString s = raw.trimmed();
            if (s.isEmpty())
                continue;
            const bool match = (s.compare(from, Qt::CaseInsensitive) == 0);
            if (match)
                touched = true;
            const QString candidate = match ? to : s;
            if (!next.contains(candidate, Qt::CaseInsensitive))
                next.append(candidate);
        }
        if (touched && next != orig) {
            it.value() = next;
            ++updated;
        }
    }
    if (updated > 0) {
        if (!commitSave(QStringLiteral("renamed keyword"))) {
            m_keywords = prev;
            return 0;
        }
        tell(true);
    }
    return updated;
}

int Library::removeKeywordEverywhere(const QString &name)
{
    const QString target = name.trimmed();
    if (target.isEmpty())
        return 0;
    const QHash<QString, QStringList> prev = m_keywords;
    int updated = 0;
    QStringList toErase;
    for (auto it = m_keywords.begin(); it != m_keywords.end(); ++it) {
        const QStringList &orig = it.value();
        QStringList next;
        bool touched = false;
        for (const QString &raw : orig) {
            if (raw.trimmed().compare(target, Qt::CaseInsensitive) == 0)
                touched = true;
            else if (!raw.trimmed().isEmpty())
                next.append(raw.trimmed());
        }
        if (touched) {
            if (next.isEmpty())
                toErase.append(it.key());
            else
                it.value() = next;
            ++updated;
        }
    }
    for (const QString &k : toErase)
        m_keywords.remove(k);
    if (updated > 0) {
        if (!commitSave(QStringLiteral("removed keyword"))) {
            m_keywords = prev;
            return 0;
        }
        tell(true);
    }
    return updated;
}

int Library::adjustDateTime(const QStringList &paths, qint64 deltaMs)
{
    if (paths.isEmpty() || deltaMs == 0)
        return 0;
    constexpr qint64 kMinEpochMs = -62135596800000LL; // 0001-01-01T00:00:00Z
    constexpr qint64 kMaxEpochMs = 253402300799000LL; // 9999-12-31T23:59:59Z
    const QList<Photo> prevPhotos = m_photos;
    const QHash<QString, int> prevRows = m_rows;
    const QHash<QString, qint64> prevDates = m_adjustedDates;
    int updated = 0;
    for (const QString &path : paths) {
        const int at = m_rows.value(path, -1);
        if (at < 0 || at >= m_photos.size())
            continue;
        const qint64 cur = m_photos.at(at).taken;
        qint64 next = cur;
        if (deltaMs > 0)
            next = (cur > kMaxEpochMs - deltaMs) ? kMaxEpochMs : (cur + deltaMs);
        else
            next = (cur < kMinEpochMs - deltaMs) ? kMinEpochMs : (cur + deltaMs);
        if (next == cur)
            continue;
        m_photos[at].taken = next;
        m_adjustedDates.insert(path, next);
        ++updated;
    }
    if (updated > 0) {
        if (!commitSave(QStringLiteral("date and time changes"))) {
            m_photos = prevPhotos;
            m_rows = prevRows;
            m_adjustedDates = prevDates;
            return 0;
        }
        std::sort(m_photos.begin(), m_photos.end(), earlier);
        m_rows.clear();
        m_rows.reserve(m_photos.size());
        for (int i = 0; i < m_photos.size(); ++i)
            m_rows.insert(m_photos.at(i).path, i);
        m_indexStale = true;
        recomputeDuplicates();
        tell(true);
    }
    return updated;
}

const Library::SmartAlbum *Library::smartAlbum(const QString &id) const
{
    for (const SmartAlbum &smart : m_smartAlbums) {
        if (smart.id == id)
            return &smart;
    }
    return nullptr;
}

Library::SmartAlbum *Library::smartAlbum(const QString &id)
{
    return const_cast<SmartAlbum *>(std::as_const(*this).smartAlbum(id));
}

QString Library::newSmartAlbum(const QString &name, const QString &matchMode, const QVariantList &rules)
{
    SmartAlbum made{
        QUuid::createUuid().toString(QUuid::WithoutBraces).left(8),
        name.trimmed().isEmpty() ? QStringLiteral("Untitled Smart Album") : name.trimmed(),
        matchMode.compare(QLatin1String("any"), Qt::CaseInsensitive) == 0 ? QStringLiteral("any") : QStringLiteral("all"),
        {},
    };
    for (const QVariant &v : rules) {
        const QVariantMap m = v.toMap();
        made.rules.append(SmartRule{
            m.value(QStringLiteral("field"), QStringLiteral("Photo")).toString(),
            m.value(QStringLiteral("op"), QStringLiteral("is")).toString(),
            m.value(QStringLiteral("value")).toString(),
        });
    }
    if (made.rules.isEmpty())
        made.rules.append(SmartRule{QStringLiteral("Photo"), QStringLiteral("is"), QStringLiteral("favorite")});
    m_smartAlbums.append(made);
    if (!commitSave(QStringLiteral("new smart album"))) {
        m_smartAlbums.removeLast();
        return {};
    }
    tell(true);
    return made.id;
}

void Library::updateSmartAlbum(const QString &id, const QString &name, const QString &matchMode, const QVariantList &rules)
{
    SmartAlbum *target = smartAlbum(id);
    if (!target)
        return;
    const SmartAlbum prev = *target;
    const QString trimmed = name.trimmed();
    if (!trimmed.isEmpty())
        target->name = trimmed;
    target->matchMode = matchMode.compare(QLatin1String("any"), Qt::CaseInsensitive) == 0
        ? QStringLiteral("any")
        : QStringLiteral("all");
    target->rules.clear();
    for (const QVariant &v : rules) {
        const QVariantMap m = v.toMap();
        target->rules.append(SmartRule{
            m.value(QStringLiteral("field"), QStringLiteral("Photo")).toString(),
            m.value(QStringLiteral("op"), QStringLiteral("is")).toString(),
            m.value(QStringLiteral("value")).toString(),
        });
    }
    if (target->rules.isEmpty())
        target->rules.append(SmartRule{QStringLiteral("Photo"), QStringLiteral("is"), QStringLiteral("favorite")});
    if (!commitSave(QStringLiteral("smart album"))) {
        *target = prev;
        return;
    }
    tell(true);
}

void Library::renameSmartAlbum(const QString &id, const QString &name)
{
    SmartAlbum *which = smartAlbum(id);
    const QString trimmed = name.trimmed();
    if (!which || trimmed.isEmpty() || which->name == trimmed)
        return;
    const QString prev = which->name;
    which->name = trimmed;
    if (!commitSave(QStringLiteral("renamed smart album"))) {
        which->name = prev;
        return;
    }
    tell(true);
}

void Library::deleteSmartAlbum(const QString &id)
{
    for (qsizetype i = 0; i < m_smartAlbums.size(); ++i) {
        if (m_smartAlbums.at(i).id == id) {
            const SmartAlbum removed = m_smartAlbums.takeAt(i);
            if (!commitSave(QStringLiteral("deleted smart album"))) {
                m_smartAlbums.insert(i, removed);
                return;
            }
            tell(true);
            return;
        }
    }
}

QString Library::smartAlbumName(const QString &id) const
{
    const SmartAlbum *which = smartAlbum(id);
    return which ? which->name : QString();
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
    const QString clean = name.trimmed();
    if (clean.isEmpty())
        return {};
    Album made{QUuid::createUuid().toString(QUuid::WithoutBraces).left(8), clean, {}, {}};
    for (const QString &path : paths) {
        if (!made.photos.contains(path))
            made.photos.append(path);
    }
    m_albums.append(made);
    if (!commitSave(QStringLiteral("new album"))) {
        m_albums.removeLast();
        return {};
    }
    tell(true);
    return made.id;
}

void Library::renameAlbum(const QString &id, const QString &name)
{
    Album *which = album(id);
    if (!which || name.trimmed().isEmpty() || which->name == name.trimmed())
        return;
    const QString prev = which->name;
    which->name = name.trimmed();
    if (!commitSave(QStringLiteral("renamed album"))) {
        which->name = prev;
        return;
    }
    tell(true);
}

void Library::deleteAlbum(const QString &id)
{
    const QList<Album> prev = m_albums;
    m_albums.removeIf([&](const Album &album) { return album.id == id; });
    if (m_albums.size() == prev.size())
        return;
    if (!commitSave(QStringLiteral("deleted album"))) {
        m_albums = prev;
        return;
    }
    tell(true);
}

bool Library::addToAlbum(const QString &id, const QStringList &paths)
{
    Album *which = album(id);
    if (!which)
        return false;
    const QStringList prev = which->photos;
    bool any = false;
    for (const QString &path : paths) {
        if (which->photos.contains(path))
            continue;
        which->photos.append(path);
        any = true;
    }
    if (!any)
        return true;
    if (!commitSave(QStringLiteral("album"))) {
        which->photos = prev;
        return false;
    }
    tell(true);
    return true;
}

bool Library::removeFromAlbum(const QString &id, const QStringList &paths)
{
    Album *which = album(id);
    if (!which)
        return false;
    const QStringList prev = which->photos;
    which->photos.removeIf([&](const QString &path) { return paths.contains(path); });
    if (which->photos.size() == prev.size())
        return false;
    if (!commitSave(QStringLiteral("album"))) {
        which->photos = prev;
        return false;
    }
    tell(true);
    return true;
}

bool Library::insertIntoAlbumAt(const QString &id, const QVariantList &entries)
{
    Album *which = album(id);
    if (!which)
        return false;
    const QStringList prev = which->photos;
    struct Entry { QString path; int index; };
    QList<Entry> ordered;
    ordered.reserve(entries.size());
    for (const QVariant &v : entries) {
        const QVariantMap m = v.toMap();
        const QString p = m.value(QStringLiteral("path")).toString();
        const int idx = m.value(QStringLiteral("index")).toInt();
        if (!p.isEmpty())
            ordered.append({p, idx});
    }
    std::sort(ordered.begin(), ordered.end(), [](const Entry &a, const Entry &b) { return a.index < b.index; });
    bool any = false;
    for (const Entry &e : std::as_const(ordered)) {
        if (which->photos.contains(e.path))
            continue;
        const int at = std::clamp(e.index, 0, int(which->photos.size()));
        which->photos.insert(at, e.path);
        any = true;
    }
    if (!any)
        return true;
    if (!commitSave(QStringLiteral("album"))) {
        which->photos = prev;
        return false;
    }
    tell(true);
    return true;
}

QString Library::albumName(const QString &id) const
{
    const Album *which = album(id);
    return which ? which->name : QString();
}

QStringList Library::albumPhotos(const QString &id) const
{
    const Album *which = album(id);
    return which ? which->photos : QStringList();
}

void Library::reorderAlbum(const QString &id, const QStringList &movedPaths, int targetIndex)
{
    Album *which = album(id);
    if (!which || movedPaths.isEmpty())
        return;
    const QSet<QString> moving(movedPaths.begin(), movedPaths.end());
    QStringList kept;
    QStringList lifted;
    int adjustedTarget = targetIndex;
    for (int i = 0; i < which->photos.size(); ++i) {
        const QString &p = which->photos.at(i);
        if (moving.contains(p)) {
            lifted.append(p);
            if (i < targetIndex)
                --adjustedTarget;
        } else {
            kept.append(p);
        }
    }
    if (lifted.isEmpty())
        return;
    const int pos = qBound(0, adjustedTarget, int(kept.size()));
    QStringList reordered;
    reordered.reserve(which->photos.size());
    for (int i = 0; i < pos; ++i)
        reordered.append(kept.at(i));
    reordered.append(lifted);
    for (int i = pos; i < kept.size(); ++i)
        reordered.append(kept.at(i));
    if (reordered == which->photos)
        return;
    const QStringList prev = which->photos;
    which->photos = reordered;
    if (!commitSave(QStringLiteral("album order"))) {
        which->photos = prev;
        return;
    }
    tell(true);
}

const Library::AlbumFolder *Library::albumFolder(const QString &id) const
{
    for (const AlbumFolder &af : m_albumFolders) {
        if (af.id == id)
            return &af;
    }
    return nullptr;
}

Library::AlbumFolder *Library::albumFolder(const QString &id)
{
    return const_cast<AlbumFolder *>(std::as_const(*this).albumFolder(id));
}

QString Library::newAlbumFolder(const QString &name)
{
    const QString clean = name.trimmed();
    AlbumFolder af{QUuid::createUuid().toString(QUuid::WithoutBraces), clean.isEmpty() ? QStringLiteral("Untitled Folder") : clean};
    m_albumFolders.append(af);
    if (!commitSave(QStringLiteral("new folder"))) {
        m_albumFolders.removeLast();
        return {};
    }
    tell(false);
    return af.id;
}

void Library::renameAlbumFolder(const QString &id, const QString &name)
{
    AlbumFolder *af = albumFolder(id);
    const QString clean = name.trimmed();
    if (!af || clean.isEmpty() || af->name == clean)
        return;
    const QString prev = af->name;
    af->name = clean;
    if (!commitSave(QStringLiteral("renamed folder"))) {
        af->name = prev;
        return;
    }
    tell(false);
}

void Library::deleteAlbumFolder(const QString &id)
{
    const QList<AlbumFolder> prevFolders = m_albumFolders;
    const QList<Album> prevAlbums = m_albums;
    bool removed = false;
    for (qsizetype i = 0; i < m_albumFolders.size(); ++i) {
        if (m_albumFolders.at(i).id == id) {
            m_albumFolders.removeAt(i);
            removed = true;
            break;
        }
    }
    if (!removed)
        return;
    // Un-nest albums inside the deleted folder back to top level (preserving user albums & photos).
    for (Album &a : m_albums) {
        if (a.folderId == id)
            a.folderId.clear();
    }
    if (!commitSave(QStringLiteral("deleted folder"))) {
        m_albumFolders = prevFolders;
        m_albums = prevAlbums;
        return;
    }
    tell(true);
}

QString Library::albumFolderName(const QString &id) const
{
    const AlbumFolder *af = albumFolder(id);
    return af ? af->name : QString();
}

void Library::moveAlbumToFolder(const QString &albumId, const QString &folderId)
{
    Album *which = album(albumId);
    if (!which)
        return;
    if (!folderId.isEmpty() && !albumFolder(folderId))
        return;
    if (which->folderId == folderId)
        return;
    const QString prev = which->folderId;
    which->folderId = folderId;
    if (!commitSave(QStringLiteral("album folder"))) {
        which->folderId = prev;
        return;
    }
    tell(true);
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
        m_adjustedDates.remove(path);
        for (Album &album : m_albums)
            album.photos.removeAll(path);
    }
    if (gone > 0) {
        commitSave(QStringLiteral("library metadata after deleting photos"));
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
        recomputeDuplicates();
        tell(true);
        rescan();
    }
    return gone;
}

QStringList Library::rotatePaths(const QStringList &paths, bool left)
{
    QStringList turned;
    for (const QString &path : paths) {
        const QDateTime was = QFileInfo(path).lastModified();
        const bool ok = Video::is(path) ? Video::rotate(path, left) : (Shot::turn(path, left) || turnWhole(path, left));
        if (!ok)
            continue;
        turned.append(path);
        // The file's time a second on: a picture with no date of its own
        // keeps its place among the others, and is seen to have changed.
        QFile file(path);
        if (file.open(QIODevice::ReadWrite))
            file.setFileTime(was.addSecs(1), QFileDevice::FileModificationTime);
    }
    if (!turned.isEmpty())
        rescan();
    return turned;
}

int Library::rotate(const QStringList &paths, bool left)
{
    return int(rotatePaths(paths, left).size());
}

QString Library::trimVideo(const QString &path, qint64 startMs, qint64 endMs, bool replaceOriginal)
{
    const QString made = Video::trim(path, startMs, endMs, replaceOriginal);
    if (!made.isEmpty())
        rescan();
    return made;
}

namespace {
QImage renderPhotoEdits(const QImage &source, const QVariantMap &params)
{
    if (source.isNull())
        return {};
    QImage img = source.convertToFormat(QImage::Format_ARGB32);
    img.setDotsPerMeterX(source.dotsPerMeterX());
    img.setDotsPerMeterY(source.dotsPerMeterY());
    img.setColorSpace(source.colorSpace());

    // Optional aspect-ratio center crop ("original", "1:1", "16:9", "4:3", "3:2")
    const QString aspect = params.value(QStringLiteral("crop"), QStringLiteral("original")).toString();
    if (aspect != QLatin1String("original") && !aspect.isEmpty()) {
        double target = 0.0;
        if (aspect == QLatin1String("1:1")) target = 1.0;
        else if (aspect == QLatin1String("16:9")) target = 16.0 / 9.0;
        else if (aspect == QLatin1String("4:3")) target = 4.0 / 3.0;
        else if (aspect == QLatin1String("3:2")) target = 3.0 / 2.0;
        if (target > 0.0 && img.width() > 2 && img.height() > 2) {
            const double cur = double(img.width()) / double(img.height());
            int cw = img.width(), ch = img.height();
            if (cur > target)
                cw = qMax(1, int(std::lround(ch * target)));
            else
                ch = qMax(1, int(std::lround(cw / target)));
            img = img.copy((img.width() - cw) / 2, (img.height() - ch) / 2, cw, ch);
        }
    }

    const auto num = [&](const char *k, double def) {
        const auto it = params.constFind(QLatin1String(k));
        return it == params.constEnd() ? def : it.value().toDouble();
    };
    double exposure = qBound(-1.0, num("exposure", 0.0), 1.0);
    double contrast = qBound(-1.0, num("contrast", 0.0), 1.0);
    double highlights = qBound(-1.0, num("highlights", 0.0), 1.0);
    double shadows = qBound(-1.0, num("shadows", 0.0), 1.0);
    double saturation = qBound(0.0, num("saturation", 1.0), 2.0);
    double warmth = qBound(-1.0, num("warmth", 0.0), 1.0);
    bool bw = params.value(QStringLiteral("bw"), false).toBool();
    const QString filter = params.value(QStringLiteral("filter"), QStringLiteral("Original")).toString();

    if (filter == QLatin1String("Vivid")) {
        contrast = qBound(-1.0, contrast + 0.18, 1.0);
        saturation = qBound(0.0, saturation * 1.28, 2.0);
    } else if (filter == QLatin1String("Vivid Warm")) {
        contrast = qBound(-1.0, contrast + 0.15, 1.0);
        saturation = qBound(0.0, saturation * 1.24, 2.0);
        warmth = qBound(-1.0, warmth + 0.35, 1.0);
    } else if (filter == QLatin1String("Dramatic")) {
        contrast = qBound(-1.0, contrast + 0.35, 1.0);
        shadows = qBound(-1.0, shadows - 0.25, 1.0);
        saturation = qBound(0.0, saturation * 0.78, 2.0);
    } else if (filter == QLatin1String("Silvertone")) {
        bw = true;
        contrast = qBound(-1.0, contrast + 0.18, 1.0);
        shadows = qBound(-1.0, shadows - 0.10, 1.0);
    } else if (filter == QLatin1String("Noir")) {
        bw = true;
        contrast = qBound(-1.0, contrast + 0.45, 1.0);
        exposure = qBound(-1.0, exposure - 0.10, 1.0);
    } else if (filter == QLatin1String("Mono")) {
        bw = true;
    }

    const double expGain = std::pow(2.0, exposure * 1.1);
    const double conGain = 1.0 + contrast * 0.85;
    const int w = img.width(), h = img.height();
    for (int y = 0; y < h; ++y) {
        QRgb *line = reinterpret_cast<QRgb *>(img.scanLine(y));
        for (int x = 0; x < w; ++x) {
            const QRgb px = line[x];
            double r = qRed(px) / 255.0;
            double g = qGreen(px) / 255.0;
            double b = qBlue(px) / 255.0;
            if (std::abs(exposure) > 0.001) {
                r *= expGain; g *= expGain; b *= expGain;
            }
            if (std::abs(highlights) > 0.001 || std::abs(shadows) > 0.001) {
                const double luma = 0.2126 * r + 0.7152 * g + 0.0722 * b;
                double delta = 0.0;
                if (luma > 0.5 && std::abs(highlights) > 0.001)
                    delta += highlights * 0.35 * (luma - 0.5) * 2.0;
                if (luma < 0.5 && std::abs(shadows) > 0.001)
                    delta += shadows * 0.35 * (0.5 - luma) * 2.0;
                r += delta; g += delta; b += delta;
            }
            if (std::abs(contrast) > 0.001) {
                r = (r - 0.5) * conGain + 0.5;
                g = (g - 0.5) * conGain + 0.5;
                b = (b - 0.5) * conGain + 0.5;
            }
            if (std::abs(warmth) > 0.001) {
                r *= (1.0 + warmth * 0.14);
                b *= (1.0 - warmth * 0.14);
            }
            if (bw) {
                const double gray = 0.299 * r + 0.587 * g + 0.114 * b;
                r = g = b = gray;
            } else if (std::abs(saturation - 1.0) > 0.001) {
                const double luma = 0.2126 * r + 0.7152 * g + 0.0722 * b;
                r = luma + (r - luma) * saturation;
                g = luma + (g - luma) * saturation;
                b = luma + (b - luma) * saturation;
            }
            line[x] = qRgba(qBound(0, int(std::lround(qBound(0.0, r, 1.0) * 255.0)), 255),
                            qBound(0, int(std::lround(qBound(0.0, g, 1.0) * 255.0)), 255),
                            qBound(0, int(std::lround(qBound(0.0, b, 1.0) * 255.0)), 255),
                            qAlpha(px));
        }
    }
    return img;
}

QVariantMap computeAutoEnhance(const QImage &source)
{
    if (source.isNull())
        return {};
    const QImage small = (source.width() > 256 || source.height() > 256)
        ? source.scaled(256, 256, Qt::KeepAspectRatio, Qt::FastTransformation).convertToFormat(QImage::Format_ARGB32)
        : source.convertToFormat(QImage::Format_ARGB32);
    int hist[256] = {};
    double sumLuma = 0.0, sumSat = 0.0;
    int n = 0;
    for (int y = 0; y < small.height(); ++y) {
        const QRgb *line = reinterpret_cast<const QRgb *>(small.constScanLine(y));
        for (int x = 0; x < small.width(); ++x) {
            const double r = qRed(line[x]) / 255.0;
            const double g = qGreen(line[x]) / 255.0;
            const double b = qBlue(line[x]) / 255.0;
            const double luma = 0.2126 * r + 0.7152 * g + 0.0722 * b;
            const double hi = std::max({r, g, b}), lo = std::min({r, g, b});
            hist[qBound(0, int(luma * 255.0), 255)]++;
            sumLuma += luma;
            sumSat += (hi > 0.01 ? (hi - lo) / hi : 0.0);
            ++n;
        }
    }
    if (n == 0)
        return {};
    const double meanLuma = sumLuma / n;
    const double meanSat = sumSat / n;
    int acc = 0, p02 = 0, p98 = 255;
    for (int i = 0; i < 256; ++i) {
        acc += hist[i];
        if (acc >= n * 0.02) { p02 = i; break; }
    }
    acc = 0;
    for (int i = 255; i >= 0; --i) {
        acc += hist[i];
        if (acc >= n * 0.02) { p98 = i; break; }
    }
    const double span = double(p98 - p02) / 255.0;
    const double exposure = qBound(-0.45, (0.48 - meanLuma) * 0.85, 0.65);
    double contrast = (span > 0.05 && span < 0.82) ? qBound(0.0, (0.85 - span) * 0.55, 0.30) : 0.0;
    if (meanLuma < 0.35)
        contrast = qMin(contrast, 0.06);
    const double shadows = p02 < 50 ? 0.30 : 0.10;
    const double highlights = p98 > 240 ? -0.18 : 0.0;
    const double saturation = meanSat < 0.35 ? 1.18 : 1.06;
    return {
        {QStringLiteral("exposure"), std::round(exposure * 100.0) / 100.0},
        {QStringLiteral("contrast"), std::round(contrast * 100.0) / 100.0},
        {QStringLiteral("highlights"), highlights},
        {QStringLiteral("shadows"), shadows},
        {QStringLiteral("saturation"), saturation},
        {QStringLiteral("warmth"), 0.0},
        {QStringLiteral("bw"), false},
        {QStringLiteral("filter"), QStringLiteral("Original")},
        {QStringLiteral("crop"), QStringLiteral("original")},
    };
}

// ---- duplicate detection helpers ----

QByteArray fileSha256(const QString &path)
{
    const QFileInfo fi(path);
    if (!fi.isFile() || fi.size() > (256ll << 20))
        return {};
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return {};
    QCryptographicHash hash(QCryptographicHash::Sha256);
    if (!hash.addData(&file))
        return {};
    return hash.result().toHex();
}

quint64 perceptualDHash(const QImage &image)
{
    if (image.isNull())
        return 0;
    const QImage small = image.scaled(9, 8, Qt::IgnoreAspectRatio, Qt::SmoothTransformation)
                             .convertToFormat(QImage::Format_Grayscale8);
    quint64 bits = 0;
    int bit = 0;
    for (int y = 0; y < 8; ++y) {
        const uchar *row = small.constScanLine(y);
        for (int x = 0; x < 8; ++x) {
            if (row[x] > row[x + 1])
                bits |= (quint64(1) << bit);
            ++bit;
        }
    }
    return bits;
}

quint64 fileDHash(const QString &path)
{
    if (!QFileInfo(path).isFile())
        return 0;
    QImageReader reader(path);
    reader.setAutoTransform(true);
    const QSize sz = reader.size();
    if (sz.isValid() && (sz.width() > 64 || sz.height() > 64))
        reader.setScaledSize(QSize(64, 64));
    const QImage img = reader.read();
    return perceptualDHash(img);
}

int hammingDistance64(quint64 a, quint64 b)
{
    return std::popcount(a ^ b);
}

QString photoStampKey(const Photo &p)
{
    return p.path + QLatin1Char('|') + QString::number(p.size) + QLatin1Char('|') + QString::number(p.modified);
}

bool sameAspect(const Photo &a, const Photo &b)
{
    if (a.width <= 0 || a.height <= 0 || b.width <= 0 || b.height <= 0)
        return false;
    const double ra = double(a.width) / double(a.height);
    const double rb = double(b.width) / double(b.height);
    return std::abs(ra - rb) / std::max(ra, rb) <= 0.025;
}
} // namespace

void Library::recomputeDuplicates()
{
    m_duplicates.clear();
    m_duplicatePaths.clear();

    // Pass 1: Exact byte duplicates (group by file size first, then SHA-256).
    QHash<qint64, QList<int>> bySize;
    for (int i = 0; i < m_photos.size(); ++i) {
        const Photo &p = m_photos.at(i);
        if (m_hidden.contains(p.path) || p.size <= 0)
            continue;
        bySize[p.size].append(i);
    }

    QSet<int> grouped;
    auto pushCluster = [&](const QString &key, QList<int> indices) {
        if (indices.size() < 2)
            return;
        std::sort(indices.begin(), indices.end(), [&](int a, int b) {
            const Photo &pa = m_photos.at(a);
            const Photo &pb = m_photos.at(b);
            const qint64 pxa = qint64(pa.width) * pa.height;
            const qint64 pxb = qint64(pb.width) * pb.height;
            if (pxa != pxb)
                return pxa > pxb;
            if (pa.size != pb.size)
                return pa.size > pb.size;
            if (pa.added != pb.added)
                return pa.added < pb.added;
            return pa.path < pb.path;
        });
        DuplicateCluster cluster;
        cluster.key = key;
        cluster.bestPath = m_photos.at(indices.first()).path;
        for (int k = 0; k < indices.size(); ++k) {
            const Photo &p = m_photos.at(indices.at(k));
            cluster.paths.append(p.path);
            m_duplicatePaths.insert(p.path);
            grouped.insert(indices.at(k));
            if (k > 0)
                cluster.savedBytes += p.size;
            cluster.newestTaken = std::max(cluster.newestTaken, p.taken);
        }
        m_duplicates.append(cluster);
    };

    for (auto it = bySize.constBegin(); it != bySize.constEnd(); ++it) {
        if (it.value().size() < 2)
            continue;
        QHash<QByteArray, QList<int>> bySha;
        for (int idx : it.value()) {
            const Photo &p = m_photos.at(idx);
            const QString sk = photoStampKey(p);
            QByteArray digest = m_shaCache.value(sk);
            if (digest.isEmpty()) {
                digest = fileSha256(p.path);
                if (!digest.isEmpty())
                    m_shaCache.insert(sk, digest);
            }
            if (!digest.isEmpty())
                bySha[digest].append(idx);
        }
        for (auto sit = bySha.constBegin(); sit != bySha.constEnd(); ++sit) {
            if (sit.value().size() >= 2)
                pushCluster(QStringLiteral("sha:") + QString::fromLatin1(sit.key()), sit.value());
        }
    }

    // Pass 2: Same-second perceptual duplicates (re-encoded / resized copies).
    QHash<qint64, QList<int>> bySecond;
    for (int i = 0; i < m_photos.size(); ++i) {
        if (grouped.contains(i))
            continue;
        const Photo &p = m_photos.at(i);
        if (m_hidden.contains(p.path) || p.duration > 0 || p.taken <= 0 || p.width <= 0 || p.height <= 0)
            continue;
        bySecond[p.taken / 1000].append(i);
    }

    for (auto it = bySecond.constBegin(); it != bySecond.constEnd(); ++it) {
        if (it.value().size() < 2)
            continue;
        const QList<int> &bucket = it.value();
        QList<quint64> hashes;
        hashes.reserve(bucket.size());
        for (int idx : bucket) {
            const Photo &p = m_photos.at(idx);
            const QString sk = photoStampKey(p);
            quint64 h = 0;
            if (m_dhashCache.contains(sk)) {
                h = m_dhashCache.value(sk);
            } else {
                h = fileDHash(p.path);
                m_dhashCache.insert(sk, h);
            }
            hashes.append(h);
        }
        QList<bool> used(bucket.size(), false);
        for (int a = 0; a < bucket.size(); ++a) {
            if (used.at(a))
                continue;
            QList<int> match = { bucket.at(a) };
            used[a] = true;
            for (int b = a + 1; b < bucket.size(); ++b) {
                if (used.at(b))
                    continue;
                if (sameAspect(m_photos.at(bucket.at(a)), m_photos.at(bucket.at(b)))
                    && hammingDistance64(hashes.at(a), hashes.at(b)) <= 4) {
                    match.append(bucket.at(b));
                    used[b] = true;
                }
            }
            if (match.size() >= 2) {
                const QString key = QStringLiteral("vis:%1:%2")
                                        .arg(it.key())
                                        .arg(hashes.at(a), 16, 16, QLatin1Char('0'));
                pushCluster(key, match);
            }
        }
    }

    std::sort(m_duplicates.begin(), m_duplicates.end(), [](const DuplicateCluster &a, const DuplicateCluster &b) {
        if (a.newestTaken != b.newestTaken)
            return a.newestTaken > b.newestTaken;
        return a.key < b.key;
    });
}

QVariantList Library::duplicateGroups() const
{
    QVariantList out;
    out.reserve(m_duplicates.size());
    for (const DuplicateCluster &cluster : m_duplicates) {
        QVariantList items;
        items.reserve(cluster.paths.size());
        for (const QString &path : cluster.paths) {
            const int row = m_rows.value(path, -1);
            if (row < 0)
                continue;
            const Photo &p = m_photos.at(row);
            items.append(QVariantMap{
                { QStringLiteral("path"), p.path },
                { QStringLiteral("key"), keyOf(p) },
                { QStringLiteral("name"), QFileInfo(p.path).fileName() },
                { QStringLiteral("width"), p.width },
                { QStringLiteral("height"), p.height },
                { QStringLiteral("size"), p.size },
                { QStringLiteral("taken"), p.taken },
                { QStringLiteral("isBest"), p.path == cluster.bestPath },
                { QStringLiteral("exact"), cluster.key.startsWith(QLatin1String("sha:")) },
            });
        }
        if (items.size() < 2)
            continue;
        out.append(QVariantMap{
            { QStringLiteral("key"), cluster.key },
            { QStringLiteral("count"), items.size() },
            { QStringLiteral("bestPath"), cluster.bestPath },
            { QStringLiteral("savedBytes"), cluster.savedBytes },
            { QStringLiteral("taken"), cluster.newestTaken },
            { QStringLiteral("exact"), cluster.key.startsWith(QLatin1String("sha:")) },
            { QStringLiteral("items"), items },
        });
    }
    return out;
}

bool Library::mergeMetadataIntoBest(const QString &bestPath, const QStringList &extras)
{
    bool inheritedEdits = false;
    for (const QString &extra : extras) {
        if (m_favorites.contains(extra))
            m_favorites.insert(bestPath);
        if (m_titles.value(bestPath).isEmpty() && !m_titles.value(extra).isEmpty())
            m_titles.insert(bestPath, m_titles.value(extra));
        if (m_captions.value(bestPath).isEmpty() && !m_captions.value(extra).isEmpty())
            m_captions.insert(bestPath, m_captions.value(extra));
        const QStringList extraKws = m_keywords.value(extra);
        if (!extraKws.isEmpty()) {
            QStringList merged = m_keywords.value(bestPath);
            for (const QString &kw : extraKws) {
                bool exists = false;
                for (const QString &cur : std::as_const(merged)) {
                    if (cur.compare(kw, Qt::CaseInsensitive) == 0) {
                        exists = true;
                        break;
                    }
                }
                if (!exists)
                    merged.append(kw);
            }
            m_keywords.insert(bestPath, merged);
        }
        if (!m_edits.contains(bestPath) && m_edits.contains(extra)) {
            m_edits.insert(bestPath, m_edits.value(extra));
            inheritedEdits = true;
        }
        for (Album &album : m_albums) {
            const int idx = album.photos.indexOf(extra);
            if (idx >= 0 && !album.photos.contains(bestPath))
                album.photos.insert(idx, bestPath);
        }
    }
    return inheritedEdits;
}

bool Library::renderEditStaged(const QString &path, const QVariantMap &params, QString *outPath, QString *stagedPath) const
{
    if (path.isEmpty() || !outPath || !stagedPath)
        return false;
    struct stat st {};
    if (::stat(QFile::encodeName(path).constData(), &st) != 0 || !S_ISREG(st.st_mode))
        return false;
    QImageReader reader(path);
    reader.setAutoTransform(true);
    const QSize imgSize = reader.size();
    if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                              || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL))
        return false;
    const QImage src = reader.read();
    if (src.isNull())
        return false;
    const QImage rendered = renderPhotoEdits(src, params);
    if (rendered.isNull())
        return false;
    const QString dir = m_cache + QStringLiteral("/edits");
    if (!QDir().mkpath(dir))
        return false;
    const QString stem = editFileStem(path, params);
    const bool alpha = rendered.hasAlphaChannel();
    const QString finalPath = dir + QLatin1Char('/') + stem + (alpha ? QStringLiteral(".png") : QStringLiteral(".jpg"));
    const QString tmpPath = finalPath + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    QFile out(tmpPath);
    if (!out.open(QIODevice::WriteOnly | QIODevice::Truncate))
        return false;
    QImageWriter writer(&out, alpha ? "png" : "jpeg");
    if (!alpha)
        writer.setQuality(95);
    const bool wrote = writer.write(rendered) && out.flush();
    out.close();
    if (!wrote || QFileInfo(tmpPath).size() <= 0) {
        QFile::remove(tmpPath);
        return false;
    }
    *outPath = finalPath;
    *stagedPath = tmpPath;
    return true;
}

int Library::mergeDuplicateGroup(const QString &key)
{
    for (const DuplicateCluster &cluster : std::as_const(m_duplicates)) {
        if (cluster.key != key)
            continue;
        QStringList extras;
        for (const QString &p : cluster.paths) {
            if (p != cluster.bestPath)
                extras.append(p);
        }
        if (extras.isEmpty())
            return 0;

        const auto prevFavorites = m_favorites;
        const auto prevTitles = m_titles;
        const auto prevCaptions = m_captions;
        const auto prevKeywords = m_keywords;
        const auto prevEdits = m_edits;
        const auto prevEditFiles = m_editFiles;
        const auto prevAlbums = m_albums;
        auto rollbackMeta = [&]() {
            m_favorites = prevFavorites;
            m_titles = prevTitles;
            m_captions = prevCaptions;
            m_keywords = prevKeywords;
            m_edits = prevEdits;
            m_editFiles = prevEditFiles;
            m_albums = prevAlbums;
        };

        const bool inheritedEdits = mergeMetadataIntoBest(cluster.bestPath, extras);
        QString outPath, stagedPath;
        const QString prevEditFile = prevEditFiles.value(cluster.bestPath);
        if (inheritedEdits) {
            if (!renderEditStaged(cluster.bestPath, m_edits.value(cluster.bestPath), &outPath, &stagedPath)) {
                rollbackMeta();
                Q_EMIT saveError(QStringLiteral("Couldn’t render merged photo edits. No duplicate photos were removed."));
                return 0;
            }
            m_editFiles.insert(cluster.bestPath, outPath);
        }
        if (!commitSave(QStringLiteral("merged duplicate metadata"))) {
            if (!stagedPath.isEmpty())
                QFile::remove(stagedPath);
            rollbackMeta();
            return 0;
        }
        if (!stagedPath.isEmpty()) {
            if (std::rename(QFile::encodeName(stagedPath).constData(),
                            QFile::encodeName(outPath).constData()) != 0) {
                QFile::remove(stagedPath);
                rollbackMeta();
                save();
                Q_EMIT saveError(QStringLiteral("Couldn’t write merged photo edits. No duplicate photos were removed."));
                return 0;
            }
            if (!prevEditFile.isEmpty() && prevEditFile != outPath)
                removeSupersededEditFile(prevEditFile);
            tell(false, {cluster.bestPath});
        }
        return trash(extras);
    }
    return 0;
}

int Library::mergeAllDuplicates()
{
    struct StagedEdit {
        QString bestPath;
        QString outPath;
        QString stagedPath;
        QString prevFile;
    };

    const auto prevFavorites = m_favorites;
    const auto prevTitles = m_titles;
    const auto prevCaptions = m_captions;
    const auto prevKeywords = m_keywords;
    const auto prevEdits = m_edits;
    const auto prevEditFiles = m_editFiles;
    const auto prevAlbums = m_albums;
    QList<StagedEdit> staged;
    auto rollbackAll = [&]() {
        for (const StagedEdit &s : std::as_const(staged)) {
            if (!s.stagedPath.isEmpty())
                QFile::remove(s.stagedPath);
        }
        m_favorites = prevFavorites;
        m_titles = prevTitles;
        m_captions = prevCaptions;
        m_keywords = prevKeywords;
        m_edits = prevEdits;
        m_editFiles = prevEditFiles;
        m_albums = prevAlbums;
    };

    QStringList allExtras;
    const QList<DuplicateCluster> clusters = m_duplicates;
    for (const DuplicateCluster &cluster : clusters) {
        QStringList extras;
        for (const QString &p : cluster.paths) {
            if (p != cluster.bestPath)
                extras.append(p);
        }
        if (extras.isEmpty())
            continue;
        const bool inheritedEdits = mergeMetadataIntoBest(cluster.bestPath, extras);
        if (inheritedEdits) {
            QString outPath, stagedPath;
            if (!renderEditStaged(cluster.bestPath, m_edits.value(cluster.bestPath), &outPath, &stagedPath)) {
                rollbackAll();
                Q_EMIT saveError(QStringLiteral("Couldn’t render merged photo edits. No duplicate photos were removed."));
                return 0;
            }
            staged.append({cluster.bestPath, outPath, stagedPath, prevEditFiles.value(cluster.bestPath)});
            m_editFiles.insert(cluster.bestPath, outPath);
        }
        allExtras.append(extras);
    }
    if (allExtras.isEmpty())
        return 0;
    if (!commitSave(QStringLiteral("merged duplicate metadata"))) {
        rollbackAll();
        return 0;
    }
    QStringList editedBest;
    for (int i = 0; i < staged.size(); ++i) {
        const StagedEdit &s = staged.at(i);
        if (std::rename(QFile::encodeName(s.stagedPath).constData(),
                        QFile::encodeName(s.outPath).constData()) != 0) {
            for (int j = i; j < staged.size(); ++j)
                QFile::remove(staged.at(j).stagedPath);
            m_favorites = prevFavorites;
            m_titles = prevTitles;
            m_captions = prevCaptions;
            m_keywords = prevKeywords;
            m_edits = prevEdits;
            m_editFiles = prevEditFiles;
            m_albums = prevAlbums;
            save();
            Q_EMIT saveError(QStringLiteral("Couldn’t write merged photo edits. No duplicate photos were removed."));
            return 0;
        }
        if (!s.prevFile.isEmpty() && s.prevFile != s.outPath)
            removeSupersededEditFile(s.prevFile);
        editedBest.append(s.bestPath);
    }
    if (!editedBest.isEmpty())
        tell(false, editedBest);
    return trash(allExtras);
}

QVariantMap Library::editParams(const QString &path) const
{
    if (m_edits.contains(path))
        return m_edits.value(path);
    return {
        {QStringLiteral("exposure"), 0.0},
        {QStringLiteral("contrast"), 0.0},
        {QStringLiteral("highlights"), 0.0},
        {QStringLiteral("shadows"), 0.0},
        {QStringLiteral("saturation"), 1.0},
        {QStringLiteral("warmth"), 0.0},
        {QStringLiteral("bw"), false},
        {QStringLiteral("filter"), QStringLiteral("Original")},
        {QStringLiteral("crop"), QStringLiteral("original")},
    };
}

namespace {
bool spliceExportJpegMetadata(const QString &srcPath, const QString &dstPath);
QString sanitizeFileStem(QString s);

bool renderEditIntoCache(const QString &cacheDir, const QString &path, const QVariantMap &params, QString *outPath)
{
    if (path.isEmpty() || !outPath)
        return false;
    struct stat st {};
    if (::stat(QFile::encodeName(path).constData(), &st) != 0 || !S_ISREG(st.st_mode))
        return false;
    QImageReader reader(path);
    reader.setAutoTransform(true);
    const QSize imgSize = reader.size();
    const bool safeSize = !imgSize.isValid()
        || (imgSize.width() <= 32768 && imgSize.height() <= 32768
            && qint64(imgSize.width()) * imgSize.height() <= 200'000'000LL);
    const QImage src = safeSize ? reader.read() : QImage();
    const QImage rendered = src.isNull() ? QImage() : renderPhotoEdits(src, params);
    if (rendered.isNull())
        return false;
    const QString dir = cacheDir + QStringLiteral("/edits");
    if (!QDir().mkpath(dir))
        return false;
    const bool alpha = rendered.hasAlphaChannel();
    const QString finalPath = dir + QLatin1Char('/') + editFileStem(path, params)
        + (alpha ? QStringLiteral(".png") : QStringLiteral(".jpg"));
    const QString tmpPath = finalPath + QStringLiteral(".ambrosia-tmp-")
        + QUuid::createUuid().toString(QUuid::Id128);
    QFile out(tmpPath);
    if (!out.open(QIODevice::WriteOnly | QIODevice::Truncate))
        return false;
    QImageWriter writer(&out, alpha ? "png" : "jpeg");
    if (!alpha)
        writer.setQuality(95);
    const bool wrote = writer.write(rendered) && out.flush();
    out.close();
    if (!wrote || QFileInfo(tmpPath).size() <= 0
        || std::rename(QFile::encodeName(tmpPath).constData(),
                       QFile::encodeName(finalPath).constData()) != 0) {
        QFile::remove(tmpPath);
        return false;
    }
    *outPath = finalPath;
    return true;
}

QString formatFailedPhotoList(const QString &verb, const QStringList &failedNames)
{
    if (failedNames.isEmpty())
        return {};
    constexpr int kMaxShown = 5;
    QStringList shown = failedNames.mid(0, kMaxShown);
    QString list = shown.join(QStringLiteral(", "));
    if (failedNames.size() > kMaxShown)
        list += QStringLiteral("… and %1 more").arg(failedNames.size() - kMaxShown);
    if (failedNames.size() == 1)
        return QStringLiteral("Couldn’t %1 1 photo: %2.").arg(verb, list);
    return QStringLiteral("Couldn’t %1 %2 photos: %3.").arg(verb).arg(failedNames.size()).arg(list);
}
} // namespace

QString Library::resolvedFileFor(const QString &path, bool *failedOut) const
{
    if (failedOut)
        *failedOut = false;
    if (path.isEmpty() || !m_edits.contains(path))
        return path;
    const QString cached = m_editFiles.value(path);
    if (!cached.isEmpty() && QFileInfo(cached).isFile())
        return cached;
    QString renderedPath;
    if (renderEditIntoCache(m_cache, path, m_edits.value(path), &renderedPath)) {
        m_editFiles.insert(path, renderedPath);
        m_editRenderErrors.remove(path);
        return renderedPath;
    }
    if (failedOut)
        *failedOut = true;
    const QString msg = QStringLiteral("Couldn’t render saved edits for “%1”.").arg(QFileInfo(path).fileName());
    m_editRenderErrors.insert(path, msg);
    return {};
}

void Library::retryFailedEdit(const QString &path)
{
    if (path.isEmpty() || !m_edits.contains(path) || !m_editRenderErrors.contains(path) || m_renderingEdits.contains(path))
        return;
    m_editRenderErrors.remove(path);
    ensureEditRenderedAsync(path);
}

void Library::cancelPrepareEdits()
{
    // Cancel ONLY the currently active job shown in the progress pill; queued
    // jobs stay in m_prepareQueue so the next one starts as soon as this one stops.
    if (m_prepareCancel)
        m_prepareCancel->store(true);
}

void Library::cancelAllJobsAndWait()
{
    if (m_prepareCancel)
        m_prepareCancel->store(true);
    if (m_shutdownCancel)
        m_shutdownCancel->store(true);
    m_prepareQueue.clear();
    m_activePrepareJobId = 0;
    m_prepareCancel.reset();
    const bool wasActive = m_preparingEdits || m_slideshowExportsRunning > 0;
    m_preparingEdits = false;
    m_prepareDone = 0;
    m_prepareTotal = 0;
    m_prepareLabel.clear();
    m_editPool.clear();
    m_editPool.waitForDone();
    m_slideshowExportsRunning = 0;
    m_shutdownCancel = std::make_shared<std::atomic<bool>>(false);
    if (wasActive)
        Q_EMIT prepareEditsChanged();
}

int Library::prepareEditedFiles(const QStringList &paths, const QString &label)
{
    const int jobId = ++m_prepareJobId;
    m_prepareQueue.append(PrepareJob{jobId, paths, label, 0, false, {}, {}});
    if (m_activePrepareJobId == 0)
        startNextPrepareJob();
    return jobId;
}

int Library::sendOutAsync(const QStringList &paths, const QUrl &folder, const QVariantMap &options)
{
    const int jobId = ++m_prepareJobId;
    m_prepareQueue.append(PrepareJob{jobId, paths, QStringLiteral("export"), 0, true, folder, options});
    if (m_activePrepareJobId == 0)
        startNextPrepareJob();
    return jobId;
}

void Library::startNextPrepareJob()
{
    if (m_prepareQueue.isEmpty()) {
        m_activePrepareJobId = 0;
        m_prepareCancel.reset();
        if (m_preparingEdits) {
            m_preparingEdits = false;
            m_prepareDone = 0;
            m_prepareTotal = 0;
            m_prepareLabel.clear();
            Q_EMIT prepareEditsChanged();
        }
        return;
    }

    const PrepareJob job = m_prepareQueue.takeFirst();
    const int jobId = job.jobId;
    m_activePrepareJobId = jobId;

    if (job.isExport) {
        const QString to = job.exportFolder.isLocalFile() ? job.exportFolder.toLocalFile() : job.exportFolder.toString();
        const int total = job.paths.size();
        if (!QFileInfo(to).isDir()) {
            m_prepareCancel.reset();
            QStringList failedNames;
            for (const QString &p : job.paths)
                failedNames.append(QFileInfo(p).fileName());
            QPointer<Library> self(this);
            QMetaObject::invokeMethod(this, [self, jobId, total, failedNames]() {
                if (!self)
                    return;
                self->m_lastActionFailures = failedNames;
                Q_EMIT self->exportFinished(jobId, 0, total, failedNames, false);
                if (self->m_activePrepareJobId == jobId) {
                    self->m_activePrepareJobId = 0;
                    self->startNextPrepareJob();
                }
            }, Qt::QueuedConnection);
            return;
        }

        struct ExportSnap {
            QString origPath;
            bool isVideo = false;
            qint64 taken = 0;
            bool hasTaken = false;
            QString title;
            QString albumTitle;
            bool hasEdits = false;
            QString cachedEdit;
            QVariantMap editParams;
        };
        QList<ExportSnap> snaps;
        snaps.reserve(total);
        for (const QString &p : job.paths) {
            ExportSnap s;
            s.origPath = p;
            const int row = m_rows.value(p, -1);
            if (row >= 0 && row < m_photos.size()) {
                s.isVideo = m_photos[row].duration > 0;
                s.taken = m_photos[row].taken;
                s.hasTaken = true;
            }
            s.title = m_titles.value(p);
            for (const Album &al : m_albums) {
                if (al.photos.contains(p)) {
                    s.albumTitle = al.name;
                    break;
                }
            }
            s.hasEdits = m_edits.contains(p);
            if (s.hasEdits) {
                s.cachedEdit = m_editFiles.value(p);
                s.editParams = m_edits.value(p);
            }
            snaps.append(s);
        }

        auto cancelFlag = std::make_shared<std::atomic<bool>>(false);
        m_prepareCancel = cancelFlag;
        m_preparingEdits = true;
        m_prepareDone = 0;
        m_prepareTotal = qMax(1, total);
        m_prepareLabel = QStringLiteral("export");
        Q_EMIT prepareEditsChanged();

        const QString cacheDir = m_cache;
        const QVariantMap options = job.exportOptions;
        QPointer<Library> self(this);
        m_editPool.start([self, jobId, snaps, to, options, cacheDir, cancelFlag]() {
            struct RenderedItem {
                QString origPath;
                QVariantMap params;
                QString renderedPath;
            };
            QList<RenderedItem> newlyRendered;
            QStringList failedNames;
            int written = 0;
            int done = 0;
            bool wasCanceled = false;

            const bool unmodified = options.isEmpty() || options.value(QStringLiteral("unmodified")).toBool();
            const QString photoKind = options.value(QStringLiteral("photoKind"), QStringLiteral("JPEG")).toString();
            const QString jpegQuality = options.value(QStringLiteral("jpegQuality"), QStringLiteral("High")).toString();
            const QString colorProfile = options.value(QStringLiteral("colorProfile"), QStringLiteral("Most Compatible")).toString();
            const QString sizeChoice = options.value(QStringLiteral("sizeChoice"), QStringLiteral("Full Size")).toString();
            const QString customDim = options.value(QStringLiteral("customDimension"), QStringLiteral("Dimension")).toString();
            const int customPx = options.value(QStringLiteral("customPixels")).toString().trimmed().toInt();
            const bool includeMetadata = options.value(QStringLiteral("includeMetadata"), true).toBool();
            const QString fileNameFmt = options.value(QStringLiteral("fileNameFormat"), QStringLiteral("Use File Name")).toString();
            const QString seqPrefix = sanitizeFileStem(options.value(QStringLiteral("sequentialPrefix")).toString());
            const QString subfolderFmt = options.value(QStringLiteral("subfolderFormat"), QStringLiteral("None")).toString();

            int quality = 88;
            if (jpegQuality.startsWith(QLatin1String("Low"))) quality = 55;
            else if (jpegQuality == QLatin1String("Medium")) quality = 75;
            else if (jpegQuality == QLatin1String("High")) quality = 88;
            else if (jpegQuality == QLatin1String("Maximum")) quality = 98;

            QByteArray outFormat = "jpeg";
            QString outExt = QStringLiteral("jpg");
            if (photoKind == QLatin1String("PNG")) { outFormat = "png"; outExt = QStringLiteral("png"); }
            else if (photoKind == QLatin1String("TIFF")) { outFormat = "tiff"; outExt = QStringLiteral("tiff"); }
            else if (photoKind == QLatin1String("HEIC")) { outFormat = "heic"; outExt = QStringLiteral("heic"); }

            const QList<QByteArray> writable = QImageWriter::supportedImageFormats();
            int seq = 0;
            for (const ExportSnap &s : snaps) {
                if (cancelFlag->load()) {
                    wasCanceled = true;
                    break;
                }
                ++seq;
                const QFileInfo fi(s.origPath);
                QString destDir = to;
                if (!unmodified && subfolderFmt == QLatin1String("Moment Name") && s.hasTaken) {
                    const QDateTime dt = QDateTime::fromMSecsSinceEpoch(s.taken);
                    if (dt.isValid()) {
                        destDir = to + QLatin1Char('/') + dt.toString(QStringLiteral("yyyy-MM-dd"));
                        QDir().mkpath(destDir);
                    }
                }
                QString stem = fi.completeBaseName();
                if (!unmodified) {
                    if (fileNameFmt == QLatin1String("Use Title")) {
                        const QString titled = sanitizeFileStem(s.title);
                        if (!titled.isEmpty()) stem = titled;
                    } else if (fileNameFmt == QLatin1String("Sequential")) {
                        const QString pfx = seqPrefix.isEmpty() ? QStringLiteral("Photo") : seqPrefix;
                        stem = QStringLiteral("%1 - %2").arg(pfx).arg(seq);
                    } else if (fileNameFmt == QLatin1String("Album Name With Number")) {
                        const QString albumStem = sanitizeFileStem(s.albumTitle);
                        if (!albumStem.isEmpty()) stem = QStringLiteral("%1 - %2").arg(albumStem).arg(seq);
                    }
                }

                bool itemOk = false;
                if (unmodified || s.isVideo) {
                    const QString fileName = stem + (fi.suffix().isEmpty() ? QString() : (QLatin1Char('.') + fi.suffix()));
                    const QString target = unique(destDir, fileName);
                    const QString making = destDir + QLatin1String("/.") + QFileInfo(target).fileName()
                        + QStringLiteral(".making-") + QUuid::createUuid().toString(QUuid::Id128);
                    const bool copied = copyKeeping(s.origPath, making);
                    if (cancelFlag->load()) {
                        QFile::remove(making);
                        wasCanceled = true;
                        break;
                    }
                    if (copied && std::rename(QFile::encodeName(making).constData(), QFile::encodeName(target).constData()) == 0)
                        itemOk = true;
                    else
                        QFile::remove(making);
                } else {
                    QString sourcePath = s.origPath;
                    bool editReady = true;
                    if (s.hasEdits) {
                        if (!s.cachedEdit.isEmpty() && QFileInfo(s.cachedEdit).isFile()) {
                            sourcePath = s.cachedEdit;
                        } else {
                            QString rendered;
                            if (renderEditIntoCache(cacheDir, s.origPath, s.editParams, &rendered)) {
                                newlyRendered.append(RenderedItem{s.origPath, s.editParams, rendered});
                                sourcePath = rendered;
                            } else {
                                editReady = false;
                            }
                        }
                    }
                    if (cancelFlag->load()) {
                        wasCanceled = true;
                        break;
                    }
                    if (editReady && QFileInfo(sourcePath).isFile()) {
                        QImageReader reader(sourcePath);
                        reader.setAutoTransform(true);
                        const QSize imgSize = reader.size();
                        const bool safeSz = !imgSize.isValid()
                            || (imgSize.width() <= 32768 && imgSize.height() <= 32768
                                && qint64(imgSize.width()) * imgSize.height() <= 200'000'000LL);
                        QImage image = safeSz ? reader.read() : QImage();
                        if (!image.isNull()) {
                            QList<QPair<QString, QString>> textMeta;
                            if (includeMetadata) {
                                for (const QString &k : reader.textKeys())
                                    textMeta.append({k, reader.text(k)});
                            }
                            if (colorProfile == QLatin1String("sRGB") || colorProfile == QLatin1String("Most Compatible"))
                                image.convertToColorSpace(QColorSpace(QColorSpace::SRgb));
                            else if (colorProfile == QLatin1String("Display P3"))
                                image.convertToColorSpace(QColorSpace(QColorSpace::DisplayP3));
                            else if (colorProfile == QLatin1String("AdobeRGB"))
                                image.convertToColorSpace(QColorSpace(QColorSpace::AdobeRgb));
                            if (!includeMetadata)
                                image.setColorSpace(QColorSpace());

                            int maxSide = 0;
                            if (sizeChoice == QLatin1String("Small")) maxSide = 640;
                            else if (sizeChoice == QLatin1String("Medium")) maxSide = 1280;
                            else if (sizeChoice == QLatin1String("Large")) maxSide = 2048;
                            if (maxSide > 0 && qMax(image.width(), image.height()) > maxSide) {
                                image = image.scaled(maxSide, maxSide, Qt::KeepAspectRatio, Qt::SmoothTransformation);
                            } else if (sizeChoice == QLatin1String("Custom") && customPx > 0) {
                                if (customDim == QLatin1String("Width") && image.width() > customPx)
                                    image = image.scaledToWidth(customPx, Qt::SmoothTransformation);
                                else if (customDim == QLatin1String("Height") && image.height() > customPx)
                                    image = image.scaledToHeight(customPx, Qt::SmoothTransformation);
                                else if (customDim == QLatin1String("Dimension") && qMax(image.width(), image.height()) > customPx)
                                    image = image.scaled(customPx, customPx, Qt::KeepAspectRatio, Qt::SmoothTransformation);
                            }
                            if (outFormat == "jpeg" && image.hasAlphaChannel()) {
                                const QColorSpace cs = image.colorSpace();
                                QImage flat(image.size(), QImage::Format_RGB32);
                                flat.setDotsPerMeterX(image.dotsPerMeterX());
                                flat.setDotsPerMeterY(image.dotsPerMeterY());
                                if (includeMetadata && cs.isValid())
                                    flat.setColorSpace(cs);
                                flat.fill(Qt::white);
                                QPainter p(&flat);
                                p.drawImage(0, 0, image);
                                p.end();
                                image = flat;
                            }

                            const QString target = unique(destDir, stem + QLatin1Char('.') + outExt);
                            const QString making = destDir + QLatin1String("/.") + QFileInfo(target).fileName()
                                + QStringLiteral(".making-") + QUuid::createUuid().toString(QUuid::Id128);
                            bool wrote = false;
                            if (outFormat == "heic") {
                                const QByteArray qtFmt = writable.contains("heic") ? QByteArray("heic")
                                                                                   : (writable.contains("heif") ? QByteArray("heif") : QByteArray());
                                if (!qtFmt.isEmpty()) {
                                    QImageWriter writer(making, qtFmt);
                                    writer.setQuality(quality);
                                    for (const auto &[k, v] : textMeta)
                                        writer.setText(k, v);
                                    wrote = writer.write(image);
                                } else {
                                    const QString heifEnc = QStandardPaths::findExecutable(QStringLiteral("heif-enc"));
                                    if (!heifEnc.isEmpty()) {
                                        const QString tmpPng = making + QStringLiteral(".png");
                                        if (QImageWriter(tmpPng, "png").write(image)) {
                                            QStringList heifArgs{QStringLiteral("-q"), QString::number(quality)};
                                            if (!includeMetadata)
                                                heifArgs << QStringLiteral("--no-exif");
                                            heifArgs << QStringLiteral("-o") << making << tmpPng;
                                            wrote = (runBoundedProcess(heifEnc, heifArgs, 60000, cancelFlag) && QFileInfo(making).size() > 0);
                                        }
                                        QFile::remove(tmpPng);
                                    }
                                }
                            } else {
                                QImageWriter writer(making, outFormat);
                                if (outFormat == "jpeg")
                                    writer.setQuality(quality);
                                for (const auto &[k, v] : textMeta)
                                    writer.setText(k, v);
                                wrote = writer.write(image);
                                if (wrote && includeMetadata && outFormat == "jpeg")
                                    spliceExportJpegMetadata(s.origPath, making);
                            }
                            if (cancelFlag->load()) {
                                QFile::remove(making);
                                wasCanceled = true;
                                break;
                            }
                            if (wrote && std::rename(QFile::encodeName(making).constData(), QFile::encodeName(target).constData()) == 0)
                                itemOk = true;
                            else
                                QFile::remove(making);
                        }
                    }
                }
                if (itemOk)
                    ++written;
                else
                    failedNames.append(fi.fileName());
                ++done;
                if (QCoreApplication *app = QCoreApplication::instance()) {
                    QMetaObject::invokeMethod(app, [self, jobId, done]() {
                        if (self && self->m_activePrepareJobId == jobId && self->m_preparingEdits) {
                            self->m_prepareDone = done;
                            Q_EMIT self->prepareEditsChanged();
                        }
                    }, Qt::QueuedConnection);
                }
            }

            if (QCoreApplication *app = QCoreApplication::instance()) {
                QMetaObject::invokeMethod(app, [self, jobId, written, total = int(snaps.size()), failedNames, wasCanceled, newlyRendered]() {
                    if (!self)
                        return;
                    for (const RenderedItem &r : newlyRendered) {
                        if (self->m_edits.contains(r.origPath) && self->m_edits.value(r.origPath) == r.params) {
                            const QString prev = self->m_editFiles.value(r.origPath);
                            self->m_editFiles.insert(r.origPath, r.renderedPath);
                            self->m_editRenderErrors.remove(r.origPath);
                            if (!prev.isEmpty() && prev != r.renderedPath)
                                self->removeSupersededEditFile(prev);
                        } else {
                            QFile::remove(r.renderedPath);
                        }
                    }
                    self->m_lastActionFailures = failedNames;
                    Q_EMIT self->exportFinished(jobId, written, total, failedNames, wasCanceled);
                    if (self->m_activePrepareJobId == jobId) {
                        self->m_activePrepareJobId = 0;
                        self->startNextPrepareJob();
                    }
                }, Qt::QueuedConnection);
            }
        });
        return;
    }

    struct PrepItem {
        QString origPath;
        bool needsRender = false;
        QVariantMap params;
    };
    QList<PrepItem> items;
    items.reserve(job.paths.size());
    int missingCount = 0;
    for (const QString &p : job.paths) {
        PrepItem item;
        item.origPath = p;
        if (m_edits.contains(p)) {
            const QString cached = m_editFiles.value(p);
            if (cached.isEmpty() || !QFileInfo(cached).isFile()) {
                item.needsRender = true;
                item.params = m_edits.value(p);
                ++missingCount;
            }
        }
        items.append(item);
    }

    if (missingCount == 0) {
        m_prepareCancel.reset();
        QPointer<Library> self(this);
        const QStringList readyNow = job.paths;
        QMetaObject::invokeMethod(this, [self, jobId, readyNow]() {
            if (!self)
                return;
            Q_EMIT self->editsPrepared(jobId, readyNow, {}, false);
            if (self->m_activePrepareJobId == jobId) {
                self->m_activePrepareJobId = 0;
                self->startNextPrepareJob();
            }
        }, Qt::QueuedConnection);
        return;
    }

    auto cancelFlag = std::make_shared<std::atomic<bool>>(false);
    m_prepareCancel = cancelFlag;
    m_preparingEdits = true;
    m_prepareDone = 0;
    m_prepareTotal = missingCount;
    m_prepareLabel = job.label;
    Q_EMIT prepareEditsChanged();

    const QString cacheDir = m_cache;
    QPointer<Library> self(this);
    m_editPool.start([self, job, jobId, items, cacheDir, cancelFlag]() {
        struct RenderedItem {
            QString origPath;
            QVariantMap params;
            QString renderedPath;
        };
        struct FailedItem {
            QString origPath;
            QVariantMap params;
        };
        QList<RenderedItem> newlyRendered;
        QList<FailedItem> failedItems;
        int done = 0;
        for (const PrepItem &it : items) {
            if (cancelFlag->load()) {
                if (QCoreApplication *app = QCoreApplication::instance()) {
                    QMetaObject::invokeMethod(app, [self, jobId, newlyRendered]() {
                        if (!self)
                            return;
                        for (const RenderedItem &r : newlyRendered) {
                            if (self->m_edits.contains(r.origPath) && self->m_edits.value(r.origPath) == r.params) {
                                const QString prev = self->m_editFiles.value(r.origPath);
                                self->m_editFiles.insert(r.origPath, r.renderedPath);
                                self->m_editRenderErrors.remove(r.origPath);
                                if (!prev.isEmpty() && prev != r.renderedPath)
                                    self->removeSupersededEditFile(prev);
                            } else {
                                QFile::remove(r.renderedPath);
                            }
                        }
                        Q_EMIT self->editsPrepared(jobId, {}, {}, true);
                        if (self->m_activePrepareJobId == jobId) {
                            self->m_activePrepareJobId = 0;
                            self->startNextPrepareJob();
                        }
                    }, Qt::QueuedConnection);
                }
                return;
            }
            if (!it.needsRender)
                continue;
            QString renderedPath;
            if (renderEditIntoCache(cacheDir, it.origPath, it.params, &renderedPath)) {
                newlyRendered.append(RenderedItem{it.origPath, it.params, renderedPath});
            } else {
                failedItems.append(FailedItem{it.origPath, it.params});
            }
            ++done;
            if (QCoreApplication *app = QCoreApplication::instance()) {
                QMetaObject::invokeMethod(app, [self, jobId, done]() {
                    if (self && self->m_activePrepareJobId == jobId && self->m_preparingEdits) {
                        self->m_prepareDone = done;
                        Q_EMIT self->prepareEditsChanged();
                    }
                }, Qt::QueuedConnection);
            }
        }
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(app, [self, job, jobId, newlyRendered, failedItems]() {
                if (!self)
                    return;
                bool touched = false;
                for (const RenderedItem &r : newlyRendered) {
                    if (self->m_edits.contains(r.origPath) && self->m_edits.value(r.origPath) == r.params) {
                        const QString prev = self->m_editFiles.value(r.origPath);
                        self->m_editFiles.insert(r.origPath, r.renderedPath);
                        self->m_editRenderErrors.remove(r.origPath);
                        if (!prev.isEmpty() && prev != r.renderedPath)
                            self->removeSupersededEditFile(prev);
                        touched = true;
                    } else {
                        // Edit was changed or reverted while rendering: discard stale render file!
                        QFile::remove(r.renderedPath);
                    }
                }
                QSet<QString> currentFailed;
                for (const FailedItem &f : failedItems) {
                    if (self->m_edits.contains(f.origPath) && self->m_edits.value(f.origPath) == f.params) {
                        self->m_editRenderErrors.insert(f.origPath, QStringLiteral("Showing original — saved edits couldn’t be rendered."));
                        currentFailed.insert(f.origPath);
                        touched = true;
                    }
                }
                if (touched)
                    self->tell(false, {});

                // Re-check every path in job.paths against CURRENT m_edits:
                // - If an edit was removed meanwhile, use the original (ready!).
                // - If an edit was changed meanwhile and its new render isn't cached yet,
                //   re-queue this job at the front so the waiting action gets the newer render!
                bool needsReRender = false;
                QStringList readyPaths;
                QStringList failedPaths;
                for (const QString &p : job.paths) {
                    if (currentFailed.contains(p)) {
                        failedPaths.append(p);
                        continue;
                    }
                    if (!self->m_edits.contains(p)) {
                        readyPaths.append(p);
                        continue;
                    }
                    const QString curCached = self->m_editFiles.value(p);
                    if (!curCached.isEmpty() && QFileInfo(curCached).isFile()) {
                        readyPaths.append(p);
                    } else {
                        needsReRender = true;
                    }
                }
                if (needsReRender && job.retryCount < 4) {
                    PrepareJob retryJob = job;
                    retryJob.retryCount += 1;
                    self->m_prepareQueue.prepend(retryJob);
                    if (self->m_activePrepareJobId == jobId) {
                        self->m_activePrepareJobId = 0;
                        self->startNextPrepareJob();
                    }
                    return;
                }
                if (needsReRender) {
                    for (const QString &p : job.paths) {
                        if (!readyPaths.contains(p) && !failedPaths.contains(p))
                            failedPaths.append(p);
                    }
                }
                Q_EMIT self->editsPrepared(jobId, readyPaths, failedPaths, false);
                if (self->m_activePrepareJobId == jobId) {
                    self->m_activePrepareJobId = 0;
                    self->startNextPrepareJob();
                }
            }, Qt::QueuedConnection);
        }
    });
}

void Library::ensureEditRenderedAsync(const QString &path) const
{
    if (path.isEmpty() || !m_edits.contains(path) || m_renderingEdits.contains(path) || m_editRenderErrors.contains(path))
        return;
    const QVariantMap params = m_edits.value(path);
    const QString cacheDir = m_cache;
    auto shutdownCancel = m_shutdownCancel;
    m_renderingEdits.insert(path);
    QPointer<Library> self(const_cast<Library *>(this));
    m_editPool.start([self, path, params, cacheDir, shutdownCancel]() {
        if (shutdownCancel && shutdownCancel->load())
            return;
        QString finalPath;
        const bool ok = renderEditIntoCache(cacheDir, path, params, &finalPath);
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(app, [self, path, params, finalPath, ok]() {
                if (!self)
                    return;
                self->m_renderingEdits.remove(path);
                if (!self->m_edits.contains(path) || self->m_edits.value(path) != params) {
                    if (ok && !finalPath.isEmpty())
                        QFile::remove(finalPath);
                    return;
                }
                if (!ok) {
                    const QString msg = QStringLiteral("Showing original — saved edits couldn’t be rendered.");
                    self->m_editRenderErrors.insert(path, msg);
                    Q_EMIT self->saveError(msg);
                    self->tell(false, {path});
                    return;
                }
                const QString prev = self->m_editFiles.value(path);
                self->m_editFiles.insert(path, finalPath);
                self->m_editRenderErrors.remove(path);
                if (!prev.isEmpty() && prev != finalPath)
                    self->removeSupersededEditFile(prev);
                self->tell(false, {path});
            }, Qt::QueuedConnection);
        }
    });
}

QUrl Library::editedUrl(const QString &path) const
{
    const QString out = m_editFiles.value(path);
    if (!out.isEmpty() && QFileInfo::exists(out)) {
        QUrl u = QUrl::fromLocalFile(out);
        u.setQuery(QStringLiteral("rev=%1").arg(m_revision));
        return u;
    }
    if (m_edits.contains(path))
        ensureEditRenderedAsync(path);
    return {};
}

bool Library::applyEdits(const QString &path, const QVariantMap &params)
{
    QString outPath, stagedPath;
    if (!renderEditStaged(path, params, &outPath, &stagedPath))
        return false;
    const bool hadEdits = m_edits.contains(path);
    const QVariantMap prevEdits = m_edits.value(path);
    const bool hadFile = m_editFiles.contains(path);
    const QString prevFile = m_editFiles.value(path);
    m_edits.insert(path, params);
    m_editFiles.insert(path, outPath);
    if (!commitSave(QStringLiteral("photo edits"))) {
        QFile::remove(stagedPath);
        hadEdits ? void(m_edits.insert(path, prevEdits)) : void(m_edits.remove(path));
        hadFile ? void(m_editFiles.insert(path, prevFile)) : void(m_editFiles.remove(path));
        return false;
    }
    if (std::rename(QFile::encodeName(stagedPath).constData(),
                    QFile::encodeName(outPath).constData()) != 0) {
        QFile::remove(stagedPath);
        hadEdits ? void(m_edits.insert(path, prevEdits)) : void(m_edits.remove(path));
        hadFile ? void(m_editFiles.insert(path, prevFile)) : void(m_editFiles.remove(path));
        save();
        Q_EMIT saveError(QStringLiteral("Couldn’t write rendered photo edits."));
        return false;
    }
    if (hadFile && !prevFile.isEmpty() && prevFile != outPath)
        removeSupersededEditFile(prevFile);
    m_editRenderErrors.remove(path);
    tell(false, {path});
    return true;
}

QVariantMap Library::autoEnhance(const QString &path)
{
    if (!QFileInfo(path).isFile())
        return {};
    QImageReader reader(path);
    reader.setAutoTransform(true);
    const QSize imgSize = reader.size();
    if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                              || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL))
        return {};
    const QImage src = reader.read();
    if (src.isNull())
        return {};
    QVariantMap next = computeAutoEnhance(src);
    if (m_edits.contains(path))
        next.insert(QStringLiteral("crop"), m_edits.value(path).value(QStringLiteral("crop"), QStringLiteral("original")));
    if (!applyEdits(path, next))
        return {};
    return next;
}

void Library::revertEdits(const QString &path)
{
    const bool had = m_edits.contains(path);
    const QVariantMap prevEdits = m_edits.value(path);
    const QString prevFile = m_editFiles.value(path);
    m_edits.remove(path);
    m_editFiles.remove(path);
    if (had) {
        if (!commitSave(QStringLiteral("reverted edits"))) {
            m_edits.insert(path, prevEdits);
            if (!prevFile.isEmpty())
                m_editFiles.insert(path, prevFile);
            return;
        }
        if (!prevFile.isEmpty())
            removeSupersededEditFile(prevFile);
        m_editRenderErrors.remove(path);
        tell(false, {path});
    } else if (!prevFile.isEmpty()) {
        removeSupersededEditFile(prevFile);
    }
}

int Library::duplicate(const QStringList &paths)
{
    int made = 0;
    QStringList editCopies;
    const QSet<QString> prevFav = m_favorites;
    const QHash<QString, QString> prevTitles = m_titles;
    const QHash<QString, QString> prevCaptions = m_captions;
    const QHash<QString, QStringList> prevKeywords = m_keywords;
    const QHash<QString, QVariantMap> prevEdits = m_edits;
    for (const QString &path : paths) {
        const QFileInfo fi(path);
        if (!fi.exists() || !fi.isFile())
            continue;
        const QString dir = fi.absolutePath();
        const QString stem = fi.completeBaseName();
        const QString ext = fi.suffix().isEmpty() ? QString() : (QLatin1Char('.') + fi.suffix());
        QString dest = dir + QLatin1Char('/') + stem + QStringLiteral(" copy") + ext;
        for (int n = 2; QFileInfo::exists(dest) && n < 10000; ++n)
            dest = dir + QLatin1Char('/') + stem + QStringLiteral(" copy %1").arg(n) + ext;
        if (QFileInfo::exists(dest) || !copyKeeping(path, dest))
            continue;
        ++made;
        if (m_favorites.contains(path))
            m_favorites.insert(dest);
        if (m_titles.contains(path))
            m_titles.insert(dest, m_titles.value(path));
        if (m_captions.contains(path))
            m_captions.insert(dest, m_captions.value(path));
        if (m_keywords.contains(path))
            m_keywords.insert(dest, m_keywords.value(path));
        if (m_edits.contains(path)) {
            m_edits.insert(dest, m_edits.value(path));
            editCopies.append(dest);
        }
    }
    if (made == 0 && !paths.isEmpty()) {
        Q_EMIT saveError(QStringLiteral("Couldn’t duplicate selected photos. Check folder permissions and disk space."));
        return 0;
    }
    if (made > 0) {
        if (!commitSave(QStringLiteral("duplicated photo metadata"))) {
            m_favorites = prevFav;
            m_titles = prevTitles;
            m_captions = prevCaptions;
            m_keywords = prevKeywords;
            m_edits = prevEdits;
        } else {
            for (const QString &dest : editCopies)
                applyEdits(dest, m_edits.value(dest));
        }
        rescan();
    }
    return made;
}

void Library::copy(const QStringList &paths)
{
    m_lastActionFailures.clear();
    if (paths.isEmpty())
        return;
    QStringList resolved;
    resolved.reserve(paths.size());
    for (const QString &path : paths) {
        bool failed = false;
        const QString eff = resolvedFileFor(path, &failed);
        if (failed || eff.isEmpty() || !QFileInfo(eff).isFile()) {
            m_lastActionFailures.append(QFileInfo(path).fileName());
            continue;
        }
        resolved.append(eff);
    }
    if (!resolved.isEmpty()) {
        auto *mime = new QMimeData;
        QList<QUrl> urls;
        QSet<QString> nextPins;
        const QString editsPrefix = m_cache + QStringLiteral("/edits/");
        for (const QString &path : std::as_const(resolved)) {
            urls.append(QUrl::fromLocalFile(path));
            if (path.startsWith(editsPrefix))
                nextPins.insert(path);
        }
        mime->setUrls(urls);
        const quint64 gen = ++m_clipboardGen;
        mime->setData(QStringLiteral("application/x-ambrosia-photos-clip-id"), QByteArray::number(gen));
        if (resolved.size() == 1 && QFileInfo(resolved.first()).isFile()) {
            QImageReader reader(resolved.first());
            reader.setAutoTransform(true);
            const QSize imgSize = reader.size();
            const bool safeSize = !imgSize.isValid()
                || (imgSize.width() <= 32768 && imgSize.height() <= 32768
                    && qint64(imgSize.width()) * imgSize.height() <= 200'000'000LL);
            const QImage picture = safeSize ? reader.read() : QImage();
            if (!picture.isNull())
                mime->setImageData(picture);
        }
        if (QClipboard *cb = QGuiApplication::clipboard()) {
            // Release any old deferred renders that are NOT part of this new copy.
            const QSet<QString> liveValues(m_editFiles.cbegin(), m_editFiles.cend());
            QSet<QString> stillDeferred;
            for (const QString &p : std::as_const(m_deferredDeleteEdits)) {
                if (nextPins.contains(p))
                    stillDeferred.insert(p);
                else if (!liveValues.contains(p))
                    QFile::remove(p);
            }
            m_deferredDeleteEdits = stillDeferred;
            m_clipboardPinnedFiles = nextPins;
            m_settingClipboard = true;
            cb->setMimeData(mime);
            m_settingClipboard = false;
        } else {
            delete mime;
        }
    }
}

QStringList Library::addresses(const QStringList &paths) const
{
    QStringList all;
    all.reserve(paths.size());
    for (const QString &path : paths)
        all.append(QUrl::fromLocalFile(path).toString(QUrl::FullyEncoded));
    return all;
}

void Library::bringIn(const QList<QUrl> &files, bool copyFiles)
{
    const QString root = m_root;
    const QPointer<Library> self(this);
    QThreadPool::globalInstance()->start([=] {
        QStringList sources;
        for (const QUrl &url : files) {
            if (!url.isLocalFile() && !url.scheme().isEmpty())
                continue;
            const QFileInfo info(url.isLocalFile() ? url.toLocalFile() : url.toString());
            if (info.isDir()) {
                QDirIterator inside(info.filePath(), QDir::Files | QDir::NoSymLinks, QDirIterator::Subdirectories);
                while (inside.hasNext() && sources.size() < 20000) {
                    const QFileInfo fi = inside.nextFileInfo();
                    if (fi.isFile())
                        sources.append(fi.filePath());
                }
            } else if (info.isFile() && sources.size() < 20000) {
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
            const QString dest = unique(folder, QFileInfo(source).fileName());
            const bool ok = copyFiles ? copyKeeping(source, dest) : QFile::link(source, dest);
            if (ok)
                ++count;
        }
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(app, [self, count] {
                if (!self)
                    return;
                if (count > 0)
                    self->rescan();
                Q_EMIT self->brought(count);
            }, Qt::QueuedConnection);
        }
    });
}

namespace
{
void resetExportExifOrientation(QByteArray &payload)
{
    if (payload.size() < 14 || !payload.startsWith(QByteArray("Exif\0\0", 6)))
        return;
    const int tiff = 6;
    const auto u8 = [&](int o) -> quint8 { return static_cast<quint8>(payload.at(o)); };
    const bool le = (payload.at(tiff) == 'I' && payload.at(tiff + 1) == 'I');
    const bool be = (payload.at(tiff) == 'M' && payload.at(tiff + 1) == 'M');
    if (!le && !be)
        return;
    const auto u16 = [&](int o) -> quint16 {
        return le ? static_cast<quint16>(u8(o) | (u8(o + 1) << 8))
                  : static_cast<quint16>((u8(o) << 8) | u8(o + 1));
    };
    const auto u32 = [&](int o) -> quint32 {
        return le ? (quint32(u8(o)) | (quint32(u8(o + 1)) << 8) | (quint32(u8(o + 2)) << 16) | (quint32(u8(o + 3)) << 24))
                  : ((quint32(u8(o)) << 24) | (quint32(u8(o + 1)) << 16) | (quint32(u8(o + 2)) << 8) | quint32(u8(o + 3)));
    };
    if (u16(tiff + 2) != 0x002A)
        return;
    const quint32 ifdOff = u32(tiff + 4);
    if (ifdOff > static_cast<quint32>(payload.size() - tiff - 2))
        return;
    const int ifd = tiff + static_cast<int>(ifdOff);
    const int count = u16(ifd);
    for (int i = 0; i < count; ++i) {
        const int entry = ifd + 2 + i * 12;
        if (entry + 12 > payload.size())
            break;
        if (u16(entry) == 0x0112 && u16(entry + 2) == 3 && u32(entry + 4) == 1) {
            payload[entry + 8] = le ? char(1) : char(0);
            payload[entry + 9] = le ? char(0) : char(1);
            break;
        }
    }
}

bool spliceExportJpegMetadata(const QString &srcPath, const QString &dstPath)
{
    constexpr qint64 maxJpegBytes = 128ll << 20;
    if (!QFileInfo(srcPath).isFile())
        return false;
    QFile sf(srcPath);
    if (!sf.open(QIODevice::ReadOnly) || sf.size() <= 0 || sf.size() > maxJpegBytes)
        return false;
    const QByteArray src = sf.read(maxJpegBytes + 1);
    if (src.size() > maxJpegBytes || src.size() < 4 || static_cast<quint8>(src[0]) != 0xFF || static_cast<quint8>(src[1]) != 0xD8)
        return false;

    QByteArray preserved;
    bool hasIcc = false;
    int pos = 2;
    while (pos + 4 <= src.size()) {
        if (static_cast<quint8>(src[pos]) != 0xFF)
            break;
        while (pos < src.size() && static_cast<quint8>(src[pos]) == 0xFF)
            ++pos;
        if (pos >= src.size())
            break;
        const quint8 marker = static_cast<quint8>(src[pos++]);
        if (marker == 0xDA || marker == 0xD9)
            break;
        if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7))
            continue;
        if (pos + 2 > src.size())
            break;
        const int segLen = (static_cast<quint8>(src[pos]) << 8) | static_cast<quint8>(src[pos + 1]);
        if (segLen < 2 || pos + segLen > src.size())
            break;
        if (marker == 0xE1 || marker == 0xE2 || marker == 0xED || marker == 0xFE) {
            QByteArray payload = src.mid(pos + 2, segLen - 2);
            if (marker == 0xE1)
                resetExportExifOrientation(payload);
            if (marker == 0xE2 && payload.startsWith("ICC_PROFILE"))
                hasIcc = true;
            preserved.append(char(0xFF));
            preserved.append(static_cast<char>(marker));
            preserved.append(static_cast<char>((segLen >> 8) & 0xFF));
            preserved.append(static_cast<char>(segLen & 0xFF));
            preserved.append(payload);
        }
        pos += segLen;
    }
    if (preserved.isEmpty())
        return true;

    if (!QFileInfo(dstPath).isFile())
        return false;
    QFile df(dstPath);
    if (!df.open(QIODevice::ReadOnly) || df.size() <= 0 || df.size() > maxJpegBytes)
        return false;
    const QByteArray dst = df.read(maxJpegBytes + 1);
    df.close();
    if (dst.size() > maxJpegBytes || dst.size() < 4 || static_cast<quint8>(dst[0]) != 0xFF || static_cast<quint8>(dst[1]) != 0xD8)
        return false;

    QByteArray out;
    out.reserve(dst.size() + preserved.size());
    out.append(dst.left(2));
    int dpos = 2;
    if (dpos + 4 <= dst.size() && static_cast<quint8>(dst[dpos]) == 0xFF && static_cast<quint8>(dst[dpos + 1]) == 0xE0) {
        const int len = (static_cast<quint8>(dst[dpos + 2]) << 8) | static_cast<quint8>(dst[dpos + 3]);
        if (len >= 2 && dpos + 2 + len <= dst.size()) {
            out.append(dst.mid(dpos, 2 + len));
            dpos += 2 + len;
        }
    }
    out.append(preserved);
    while (hasIcc && dpos + 4 <= dst.size() && static_cast<quint8>(dst[dpos]) == 0xFF && static_cast<quint8>(dst[dpos + 1]) == 0xE2) {
        const int len = (static_cast<quint8>(dst[dpos + 2]) << 8) | static_cast<quint8>(dst[dpos + 3]);
        if (len >= 2 && dpos + 2 + len <= dst.size() && dst.mid(dpos + 4, qMin(11, len - 2)) == "ICC_PROFILE")
            dpos += 2 + len;
        else
            break;
    }
    out.append(dst.mid(dpos));

    QSaveFile outFile(dstPath);
    if (!outFile.open(QIODevice::WriteOnly))
        return false;
    if (outFile.write(out) != out.size()) {
        outFile.cancelWriting();
        return false;
    }
    return outFile.commit();
}

QString sanitizeFileStem(QString s)
{
    s = s.trimmed();
    s.replace(QLatin1Char('/'), QLatin1Char('-'));
    s.replace(QLatin1Char('\\'), QLatin1Char('-'));
    s.replace(QLatin1Char(':'), QLatin1Char('-'));
    return s;
}
} // namespace

int Library::sendOut(const QStringList &paths, const QUrl &folder, const QVariantMap &options)
{
    m_lastActionFailures.clear();
    const QString to = folder.isLocalFile() ? folder.toLocalFile() : folder.toString();
    if (!QFileInfo(to).isDir()) {
        for (const QString &path : paths)
            m_lastActionFailures.append(QFileInfo(path).fileName());
        return 0;
    }

    const bool unmodified = options.isEmpty() || options.value(QStringLiteral("unmodified")).toBool();
    const QString photoKind = options.value(QStringLiteral("photoKind"), QStringLiteral("JPEG")).toString();
    const QString jpegQuality = options.value(QStringLiteral("jpegQuality"), QStringLiteral("High")).toString();
    const QString colorProfile = options.value(QStringLiteral("colorProfile"), QStringLiteral("Most Compatible")).toString();
    const QString sizeChoice = options.value(QStringLiteral("sizeChoice"), QStringLiteral("Full Size")).toString();
    const QString customDim = options.value(QStringLiteral("customDimension"), QStringLiteral("Dimension")).toString();
    const int customPx = options.value(QStringLiteral("customPixels")).toString().trimmed().toInt();
    const bool includeMetadata = options.value(QStringLiteral("includeMetadata"), true).toBool();
    const QString fileNameFmt = options.value(QStringLiteral("fileNameFormat"), QStringLiteral("Use File Name")).toString();
    const QString seqPrefix = sanitizeFileStem(options.value(QStringLiteral("sequentialPrefix")).toString());
    const QString subfolderFmt = options.value(QStringLiteral("subfolderFormat"), QStringLiteral("None")).toString();

    int quality = 88;
    if (jpegQuality.startsWith(QLatin1String("Low")))
        quality = 55;
    else if (jpegQuality == QLatin1String("Medium"))
        quality = 75;
    else if (jpegQuality == QLatin1String("High"))
        quality = 88;
    else if (jpegQuality == QLatin1String("Maximum"))
        quality = 98;

    QByteArray outFormat = "jpeg";
    QString outExt = QStringLiteral("jpg");
    if (photoKind == QLatin1String("PNG")) {
        outFormat = "png";
        outExt = QStringLiteral("png");
    } else if (photoKind == QLatin1String("TIFF")) {
        outFormat = "tiff";
        outExt = QStringLiteral("tiff");
    } else if (photoKind == QLatin1String("HEIC")) {
        outFormat = "heic";
        outExt = QStringLiteral("heic");
    }

    const QList<QByteArray> writable = QImageWriter::supportedImageFormats();
    int count = 0;
    int seq = 0;
    for (const QString &path : paths) {
        ++seq;
        const QFileInfo fi(path);
        const int row = m_rows.value(path, -1);
        const bool isVideo = (row >= 0 && row < m_photos.size() && m_photos[row].duration > 0);

        // Determine destination folder (optional Moment Name date subfolder).
        QString destDir = to;
        if (!unmodified && subfolderFmt == QLatin1String("Moment Name") && row >= 0 && row < m_photos.size()) {
            const QDateTime dt = QDateTime::fromMSecsSinceEpoch(m_photos[row].taken);
            if (dt.isValid()) {
                destDir = to + QLatin1Char('/') + dt.toString(QStringLiteral("yyyy-MM-dd"));
                QDir().mkpath(destDir);
            }
        }

        // Determine base stem according to fileNameFormat.
        QString stem = fi.completeBaseName();
        if (!unmodified) {
            if (fileNameFmt == QLatin1String("Use Title")) {
                const QString titled = sanitizeFileStem(m_titles.value(path));
                if (!titled.isEmpty())
                    stem = titled;
            } else if (fileNameFmt == QLatin1String("Sequential")) {
                const QString pfx = seqPrefix.isEmpty() ? QStringLiteral("Photo") : seqPrefix;
                stem = QStringLiteral("%1 - %2").arg(pfx).arg(seq);
            } else if (fileNameFmt == QLatin1String("Album Name With Number")) {
                QString albumTitle;
                for (const Album &al : m_albums) {
                    if (al.photos.contains(path)) {
                        albumTitle = sanitizeFileStem(al.name);
                        break;
                    }
                }
                if (!albumTitle.isEmpty())
                    stem = QStringLiteral("%1 - %2").arg(albumTitle).arg(seq);
            }
        }

        if (unmodified || isVideo) {
            const QString fileName = stem + (fi.suffix().isEmpty() ? QString() : (QLatin1Char('.') + fi.suffix()));
            if (copyKeeping(path, unique(destDir, fileName)))
                ++count;
            else
                m_lastActionFailures.append(fi.fileName());
            continue;
        }

        bool editFailed = false;
        const QString sourcePath = resolvedFileFor(path, &editFailed);
        if (editFailed || sourcePath.isEmpty() || !QFileInfo(sourcePath).isFile()) {
            m_lastActionFailures.append(fi.fileName());
            continue;
        }
        QImageReader reader(sourcePath);
        reader.setAutoTransform(true);
        const QSize imgSize = reader.size();
        if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                                  || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL)) {
            m_lastActionFailures.append(fi.fileName());
            continue;
        }
        QImage image = reader.read();
        if (image.isNull()) {
            m_lastActionFailures.append(fi.fileName());
            continue;
        }
        // Only apply edits when reading the unedited original directly (never double-apply
        // on top of an already-rendered cache file from resolvedFileFor!).
        if (sourcePath == path && m_edits.contains(path)) {
            const QImage rendered = renderPhotoEdits(image, m_edits.value(path));
            if (!rendered.isNull())
                image = rendered;
        }

        QList<QPair<QString, QString>> textMeta;
        if (includeMetadata) {
            for (const QString &k : reader.textKeys())
                textMeta.append({k, reader.text(k)});
        }

        // Apply Color Profile conversion.
        if (colorProfile == QLatin1String("sRGB") || colorProfile == QLatin1String("Most Compatible"))
            image.convertToColorSpace(QColorSpace(QColorSpace::SRgb));
        else if (colorProfile == QLatin1String("Display P3"))
            image.convertToColorSpace(QColorSpace(QColorSpace::DisplayP3));
        else if (colorProfile == QLatin1String("AdobeRGB"))
            image.convertToColorSpace(QColorSpace(QColorSpace::AdobeRgb));

        if (!includeMetadata)
            image.setColorSpace(QColorSpace());

        // Apply Size scaling (never upscale).
        int maxSide = 0;
        if (sizeChoice == QLatin1String("Small"))
            maxSide = 640;
        else if (sizeChoice == QLatin1String("Medium"))
            maxSide = 1280;
        else if (sizeChoice == QLatin1String("Large"))
            maxSide = 2048;

        if (maxSide > 0 && qMax(image.width(), image.height()) > maxSide) {
            image = image.scaled(maxSide, maxSide, Qt::KeepAspectRatio, Qt::SmoothTransformation);
        } else if (sizeChoice == QLatin1String("Custom") && customPx > 0) {
            if (customDim == QLatin1String("Width") && image.width() > customPx)
                image = image.scaledToWidth(customPx, Qt::SmoothTransformation);
            else if (customDim == QLatin1String("Height") && image.height() > customPx)
                image = image.scaledToHeight(customPx, Qt::SmoothTransformation);
            else if (customDim == QLatin1String("Dimension") && qMax(image.width(), image.height()) > customPx)
                image = image.scaled(customPx, customPx, Qt::KeepAspectRatio, Qt::SmoothTransformation);
        }

        // Flatten alpha on white for JPEG output.
        if (outFormat == "jpeg" && image.hasAlphaChannel()) {
            const QColorSpace cs = image.colorSpace();
            QImage flat(image.size(), QImage::Format_RGB32);
            flat.setDotsPerMeterX(image.dotsPerMeterX());
            flat.setDotsPerMeterY(image.dotsPerMeterY());
            if (includeMetadata && cs.isValid())
                flat.setColorSpace(cs);
            flat.fill(Qt::white);
            QPainter p(&flat);
            p.drawImage(0, 0, image);
            p.end();
            image = flat;
        }

        const QString target = unique(destDir, stem + QLatin1Char('.') + outExt);
        const QString making = destDir + QLatin1String("/.") + QFileInfo(target).fileName()
            + QStringLiteral(".making-") + QUuid::createUuid().toString(QUuid::Id128);
        bool wrote = false;
        if (outFormat == "heic") {
            const QByteArray qtFmt = writable.contains("heic") ? QByteArray("heic")
                                                               : (writable.contains("heif") ? QByteArray("heif") : QByteArray());
            if (!qtFmt.isEmpty()) {
                QImageWriter writer(making, qtFmt);
                writer.setQuality(quality);
                for (const auto &[k, v] : textMeta)
                    writer.setText(k, v);
                wrote = writer.write(image);
            } else {
                const QString heifEnc = QStandardPaths::findExecutable(QStringLiteral("heif-enc"));
                if (!heifEnc.isEmpty()) {
                    const QString tmpPng = making + QStringLiteral(".png");
                    if (QImageWriter(tmpPng, "png").write(image)) {
                        QStringList heifArgs{QStringLiteral("-q"), QString::number(quality)};
                        if (!includeMetadata)
                            heifArgs << QStringLiteral("--no-exif");
                        heifArgs << QStringLiteral("-o") << making << tmpPng;
                        wrote = (runBoundedProcess(heifEnc, heifArgs, 60000) && QFileInfo(making).size() > 0);
                    }
                    QFile::remove(tmpPng);
                }
            }
        } else {
            QImageWriter writer(making, outFormat);
            if (outFormat == "jpeg")
                writer.setQuality(quality);
            for (const auto &[k, v] : textMeta)
                writer.setText(k, v);
            wrote = writer.write(image);
            if (wrote && includeMetadata && outFormat == "jpeg")
                spliceExportJpegMetadata(path, making);
        }

        if (wrote && std::rename(QFile::encodeName(making).constData(), QFile::encodeName(target).constData()) == 0) {
            ++count;
        } else {
            QFile::remove(making);
            m_lastActionFailures.append(fi.fileName());
        }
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
    info.insert(QStringLiteral("caption"), m_captions.value(path));
    info.insert(QStringLiteral("keywords"), m_keywords.value(path));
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
    // Tokenize search query with quoted phrases ("...") and -negation.
    QStringList words;
    {
        const QString raw = m_query.trimmed().toLower();
        qsizetype i = 0;
        while (i < raw.size()) {
            while (i < raw.size() && raw.at(i).isSpace())
                ++i;
            if (i >= raw.size())
                break;
            QString tok;
            if (raw.at(i) == QLatin1Char('-') && i + 1 < raw.size() && raw.at(i + 1) == QLatin1Char('"')) {
                tok += QLatin1Char('-');
                i += 2;
                while (i < raw.size() && raw.at(i) != QLatin1Char('"'))
                    tok += raw.at(i++);
                if (i < raw.size() && raw.at(i) == QLatin1Char('"'))
                    ++i;
            } else if (raw.at(i) == QLatin1Char('"')) {
                ++i;
                while (i < raw.size() && raw.at(i) != QLatin1Char('"'))
                    tok += raw.at(i++);
                if (i < raw.size() && raw.at(i) == QLatin1Char('"'))
                    ++i;
            } else {
                while (i < raw.size() && !raw.at(i).isSpace()) {
                    if (raw.at(i) == QLatin1Char('"')) {
                        ++i;
                        while (i < raw.size() && raw.at(i) != QLatin1Char('"'))
                            tok += raw.at(i++);
                        if (i < raw.size() && raw.at(i) == QLatin1Char('"'))
                            ++i;
                    } else {
                        tok += raw.at(i++);
                    }
                }
            }
            if (!tok.isEmpty() && tok != QLatin1String("-"))
                words.append(tok);
        }
    }
    const QLocale english(QLocale::English);
    QList<int> rows;
    int videos = 0;
    for (int i = 0; i < all.size(); ++i) {
        const Photo &photo = all.at(i);
        if (!library->holds(m_source, photo))
            continue;
        if (!words.isEmpty()) {
            // A picture is found by its name, title, caption, keywords, folder,
            // month/year taken, plus structured filters (is:favorite/video/photo/edited/landscape/portrait, keyword:, year:).
            const QDate day = QDateTime::fromMSecsSinceEpoch(photo.taken).date();
            const QString kws = library->keywords(photo.path).join(QLatin1Char(' ')).toLower();
            const QString yearStr = QString::number(day.year());
            const QString said = (photo.path.section(QLatin1Char('/'), -2) + QLatin1Char(' ') + library->title(photo.path) + QLatin1Char(' ')
                                  + library->caption(photo.path) + QLatin1Char(' ') + kws + QLatin1Char(' ')
                                  + english.monthName(day.month()) + QLatin1Char(' ') + yearStr)
                                     .toLower();
            bool fits = true;
            for (const QString &rawTok : std::as_const(words)) {
                bool neg = false;
                QString tok = rawTok;
                if (tok.startsWith(QLatin1Char('-')) && tok.size() > 1) {
                    neg = true;
                    tok = tok.mid(1);
                }
                bool hit = false;
                if (tok == QLatin1String("is:favorite") || tok == QLatin1String("is:fav")) {
                    hit = library->isFavorite(photo.path);
                } else if (tok == QLatin1String("is:video")) {
                    hit = photo.duration > 0;
                } else if (tok == QLatin1String("is:photo")) {
                    hit = photo.duration <= 0;
                } else if (tok == QLatin1String("is:edited")) {
                    hit = library->hasEdits(photo.path);
                } else if (tok == QLatin1String("is:landscape")) {
                    hit = photo.width > photo.height;
                } else if (tok == QLatin1String("is:portrait")) {
                    hit = photo.height > photo.width;
                } else if (tok.startsWith(QLatin1String("keyword:"))) {
                    hit = kws.contains(tok.mid(8));
                } else if (tok.startsWith(QLatin1String("year:"))) {
                    hit = yearStr == tok.mid(5);
                } else {
                    hit = said.contains(tok);
                }
                if (neg ? hit : !hit) {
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
        // Preserve the user's custom order within an album (persisted in library.json).
        const QStringList order = library->albumPhotos(m_source.mid(6));
        QHash<QString, int> rank;
        rank.reserve(order.size());
        for (int i = 0; i < order.size(); ++i)
            rank.insert(order.at(i), i);
        std::stable_sort(rows.begin(), rows.end(), [&](int a, int b) {
            return rank.value(all.at(a).path, INT_MAX) < rank.value(all.at(b).path, INT_MAX);
        });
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

bool Library::makePrintPdf(const QStringList &paths, const QUrl &target, const QSizeF &paper) const
{
    m_lastActionFailures.clear();
    if (paths.isEmpty() || paper.isEmpty()
        || !std::isfinite(paper.width()) || !std::isfinite(paper.height())
        || paper.width() > 14400 || paper.height() > 14400)
        return false;
    const QString outPath = target.isLocalFile() ? target.toLocalFile() : target.toString();
    if (outPath.isEmpty())
        return false;
    const bool sideways = paper.width() > paper.height();
    const QString tmpOut = outPath + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    {
    QPdfWriter writer(tmpOut);
    writer.setCreator(QStringLiteral("Photos"));
    writer.setResolution(300);
    writer.setPageSize(QPageSize(sideways ? paper.transposed() : paper, QPageSize::Point, QString(), QPageSize::ExactMatch));
    writer.setPageOrientation(sideways ? QPageLayout::Landscape : QPageLayout::Portrait);
    writer.setPageMargins(QMarginsF(18, 18, 18, 18), QPageLayout::Point);

    QPainter painter;
    bool first = true;
    for (const QString &path : paths) {
        const int row = m_rows.value(path, -1);
        if (row >= 0 && row < m_photos.size() && m_photos[row].duration > 0)
            continue;
        bool editFailed = false;
        const QString sourcePath = resolvedFileFor(path, &editFailed);
        if (editFailed || sourcePath.isEmpty() || !QFileInfo(sourcePath).isFile()) {
            m_lastActionFailures.append(QFileInfo(path).fileName());
            continue;
        }
        QImageReader reader(sourcePath);
        reader.setAutoTransform(true);
        const QSize imgSize = reader.size();
        if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                                  || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL)) {
            m_lastActionFailures.append(QFileInfo(path).fileName());
            continue;
        }
        const QImage picture = reader.read();
        if (picture.isNull()) {
            m_lastActionFailures.append(QFileInfo(path).fileName());
            continue;
        }
        if (first) {
            if (!painter.begin(&writer)) {
                QFile::remove(tmpOut);
                return false;
            }
            painter.setRenderHint(QPainter::SmoothPixmapTransform);
        } else {
            writer.newPage();
        }
        first = false;
        const QRectF page(0, 0, writer.width(), writer.height());
        const QSizeF fitted = QSizeF(picture.size()).scaled(page.size(), Qt::KeepAspectRatio);
        painter.drawImage(QRectF(QPointF((page.width() - fitted.width()) / 2.0, (page.height() - fitted.height()) / 2.0), fitted), picture);
    }
    if (first) {
        QFile::remove(tmpOut);
        if (!m_lastActionFailures.isEmpty())
            Q_EMIT const_cast<Library *>(this)->saveError(formatFailedPhotoList(QStringLiteral("print"), m_lastActionFailures));
        return false;
    }
    painter.end();
    }
    if (std::rename(QFile::encodeName(tmpOut).constData(), QFile::encodeName(outPath).constData()) != 0) {
        QFile::remove(tmpOut);
        return false;
    }
    if (!m_lastActionFailures.isEmpty())
        Q_EMIT const_cast<Library *>(this)->saveError(formatFailedPhotoList(QStringLiteral("print"), m_lastActionFailures));
    return true;
}

bool Library::exportSlideshow(const QStringList &paths, const QString &outputPath, double secondsPerSlide, const QString &audioPath, bool fitToMusic)
{
    if (!Video::available() || paths.isEmpty() || outputPath.isEmpty())
        return false;
    struct SlideJob {
        QString origPath;
        QString cachedEdit;
        bool hasEdits = false;
        QVariantMap params;
    };
    QList<SlideJob> jobs;
    jobs.reserve(paths.size());
    for (const QString &p : paths) {
        SlideJob j;
        j.origPath = p;
        j.hasEdits = m_edits.contains(p);
        if (j.hasEdits) {
            j.cachedEdit = m_editFiles.value(p);
            j.params = m_edits.value(p);
        }
        jobs.append(j);
    }
    const QString cacheDir = m_cache;
    auto shutdownCancel = m_shutdownCancel;
    ++m_slideshowExportsRunning;
    Q_EMIT prepareEditsChanged();
    QPointer<Library> self(this);
    m_editPool.start([self, jobs, cacheDir, outputPath, secondsPerSlide, audioPath, fitToMusic, shutdownCancel]() {
        QStringList resolved;
        resolved.reserve(jobs.size());
        struct SlideRendered {
            QString origPath;
            QVariantMap params;
            QString renderedPath;
        };
        QList<SlideRendered> newlyRendered;
        for (const SlideJob &j : jobs) {
            if (shutdownCancel && shutdownCancel->load()) {
                for (const SlideRendered &r : newlyRendered)
                    QFile::remove(r.renderedPath);
                if (QCoreApplication *app = QCoreApplication::instance()) {
                    QMetaObject::invokeMethod(app, [self]() {
                        if (!self)
                            return;
                        self->m_slideshowExportsRunning = std::max(0, self->m_slideshowExportsRunning - 1);
                        Q_EMIT self->prepareEditsChanged();
                    }, Qt::QueuedConnection);
                }
                return;
            }
            if (!j.hasEdits) {
                resolved.append(j.origPath);
                continue;
            }
            if (!j.cachedEdit.isEmpty() && QFileInfo(j.cachedEdit).isFile()) {
                resolved.append(j.cachedEdit);
                continue;
            }
            QString outPath;
            if (!renderEditIntoCache(cacheDir, j.origPath, j.params, &outPath)) {
                if (QCoreApplication *app = QCoreApplication::instance()) {
                    const QString failedName = QFileInfo(j.origPath).fileName();
                    QMetaObject::invokeMethod(app, [self, outputPath, failedName]() {
                        if (!self)
                            return;
                        self->m_slideshowExportsRunning = std::max(0, self->m_slideshowExportsRunning - 1);
                        Q_EMIT self->prepareEditsChanged();
                        Q_EMIT self->saveError(QStringLiteral("Couldn’t render saved edits for “%1” — slideshow export canceled.").arg(failedName));
                        Q_EMIT self->slideshowExported(false, outputPath);
                    }, Qt::QueuedConnection);
                }
                return;
            }
            newlyRendered.append(SlideRendered{j.origPath, j.params, outPath});
            resolved.append(outPath);
        }
        const bool ok = !(shutdownCancel && shutdownCancel->load())
            && Video::exportSlideshow(resolved, outputPath, secondsPerSlide, audioPath, fitToMusic, 1920, 1080, shutdownCancel);
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(app, [self, ok, outputPath, newlyRendered]() {
                if (!self)
                    return;
                self->m_slideshowExportsRunning = std::max(0, self->m_slideshowExportsRunning - 1);
                Q_EMIT self->prepareEditsChanged();
                for (const SlideRendered &r : newlyRendered) {
                    if (self->m_edits.contains(r.origPath) && self->m_edits.value(r.origPath) == r.params) {
                        const QString prev = self->m_editFiles.value(r.origPath);
                        self->m_editFiles.insert(r.origPath, r.renderedPath);
                        if (!prev.isEmpty() && prev != r.renderedPath)
                            self->removeSupersededEditFile(prev);
                    } else {
                        QFile::remove(r.renderedPath);
                    }
                }
                Q_EMIT self->slideshowExported(ok, outputPath);
            }, Qt::QueuedConnection);
        }
    });
    return true;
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
