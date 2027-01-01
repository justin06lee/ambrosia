#include "library.h"

#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QRandomGenerator>
#include <QRegularExpression>
#include <QSaveFile>
#include <QSet>
#include <QStandardPaths>
#include <QUrl>
#include <QUuid>

#include <taglib/aifffile.h>
#include <taglib/attachedpictureframe.h>
#include <taglib/fileref.h>
#include <taglib/flacfile.h>
#include <taglib/id3v2tag.h>
#include <taglib/mp4file.h>
#include <taglib/mpegfile.h>
#include <taglib/opusfile.h>
#include <taglib/tag.h>
#include <taglib/unsynchronizedlyricsframe.h>
#include <taglib/vorbisfile.h>
#include <taglib/wavfile.h>
#include <taglib/xiphcomment.h>

#include <algorithm>

Library *Library::s_instance = nullptr;

static bool isAudioSuffix(const QString &ext)
{
    static const QStringList exts = {
        QStringLiteral("mp3"),  QStringLiteral("flac"), QStringLiteral("m4a"),
        QStringLiteral("m4b"),  QStringLiteral("alac"), QStringLiteral("aac"),
        QStringLiteral("ogg"),  QStringLiteral("oga"),  QStringLiteral("opus"),
        QStringLiteral("wav"),  QStringLiteral("aiff"), QStringLiteral("aif"),
        QStringLiteral("wv"),   QStringLiteral("ape"),  QStringLiteral("dsf"),
        QStringLiteral("dff"),
    };
    return exts.contains(ext.toLower());
}

Library::Library(const QString &root, QObject *parent)
    : QObject(parent)
    , m_root(root)
{
    s_instance = this;
    QString cacheBase = qEnvironmentVariable("XDG_CACHE_HOME").trimmed();
    if (!cacheBase.isEmpty())
        cacheBase += QStringLiteral("/ambrosia-music");
    if (cacheBase.isEmpty())
        cacheBase = QStandardPaths::writableLocation(QStandardPaths::CacheLocation);
    if (cacheBase.isEmpty())
        cacheBase = QDir::homePath() + QStringLiteral("/.cache/ambrosia-music");
    m_cacheDir = cacheBase + QStringLiteral("/art");
    QDir().mkpath(m_cacheDir);
    QString dataDir = qEnvironmentVariable("XDG_DATA_HOME").trimmed();
    if (!dataDir.isEmpty())
        dataDir += QStringLiteral("/ambrosia-music");
    if (dataDir.isEmpty())
        dataDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (dataDir.isEmpty())
        dataDir = QDir::homePath() + QStringLiteral("/.local/share/ambrosia-music");
    QDir().mkpath(dataDir);
    m_playlistFile = dataDir + QStringLiteral("/playlists.json");
    m_favoritesFile = dataDir + QStringLiteral("/favorites.json");

    m_audio = new QAudioOutput(this);
    m_audio->setVolume(0.8f);
    m_player = new QMediaPlayer(this);
    m_player->setAudioOutput(m_audio);

    connect(m_player, &QMediaPlayer::positionChanged, this, &Library::positionChanged);
    connect(m_player, &QMediaPlayer::durationChanged, this, &Library::playbackChanged);
    connect(m_player, &QMediaPlayer::playbackStateChanged, this, &Library::playbackChanged);
    connect(m_player, &QMediaPlayer::mediaStatusChanged, this, [this](QMediaPlayer::MediaStatus st) {
        if (st == QMediaPlayer::EndOfMedia) {
            if (m_repeatMode == QLatin1String("one")) {
                m_player->setPosition(0);
                m_player->play();
            } else {
                next();
            }
        }
    });

    loadPlaylists();
    loadFavorites();
    rescan();
}

static constexpr unsigned int kMaxArtBytes = 16u << 20;

static QByteArray boundedBytes(const TagLib::ByteVector &vec)
{
    const unsigned int sz = vec.size();
    if (sz == 0 || sz > kMaxArtBytes)
        return {};
    return QByteArray(vec.data(), int(sz));
}

static QByteArray id3v2Picture(TagLib::ID3v2::Tag *tag)
{
    if (!tag)
        return {};
    const auto frames = tag->frameListMap()["APIC"];
    if (!frames.isEmpty()) {
        if (auto *pic = dynamic_cast<TagLib::ID3v2::AttachedPictureFrame *>(frames.front()))
            return boundedBytes(pic->picture());
    }
    return {};
}

static QByteArray xiphPicture(TagLib::Ogg::XiphComment *tag)
{
    if (!tag)
        return {};
    const auto pics = tag->pictureList();
    if (!pics.isEmpty() && pics.front())
        return boundedBytes(pics.front()->data());
    return {};
}

static QString id3v2Lyrics(TagLib::ID3v2::Tag *tag)
{
    if (!tag)
        return {};
    const auto frames = tag->frameListMap()["USLT"];
    if (!frames.isEmpty()) {
        if (auto *lf = dynamic_cast<TagLib::ID3v2::UnsynchronizedLyricsFrame *>(frames.front()))
            return QString::fromStdString(lf->text().to8Bit(true));
    }
    return {};
}

static QString xiphLyrics(TagLib::Ogg::XiphComment *tag)
{
    if (!tag)
        return {};
    const auto &fields = tag->fieldListMap();
    for (const char *key : {"LYRICS", "UNSYNCEDLYRICS"}) {
        if (fields.contains(key) && !fields[key].isEmpty())
            return QString::fromStdString(fields[key].front().to8Bit(true));
    }
    return {};
}

static QString copyIntoLibrary(const QString &src, const QString &root)
{
    const QString cleanSrc = QDir::cleanPath(src);
    const QString cleanRoot = QDir::cleanPath(root);
    if (cleanSrc.isEmpty() || cleanRoot.isEmpty())
        return cleanSrc;
    if (cleanSrc.startsWith(cleanRoot + QLatin1Char('/')))
        return cleanSrc;

    QDir().mkpath(cleanRoot);
    const QFileInfo fi(cleanSrc);
    if (!fi.isFile())
        return cleanSrc;
    QString dst = cleanRoot + QLatin1Char('/') + fi.fileName();
    if (QFileInfo::exists(dst)) {
        const QString base = fi.completeBaseName();
        const QString suf = fi.suffix();
        for (int n = 2; n < 1000; ++n) {
            const QString cand = suf.isEmpty()
                ? QStringLiteral("%1/%2 (%3)").arg(cleanRoot, base).arg(n)
                : QStringLiteral("%1/%2 (%3).%4").arg(cleanRoot, base).arg(n).arg(suf);
            if (!QFileInfo::exists(cand)) {
                dst = cand;
                break;
            }
        }
    }
    if (!QFileInfo::exists(dst)) {
        const QString tmp = dst + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
        if (QFile::copy(cleanSrc, tmp)) {
            if (QFile::rename(tmp, dst))
                return dst;
            QFile::remove(tmp);
        }
    }
    return cleanSrc;
}

static QVariantList parseLyricsText(const QString &rawContent)
{
    QVariantList out;
    QString content = rawContent;
    if (content.startsWith(QChar(0xFEFF)))
        content.remove(0, 1);
    if (content.trimmed().isEmpty())
        return out;

    struct Line { qint64 ms; QString text; };
    QList<Line> synced;
    qint64 offsetMs = 0;
    static const QRegularExpression offsetRe(QStringLiteral("^\\[offset:\\s*([+-]?\\d+)\\s*\\]$"), QRegularExpression::CaseInsensitiveOption);
    static const QRegularExpression tagRe(QStringLiteral("\\[(\\d{1,3}):(\\d{2})(?:[.:](\\d{1,3}))?\\]"));
    static const QRegularExpression wordTagRe(QStringLiteral("<\\d{1,3}:\\d{2}(?:[.:]\\d{1,3})?>"));
    static const QRegularExpression nlRe(QStringLiteral("\\r?\\n"));
    const QStringList lines = content.split(nlRe);

    for (const QString &raw : lines) {
        const QString line = raw.trimmed();
        if (line.isEmpty())
            continue;
        const auto om = offsetRe.match(line);
        if (om.hasMatch()) {
            bool ok = false;
            const qint64 v = om.captured(1).toLongLong(&ok);
            if (ok)
                offsetMs = std::clamp<qint64>(v, -3600000, 3600000);
            continue;
        }
        QList<qint64> times;
        auto it = tagRe.globalMatch(line);
        while (it.hasNext()) {
            const auto m = it.next();
            const qint64 mins = m.captured(1).toLongLong();
            const qint64 secs = m.captured(2).toLongLong();
            const QString frac = m.captured(3);
            qint64 ms = 0;
            if (frac.size() == 1) ms = frac.toLongLong() * 100;
            else if (frac.size() == 2) ms = frac.toLongLong() * 10;
            else if (frac.size() == 3) ms = frac.toLongLong();
            times.append((mins * 60 + secs) * 1000 + ms);
        }
        if (times.isEmpty())
            continue;
        QString body = line;
        body.remove(tagRe);
        body.remove(wordTagRe);
        body = body.trimmed();
        if (body.isEmpty())
            continue;
        for (qint64 t : times)
            synced.append({std::max<qint64>(0, t - offsetMs), body});
    }
    if (!synced.isEmpty()) {
        std::stable_sort(synced.begin(), synced.end(), [](const Line &a, const Line &b) {
            return a.ms < b.ms;
        });
        for (const auto &l : synced)
            out.append(QVariantMap{{QStringLiteral("timeMs"), l.ms}, {QStringLiteral("text"), l.text}});
        return out;
    }

    for (const QString &raw : lines)
        out.append(QVariantMap{{QStringLiteral("timeMs"), qint64(-1)}, {QStringLiteral("text"), raw.trimmed()}});
    return out;
}

QString Library::extractArtwork(const QString &filePath, const QString &albumKey)
{
    if (!QFileInfo(filePath).isFile())
        return {};
    const QByteArray hash = QCryptographicHash::hash(albumKey.toUtf8(), QCryptographicHash::Sha1).toHex();
    const QString cached = m_cacheDir + QLatin1Char('/') + QString::fromLatin1(hash) + QStringLiteral(".img");
    const QFileInfo cachedFi(cached);
    if (cachedFi.isFile() && cachedFi.size() > 0)
        return QUrl::fromLocalFile(cached).toString();

    const QByteArray native = QFile::encodeName(filePath);
    const QString ext = QFileInfo(filePath).suffix().toLower();
    QByteArray imgBytes;

    if (ext == QLatin1String("mp3")) {
        TagLib::MPEG::File f(native.constData());
        if (f.isValid())
            imgBytes = id3v2Picture(f.ID3v2Tag());
    } else if (ext == QLatin1String("flac")) {
        TagLib::FLAC::File f(native.constData());
        if (f.isValid()) {
            if (!f.pictureList().isEmpty() && f.pictureList().front()) {
                imgBytes = boundedBytes(f.pictureList().front()->data());
            } else if (f.hasID3v2Tag()) {
                imgBytes = id3v2Picture(f.ID3v2Tag(false));
            }
        }
    } else if (ext == QLatin1String("m4a") || ext == QLatin1String("aac") || ext == QLatin1String("m4b") || ext == QLatin1String("alac")) {
        TagLib::MP4::File f(native.constData());
        if (f.isValid() && f.tag() && f.tag()->contains("covr")) {
            const auto covers = f.tag()->item("covr").toCoverArtList();
            if (!covers.isEmpty())
                imgBytes = boundedBytes(covers.front().data());
        }
    } else if (ext == QLatin1String("ogg") || ext == QLatin1String("oga")) {
        TagLib::Vorbis::File f(native.constData());
        if (f.isValid())
            imgBytes = xiphPicture(f.tag());
    } else if (ext == QLatin1String("opus")) {
        TagLib::Ogg::Opus::File f(native.constData());
        if (f.isValid())
            imgBytes = xiphPicture(f.tag());
    } else if (ext == QLatin1String("wav")) {
        TagLib::RIFF::WAV::File f(native.constData());
        if (f.isValid() && f.hasID3v2Tag())
            imgBytes = id3v2Picture(f.ID3v2Tag());
    } else if (ext == QLatin1String("aiff") || ext == QLatin1String("aif")) {
        TagLib::RIFF::AIFF::File f(native.constData());
        if (f.isValid() && f.hasID3v2Tag())
            imgBytes = id3v2Picture(f.tag());
    }

    if (!imgBytes.isEmpty() && imgBytes.size() <= (32 << 20)) {
        QSaveFile out(cached);
        if (out.open(QIODevice::WriteOnly)) {
            if (out.write(imgBytes) == imgBytes.size() && out.commit())
                return QUrl::fromLocalFile(cached).toString();
            out.cancelWriting();
        }
    }
    // Check folder cover.jpg / folder.png beside the audio file.
    const QDir dir = QFileInfo(filePath).dir();
    for (const QString &cand : {QStringLiteral("cover.jpg"), QStringLiteral("cover.png"), QStringLiteral("cover.webp"),
                                QStringLiteral("folder.jpg"), QStringLiteral("folder.png"), QStringLiteral("folder.webp"),
                                QStringLiteral("front.jpg"), QStringLiteral("front.png"),
                                QStringLiteral("artwork.jpg"), QStringLiteral("artwork.png")}) {
        const QString full = dir.filePath(cand);
        if (QFileInfo(full).isFile())
            return QUrl::fromLocalFile(full).toString();
    }
    return {};
}

QVariantMap Library::readTrack(const QString &filePath)
{
    const QFileInfo fi(filePath);
    QString title = fi.completeBaseName();
    QString artist;
    QString album;
    QString genre;
    int trackNum = 0;
    int year = 0;
    qint64 durationMs = 0;
    int bitrate = 0;
    int sampleRate = 0;
    int channels = 0;

    const QByteArray native = QFile::encodeName(filePath);
    if (fi.isFile()) {
    TagLib::FileRef ref(native.constData());
    if (!ref.isNull() && ref.tag()) {
        auto *t = ref.tag();
        if (!t->title().isEmpty())
            title = QString::fromStdString(t->title().to8Bit(true));
        if (!t->artist().isEmpty())
            artist = QString::fromStdString(t->artist().to8Bit(true));
        if (!t->album().isEmpty())
            album = QString::fromStdString(t->album().to8Bit(true));
        if (!t->genre().isEmpty())
            genre = QString::fromStdString(t->genre().to8Bit(true));
        trackNum = int(t->track());
        year = int(t->year());
    }
    if (!ref.isNull() && ref.audioProperties()) {
        auto *ap = ref.audioProperties();
        durationMs = qint64(ap->lengthInMilliseconds());
        bitrate = ap->bitrate();
        sampleRate = ap->sampleRate();
        channels = ap->channels();
    }
    }

    const bool untagged = (artist.isEmpty() && album.isEmpty());
    if (artist.isEmpty())
        artist = QCoreApplication::translate("Ambrosia", "Unknown Artist");
    if (album.isEmpty())
        album = QCoreApplication::translate("Ambrosia", "Unknown Album");
    const QString albumKey = artist + QStringLiteral(" — ") + album;
    const QString art = extractArtwork(filePath, untagged ? filePath : albumKey);

    QVariantMap m;
    m[QStringLiteral("path")] = filePath;
    m[QStringLiteral("title")] = title;
    m[QStringLiteral("artist")] = artist;
    m[QStringLiteral("album")] = album;
    m[QStringLiteral("albumKey")] = albumKey;
    m[QStringLiteral("genre")] = genre;
    m[QStringLiteral("track")] = trackNum;
    m[QStringLiteral("year")] = year;
    m[QStringLiteral("duration")] = durationMs;
    m[QStringLiteral("bitrate")] = bitrate;
    m[QStringLiteral("sampleRate")] = sampleRate;
    m[QStringLiteral("channels")] = channels;
    m[QStringLiteral("fileSize")] = fi.size();
    m[QStringLiteral("format")] = fi.suffix().toUpper();
    m[QStringLiteral("added")] = fi.lastModified().toMSecsSinceEpoch();
    m[QStringLiteral("art")] = art;
    return m;
}

void Library::setMediaLocation(const QString &path)
{
    QString resolved = path.trimmed();
    if (resolved == QLatin1String("~"))
        resolved = QDir::homePath();
    else if (resolved.startsWith(QLatin1String("~/")))
        resolved = QDir::homePath() + resolved.mid(1);
    const QString cleaned = resolved.isEmpty() ? QString() : QDir::cleanPath(resolved);
    if (cleaned == m_extraRoot)
        return;
    m_extraRoot = cleaned;
    rescan();
}

void Library::rescan()
{
    QVariantList found;
    QSet<QString> seen;
    constexpr int kMaxTracks = 50000;
    const auto scanDir = [&](const QString &dirPath) {
        if (dirPath.isEmpty() || !QFileInfo(dirPath).isDir())
            return;
        QDirIterator it(dirPath, QDir::Files | QDir::NoSymLinks, QDirIterator::Subdirectories);
        while (it.hasNext() && found.size() < kMaxTracks) {
            const QString p = QDir::cleanPath(it.next());
            if (seen.contains(p))
                continue;
            const QFileInfo fi(p);
            if (fi.isFile() && isAudioSuffix(fi.suffix())) {
                seen.insert(p);
                found.append(readTrack(p));
            }
        }
    };
    scanDir(m_root);
    if (!m_extraRoot.isEmpty() && m_extraRoot != QDir::cleanPath(m_root))
        scanDir(m_extraRoot);
    std::sort(found.begin(), found.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(QStringLiteral("added")).toLongLong() >
               b.toMap().value(QStringLiteral("added")).toLongLong();
    });
    m_tracks = found;
    rebuildAggregates();
    Q_EMIT libraryChanged();
}

void Library::rebuildAggregates()
{
    QMap<QString, QVariantMap> albumMap;
    QMap<QString, QVariantMap> artistMap;

    for (const QVariant &v : m_tracks) {
        const QVariantMap t = v.toMap();
        const QString key = t.value(QStringLiteral("albumKey")).toString();
        const QString artist = t.value(QStringLiteral("artist")).toString();
        const QString art = t.value(QStringLiteral("art")).toString();
        const qint64 added = t.value(QStringLiteral("added")).toLongLong();

        if (!albumMap.contains(key)) {
            QVariantMap a;
            a[QStringLiteral("key")] = key;
            a[QStringLiteral("album")] = t.value(QStringLiteral("album"));
            a[QStringLiteral("artist")] = artist;
            a[QStringLiteral("year")] = t.value(QStringLiteral("year"));
            a[QStringLiteral("art")] = art;
            a[QStringLiteral("added")] = added;
            a[QStringLiteral("count")] = 1;
            albumMap[key] = a;
        } else {
            QVariantMap &a = albumMap[key];
            a[QStringLiteral("count")] = a.value(QStringLiteral("count")).toInt() + 1;
            if (a.value(QStringLiteral("art")).toString().isEmpty() && !art.isEmpty())
                a[QStringLiteral("art")] = art;
            if (added > a.value(QStringLiteral("added")).toLongLong())
                a[QStringLiteral("added")] = added;
        }

        if (!artistMap.contains(artist)) {
            QVariantMap ar;
            ar[QStringLiteral("artist")] = artist;
            ar[QStringLiteral("art")] = art;
            ar[QStringLiteral("count")] = 1;
            artistMap[artist] = ar;
        } else {
            QVariantMap &ar = artistMap[artist];
            ar[QStringLiteral("count")] = ar.value(QStringLiteral("count")).toInt() + 1;
            if (ar.value(QStringLiteral("art")).toString().isEmpty() && !art.isEmpty())
                ar[QStringLiteral("art")] = art;
        }
    }

    m_albums.clear();
    for (const auto &a : albumMap)
        m_albums.append(a);
    std::sort(m_albums.begin(), m_albums.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(QStringLiteral("added")).toLongLong() >
               b.toMap().value(QStringLiteral("added")).toLongLong();
    });

    m_artists.clear();
    for (const auto &ar : artistMap)
        m_artists.append(ar);
    std::sort(m_artists.begin(), m_artists.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(QStringLiteral("artist")).toString().compare(
                   b.toMap().value(QStringLiteral("artist")).toString(), Qt::CaseInsensitive) < 0;
    });
}

static bool looksLikeAudioFile(const QString &path)
{
    const QFileInfo fi(path);
    constexpr qint64 kMaxAudioBytes = 2ll << 30;
    if (!fi.isFile() || fi.size() < 12 || fi.size() > kMaxAudioBytes)
        return false;
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return false;
    const QByteArray head = f.read(16);
    if (head.size() < 4)
        return false;
    // Reject obvious wrongly-named non-audio files (PNG, JPEG, GIF, PDF, ZIP, ELF, Mach-O, HTML/XML).
    if (head.startsWith("\x89PNG") || head.startsWith("\xFF\xD8\xFF") || head.startsWith("GIF8")
        || head.startsWith("%PDF-") || head.startsWith("PK\x03\x04") || head.startsWith("\x7F""ELF")
        || head.startsWith("<!DOCTYPE") || head.startsWith("<html") || head.startsWith("{\\rtf"))
        return false;
    // Accept known audio container/codec signatures (ID3, MPEG sync, fLaC, OggS, RIFF/WAVE, FORM/AIFF, ISO BMFF ftyp, wvpk, MAC , DSD , FRM8).
    if (head.startsWith("ID3") || head.startsWith("fLaC") || head.startsWith("OggS")
        || head.startsWith("RIFF") || head.startsWith("FORM") || head.startsWith("wvpk")
        || head.startsWith("MAC ") || head.startsWith("DSD ") || head.startsWith("FRM8"))
        return true;
    if (head.size() >= 8 && head.mid(4, 4) == "ftyp")
        return true;
    if (static_cast<unsigned char>(head[0]) == 0xFF && (static_cast<unsigned char>(head[1]) & 0xE0) == 0xE0)
        return true;
    return false;
}

void Library::importFiles(const QStringList &paths)
{
    QString firstImported;
    auto ingestOne = [&](const QString &local) {
        const QFileInfo fi(local);
        if (!fi.exists())
            return;
        const QString ext = fi.suffix().toLower();
        if (ext == QLatin1String("m3u") || ext == QLatin1String("m3u8") || ext == QLatin1String("pls")) {
            importPlaylistM3u(local);
            return;
        }
        if (!isAudioSuffix(ext) || !looksLikeAudioFile(local))
            return;
        const QString dst = copyIntoLibrary(local, m_root);
        if (firstImported.isEmpty())
            firstImported = dst;
    };
    for (const QString &src : paths) {
        const QUrl u(src);
        const QString local = u.isLocalFile() ? u.toLocalFile() : src;
        const QFileInfo fi(local);
        if (!fi.exists())
            continue;
        if (fi.isDir()) {
            QDirIterator it(local, QDir::Files | QDir::NoSymLinks, QDirIterator::Subdirectories);
            int seen = 0;
            while (it.hasNext() && seen < 10000) {
                ++seen;
                ingestOne(it.next());
            }
            continue;
        }
        ingestOne(local);
    }
    rescan();
    if (!firstImported.isEmpty())
        playTrackPath(firstImported);
}

QVariantMap Library::currentTrack() const
{
    if (m_queueIndex >= 0 && m_queueIndex < m_queue.size())
        return m_queue.at(m_queueIndex).toMap();
    return {};
}

bool Library::playing() const
{
    return m_player->playbackState() == QMediaPlayer::PlayingState;
}

qint64 Library::duration() const
{
    const qint64 d = m_player->duration();
    if (d > 0)
        return d;
    return currentTrack().value(QStringLiteral("duration")).toLongLong();
}

void Library::setVolume(qreal v)
{
    const float clamped = float(std::clamp(v, 0.0, 1.0));
    if (qAbs(m_audio->volume() - clamped) > 0.001f) {
        m_audio->setVolume(clamped);
        Q_EMIT volumeChanged();
    }
}

void Library::setMuted(bool m)
{
    if (m_audio->isMuted() != m) {
        m_audio->setMuted(m);
        Q_EMIT volumeChanged();
    }
}

void Library::setShuffle(bool s)
{
    if (m_shuffle != s) {
        m_shuffle = s;
        Q_EMIT playbackChanged();
    }
}

void Library::setRepeatMode(const QString &mode)
{
    if (m_repeatMode != mode) {
        m_repeatMode = mode;
        Q_EMIT playbackChanged();
    }
}

void Library::cycleRepeat()
{
    if (m_repeatMode == QLatin1String("off"))
        setRepeatMode(QStringLiteral("all"));
    else if (m_repeatMode == QLatin1String("all"))
        setRepeatMode(QStringLiteral("one"));
    else
        setRepeatMode(QStringLiteral("off"));
}

void Library::loadCurrent()
{
    if (m_queueIndex < 0 || m_queueIndex >= m_queue.size()) {
        m_player->stop();
        Q_EMIT playbackChanged();
        return;
    }
    const QString path = m_queue.at(m_queueIndex).toMap().value(QStringLiteral("path")).toString();
    m_player->setSource(QUrl::fromLocalFile(path));
    m_player->play();
    Q_EMIT playbackChanged();
}

void Library::playFromList(const QVariantList &list, int startIndex)
{
    if (list.isEmpty())
        return;
    m_queue = list;
    m_queueIndex = std::clamp(startIndex, 0, int(list.size()) - 1);
    loadCurrent();
}

void Library::playTrackPath(const QString &path)
{
    for (int i = 0; i < m_tracks.size(); ++i) {
        if (m_tracks.at(i).toMap().value(QStringLiteral("path")).toString() == path) {
            playFromList(m_tracks, i);
            return;
        }
    }
    if (QFileInfo::exists(path))
        playFromList({readTrack(path)}, 0);
}

void Library::playQueueAt(int index)
{
    if (index >= 0 && index < m_queue.size()) {
        m_queueIndex = index;
        loadCurrent();
    }
}

void Library::togglePlay()
{
    if (m_queue.isEmpty()) {
        if (!m_tracks.isEmpty())
            playFromList(m_tracks, 0);
        return;
    }
    if (playing())
        m_player->pause();
    else
        m_player->play();
}

void Library::next()
{
    if (m_queue.isEmpty())
        return;
    if (m_shuffle && m_queue.size() > 1) {
        int nextIdx = m_queueIndex;
        while (nextIdx == m_queueIndex)
            nextIdx = int(QRandomGenerator::global()->bounded(int(m_queue.size())));
        m_queueIndex = nextIdx;
        loadCurrent();
        return;
    }
    if (m_queueIndex + 1 < m_queue.size()) {
        m_queueIndex++;
        loadCurrent();
    } else if (m_repeatMode == QLatin1String("all")) {
        m_queueIndex = 0;
        loadCurrent();
    } else {
        m_player->stop();
        Q_EMIT playbackChanged();
    }
}

void Library::previous()
{
    if (m_queue.isEmpty())
        return;
    if (m_player->position() > 3000) {
        m_player->setPosition(0);
        return;
    }
    if (m_queueIndex > 0) {
        m_queueIndex--;
        loadCurrent();
    } else if (m_repeatMode == QLatin1String("all")) {
        m_queueIndex = int(m_queue.size()) - 1;
        loadCurrent();
    } else {
        m_player->setPosition(0);
    }
}

void Library::seek(qint64 ms)
{
    m_player->setPosition(std::max<qint64>(0, ms));
    Q_EMIT positionChanged();
}

QVariantList Library::tracksForAlbum(const QString &albumKey) const
{
    QVariantList out;
    for (const QVariant &v : m_tracks) {
        if (v.toMap().value(QStringLiteral("albumKey")).toString() == albumKey)
            out.append(v);
    }
    std::sort(out.begin(), out.end(), [](const QVariant &a, const QVariant &b) {
        const int ta = a.toMap().value(QStringLiteral("track")).toInt();
        const int tb = b.toMap().value(QStringLiteral("track")).toInt();
        if (ta != tb)
            return ta < tb;
        return a.toMap().value(QStringLiteral("title")).toString().compare(
                   b.toMap().value(QStringLiteral("title")).toString(), Qt::CaseInsensitive) < 0;
    });
    return out;
}

QVariantList Library::tracksForArtist(const QString &artist) const
{
    QVariantList out;
    for (const QVariant &v : m_tracks) {
        if (v.toMap().value(QStringLiteral("artist")).toString() == artist)
            out.append(v);
    }
    return out;
}

QVariantList Library::tracksForPlaylist(const QString &playlistId) const
{
    QStringList wanted;
    for (const QVariant &p : m_playlists) {
        const QVariantMap pm = p.toMap();
        if (pm.value(QStringLiteral("id")).toString() == playlistId) {
            wanted = pm.value(QStringLiteral("tracks")).toStringList();
            break;
        }
    }
    QMap<QString, QVariantMap> byPath;
    for (const QVariant &v : m_tracks) {
        const QVariantMap tm = v.toMap();
        byPath[tm.value(QStringLiteral("path")).toString()] = tm;
    }
    QVariantList out;
    for (const QString &path : wanted) {
        if (byPath.contains(path))
            out.append(byPath.value(path));
    }
    return out;
}

QVariantList Library::searchTracks(const QString &query) const
{
    const QString raw = query.trimmed().toLower();
    if (raw.isEmpty())
        return m_tracks;

    QStringList tokens;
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
            tokens.append(tok);
    }
    if (tokens.isEmpty())
        return m_tracks;

    QVariantList out;
    for (const QVariant &v : m_tracks) {
        const QVariantMap t = v.toMap();
        const QString title = t.value(QStringLiteral("title")).toString().toLower();
        const QString artist = t.value(QStringLiteral("artist")).toString().toLower();
        const QString album = t.value(QStringLiteral("album")).toString().toLower();
        const QString genre = t.value(QStringLiteral("genre")).toString().toLower();
        const QString fmt = t.value(QStringLiteral("format")).toString().toLower();
        const int yearVal = t.value(QStringLiteral("year")).toInt();
        const QString yearStr = yearVal > 0 ? QString::number(yearVal) : QString();
        const bool lossless = (fmt == QLatin1String("flac") || fmt == QLatin1String("wav")
                               || fmt == QLatin1String("aiff") || fmt == QLatin1String("aif")
                               || fmt == QLatin1String("alac"));
        bool ok = true;
        for (const QString &rawTok : std::as_const(tokens)) {
            bool neg = false;
            QString tok = rawTok;
            if (tok.startsWith(QLatin1Char('-')) && tok.size() > 1) {
                neg = true;
                tok = tok.mid(1);
            }
            bool hit = false;
            if (tok.startsWith(QLatin1String("title:"))) {
                hit = title.contains(tok.mid(6));
            } else if (tok.startsWith(QLatin1String("artist:"))) {
                hit = artist.contains(tok.mid(7));
            } else if (tok.startsWith(QLatin1String("album:"))) {
                hit = album.contains(tok.mid(6));
            } else if (tok.startsWith(QLatin1String("genre:"))) {
                hit = genre.contains(tok.mid(6));
            } else if (tok.startsWith(QLatin1String("format:"))) {
                hit = fmt.contains(tok.mid(7));
            } else if (tok.startsWith(QLatin1String("year:"))) {
                hit = !yearStr.isEmpty() && yearStr == tok.mid(5);
            } else if (tok == QLatin1String("is:lossless")) {
                hit = lossless;
            } else {
                hit = title.contains(tok) || artist.contains(tok) || album.contains(tok) || genre.contains(tok)
                    || (!yearStr.isEmpty() && yearStr == tok);
            }
            if (neg ? hit : !hit) {
                ok = false;
                break;
            }
        }
        if (ok)
            out.append(v);
    }
    return out;
}

void Library::loadPlaylists()
{
    const QFileInfo fi(m_playlistFile);
    if (!fi.exists()) {
        m_playlistsCorrupt = false;
        return;
    }
    constexpr qint64 kMaxBytes = 8 << 20;
    QFile f(m_playlistFile);
    if (!fi.isFile() || fi.size() > kMaxBytes || !f.open(QIODevice::ReadOnly)) {
        m_playlistsCorrupt = true;
        return;
    }
    const QByteArray raw = f.read(kMaxBytes + 1);
    if (raw.size() > kMaxBytes) {
        m_playlistsCorrupt = true;
        return;
    }
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray()) {
        m_playlistsCorrupt = true;
        return;
    }
    m_playlistsCorrupt = false;
    m_playlists.clear();
    for (const QJsonValue &v : doc.array()) {
        if (v.isObject())
            m_playlists.append(v.toObject().toVariantMap());
    }
}

bool Library::savePlaylists()
{
    if (m_playlistsCorrupt) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save playlists: playlists.json is unreadable or corrupt and was left unchanged."));
        return false;
    }
    QJsonArray arr;
    for (const QVariant &v : m_playlists)
        arr.append(QJsonObject::fromVariantMap(v.toMap()));
    QSaveFile f(m_playlistFile);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save playlists (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    const QByteArray payload = QJsonDocument(arr).toJson(QJsonDocument::Indented);
    if (f.write(payload) != payload.size() || !f.commit()) {
        f.cancelWriting();
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save playlists (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    return true;
}

QString Library::createPlaylist(const QString &name)
{
    const QString clean = name.trimmed().isEmpty() ? QCoreApplication::translate("Ambrosia", "Untitled Playlist") : name.trimmed();
    const QString id = QUuid::createUuid().toString(QUuid::WithoutBraces);
    QVariantMap p;
    p[QStringLiteral("id")] = id;
    p[QStringLiteral("name")] = clean;
    p[QStringLiteral("tracks")] = QStringList{};
    m_playlists.append(p);
    if (!savePlaylists()) {
        m_playlists.removeLast();
        return {};
    }
    Q_EMIT playlistsChanged();
    return id;
}

void Library::renamePlaylist(const QString &id, const QString &name)
{
    const QString clean = name.trimmed();
    if (clean.isEmpty())
        return;
    for (int i = 0; i < m_playlists.size(); ++i) {
        const QVariant prev = m_playlists.at(i);
        QVariantMap pm = prev.toMap();
        if (pm.value(QStringLiteral("id")).toString() == id) {
            pm[QStringLiteral("name")] = clean;
            m_playlists[i] = pm;
            if (!savePlaylists()) {
                m_playlists[i] = prev;
                return;
            }
            Q_EMIT playlistsChanged();
            return;
        }
    }
}

bool Library::deletePlaylist(const QString &id)
{
    for (int i = 0; i < m_playlists.size(); ++i) {
        if (m_playlists.at(i).toMap().value(QStringLiteral("id")).toString() == id) {
            const QVariant prev = m_playlists.at(i);
            m_playlists.removeAt(i);
            if (!savePlaylists()) {
                m_playlists.insert(i, prev);
                return false;
            }
            Q_EMIT playlistsChanged();
            return true;
        }
    }
    return false;
}

bool Library::restorePlaylist(const QString &id, const QString &name, const QStringList &trackPaths, int index)
{
    if (id.isEmpty())
        return false;
    for (const QVariant &v : std::as_const(m_playlists)) {
        if (v.toMap().value(QStringLiteral("id")).toString() == id)
            return false;
    }
    const QString clean = name.trimmed().isEmpty() ? QCoreApplication::translate("Ambrosia", "Untitled Playlist") : name.trimmed();
    QVariantMap pm;
    pm[QStringLiteral("id")] = id;
    pm[QStringLiteral("name")] = clean;
    pm[QStringLiteral("tracks")] = trackPaths;
    const int at = std::clamp(index, 0, int(m_playlists.size()));
    m_playlists.insert(at, pm);
    if (!savePlaylists()) {
        m_playlists.removeAt(at);
        return false;
    }
    Q_EMIT playlistsChanged();
    return true;
}

QStringList Library::playlistTrackPaths(const QString &id) const
{
    for (const QVariant &v : m_playlists) {
        const QVariantMap pm = v.toMap();
        if (pm.value(QStringLiteral("id")).toString() == id)
            return pm.value(QStringLiteral("tracks")).toStringList();
    }
    return {};
}

bool Library::addToPlaylist(const QString &id, const QString &trackPath)
{
    for (int i = 0; i < m_playlists.size(); ++i) {
        const QVariant prev = m_playlists.at(i);
        QVariantMap pm = prev.toMap();
        if (pm.value(QStringLiteral("id")).toString() == id) {
            QStringList list = pm.value(QStringLiteral("tracks")).toStringList();
            if (list.contains(trackPath))
                return false;
            list.append(trackPath);
            pm[QStringLiteral("tracks")] = list;
            m_playlists[i] = pm;
            if (!savePlaylists()) {
                m_playlists[i] = prev;
                return false;
            }
            Q_EMIT playlistsChanged();
            return true;
        }
    }
    return false;
}

bool Library::insertIntoPlaylistAt(const QString &id, const QString &trackPath, int index)
{
    for (int i = 0; i < m_playlists.size(); ++i) {
        const QVariant prev = m_playlists.at(i);
        QVariantMap pm = prev.toMap();
        if (pm.value(QStringLiteral("id")).toString() == id) {
            QStringList list = pm.value(QStringLiteral("tracks")).toStringList();
            if (list.contains(trackPath))
                return false;
            const int at = std::clamp(index, 0, int(list.size()));
            list.insert(at, trackPath);
            pm[QStringLiteral("tracks")] = list;
            m_playlists[i] = pm;
            if (!savePlaylists()) {
                m_playlists[i] = prev;
                return false;
            }
            Q_EMIT playlistsChanged();
            return true;
        }
    }
    return false;
}

bool Library::removeFromPlaylist(const QString &id, const QString &trackPath)
{
    for (int i = 0; i < m_playlists.size(); ++i) {
        const QVariant prev = m_playlists.at(i);
        QVariantMap pm = prev.toMap();
        if (pm.value(QStringLiteral("id")).toString() == id) {
            QStringList list = pm.value(QStringLiteral("tracks")).toStringList();
            if (list.removeAll(trackPath) == 0)
                return false;
            pm[QStringLiteral("tracks")] = list;
            m_playlists[i] = pm;
            if (!savePlaylists()) {
                m_playlists[i] = prev;
                return false;
            }
            Q_EMIT playlistsChanged();
            return true;
        }
    }
    return false;
}

bool Library::exportPlaylistM3u(const QString &id, const QString &targetPath) const
{
    const QUrl u(targetPath);
    const QString localTarget = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? targetPath : QString());
    if (id.isEmpty() || localTarget.isEmpty())
        return false;
    const QVariantList tracks = tracksForPlaylist(id);
    auto cleanM3uLine = [](QString s) {
        s.remove(QLatin1Char('\r'));
        s.remove(QLatin1Char('\n'));
        return s.trimmed();
    };
    QStringList lines;
    lines << QStringLiteral("#EXTM3U");
    for (const QVariant &v : tracks) {
        const QVariantMap t = v.toMap();
        const QString path = cleanM3uLine(t.value(QStringLiteral("path")).toString());
        if (path.isEmpty())
            continue;
        const qint64 secs = qMax<qint64>(-1, t.value(QStringLiteral("duration")).toLongLong() / 1000);
        const QString artist = cleanM3uLine(t.value(QStringLiteral("artist")).toString());
        const QString title = cleanM3uLine(t.value(QStringLiteral("title")).toString());
        const QString label = (!artist.isEmpty() && !title.isEmpty())
            ? (artist + QStringLiteral(" - ") + title)
            : (title.isEmpty() ? cleanM3uLine(QFileInfo(path).completeBaseName()) : title);
        lines << QStringLiteral("#EXTINF:%1,%2").arg(secs).arg(label);
        lines << path;
    }
    QSaveFile out(localTarget);
    if (!out.open(QIODevice::WriteOnly | QIODevice::Text))
        return false;
    const QByteArray payload = (lines.join(QLatin1Char('\n')) + QLatin1Char('\n')).toUtf8();
    if (out.write(payload) != payload.size()) {
        out.cancelWriting();
        return false;
    }
    return out.commit();
}

QString Library::importPlaylistM3u(const QString &filePath)
{
    const QUrl u(filePath);
    const QString localFile = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? filePath : QString());
    QFile f(localFile);
    if (localFile.isEmpty() || !QFileInfo(localFile).isFile() || !f.open(QIODevice::ReadOnly | QIODevice::Text) || f.size() > (4 << 20))
        return {};
    const QFileInfo fi(localFile);
    const QDir baseDir = fi.absoluteDir();
    const bool isPls = (fi.suffix().compare(QLatin1String("pls"), Qt::CaseInsensitive) == 0);
    static const QRegularExpression plsFileRe(QStringLiteral("^File\\d+\\s*=\\s*(.+)$"),
                                              QRegularExpression::CaseInsensitiveOption);
    QStringList importedPaths;
    QByteArray rawBytes = f.read(4 << 20);
    if (rawBytes.isEmpty() || rawBytes.contains('\0'))
        return {};
    QString content = QString::fromUtf8(rawBytes);
    if (content.startsWith(QChar(0xFEFF)))
        content.remove(0, 1);
    for (const QString &raw : content.split(QRegularExpression(QStringLiteral("\\r?\\n")))) {
        const QString line = raw.trimmed();
        if (line.isEmpty() || line.startsWith(QLatin1Char('#')))
            continue;
        QString candidate;
        if (isPls) {
            const auto pm = plsFileRe.match(line);
            if (!pm.hasMatch())
                continue;
            candidate = pm.captured(1).trimmed();
        } else {
            candidate = line;
        }
        if (candidate.startsWith(QLatin1String("file://"), Qt::CaseInsensitive))
            candidate = QUrl(candidate).toLocalFile();
        else if (!QFileInfo(candidate).isAbsolute())
            candidate = baseDir.absoluteFilePath(candidate);
        candidate = QDir::cleanPath(candidate);
        const QFileInfo cfi(candidate);
        if (!cfi.isFile() || !isAudioSuffix(cfi.suffix()) || !looksLikeAudioFile(candidate))
            continue;
        const QString dst = copyIntoLibrary(candidate, m_root);
        if (!importedPaths.contains(dst))
            importedPaths << dst;
    }
    if (importedPaths.isEmpty())
        return {};
    rescan();
    const QString name = fi.completeBaseName().trimmed().isEmpty()
        ? QCoreApplication::translate("Ambrosia", "Imported Playlist")
        : fi.completeBaseName().trimmed();
    const QString pid = createPlaylist(name);
    for (const QString &p : std::as_const(importedPaths))
        addToPlaylist(pid, p);
    return pid;
}

QVariantMap Library::trackByPath(const QString &path) const
{
    for (const QVariant &v : m_tracks) {
        const QVariantMap t = v.toMap();
        if (t.value(QStringLiteral("path")).toString() == path)
            return t;
    }
    return {};
}

void Library::playNext(const QString &path)
{
    const QVariantMap t = trackByPath(path);
    if (t.isEmpty())
        return;
    if (m_queue.isEmpty() || m_queueIndex < 0) {
        m_queue = {t};
        m_queueIndex = 0;
        loadCurrent();
        return;
    }
    m_queue.insert(m_queueIndex + 1, t);
    Q_EMIT playbackChanged();
}

void Library::addToQueue(const QString &path)
{
    const QVariantMap t = trackByPath(path);
    if (t.isEmpty())
        return;
    if (m_queue.isEmpty() || m_queueIndex < 0) {
        m_queue = {t};
        m_queueIndex = 0;
        loadCurrent();
        return;
    }
    m_queue.append(t);
    Q_EMIT playbackChanged();
}

void Library::removeFromQueue(int index)
{
    if (index < 0 || index >= m_queue.size())
        return;
    m_queue.removeAt(index);
    if (m_queue.isEmpty()) {
        m_player->stop();
        m_queueIndex = -1;
    } else if (index < m_queueIndex) {
        --m_queueIndex;
    } else if (index == m_queueIndex) {
        if (m_queueIndex >= m_queue.size())
            m_queueIndex = m_queue.size() - 1;
        loadCurrent();
        return;
    }
    Q_EMIT playbackChanged();
}

void Library::clearQueue()
{
    if (m_queue.isEmpty())
        return;
    if (m_queueIndex >= 0 && m_queueIndex < m_queue.size() && playing()) {
        const QVariant cur = m_queue.at(m_queueIndex);
        m_queue = {cur};
        m_queueIndex = 0;
    } else {
        m_player->stop();
        m_queue.clear();
        m_queueIndex = -1;
    }
    Q_EMIT playbackChanged();
}

void Library::loadFavorites()
{
    const QFileInfo fi(m_favoritesFile);
    if (!fi.exists()) {
        m_favoritesCorrupt = false;
        return;
    }
    constexpr qint64 kMaxBytes = 8 << 20;
    QFile f(m_favoritesFile);
    if (!fi.isFile() || fi.size() > kMaxBytes || !f.open(QIODevice::ReadOnly)) {
        m_favoritesCorrupt = true;
        return;
    }
    const QByteArray raw = f.read(kMaxBytes + 1);
    if (raw.size() > kMaxBytes) {
        m_favoritesCorrupt = true;
        return;
    }
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray()) {
        m_favoritesCorrupt = true;
        return;
    }
    m_favoritesCorrupt = false;
    m_favorites.clear();
    for (const QJsonValue &v : doc.array()) {
        const QString s = v.toString();
        if (!s.isEmpty() && !m_favorites.contains(s))
            m_favorites.append(s);
    }
}

bool Library::saveFavorites()
{
    if (m_favoritesCorrupt) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save favorites: favorites.json is unreadable or corrupt and was left unchanged."));
        return false;
    }
    QJsonArray arr;
    for (const QString &s : m_favorites)
        arr.append(s);
    QSaveFile f(m_favoritesFile);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save favorites (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    const QByteArray payload = QJsonDocument(arr).toJson(QJsonDocument::Indented);
    if (f.write(payload) != payload.size() || !f.commit()) {
        f.cancelWriting();
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save favorites (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    return true;
}

bool Library::isFavorite(const QString &trackPath) const
{
    return !trackPath.isEmpty() && m_favorites.contains(trackPath);
}

bool Library::toggleFavorite(const QString &trackPath)
{
    if (trackPath.isEmpty())
        return false;
    const QStringList prev = m_favorites;
    if (m_favorites.contains(trackPath))
        m_favorites.removeAll(trackPath);
    else
        m_favorites.append(trackPath);
    if (!saveFavorites()) {
        m_favorites = prev;
        return false;
    }
    Q_EMIT favoritesChanged();
    return true;
}

QVariantList Library::favoriteTracks() const
{
    QVariantList out;
    for (const QVariant &v : m_tracks) {
        if (m_favorites.contains(v.toMap().value(QStringLiteral("path")).toString()))
            out.append(v);
    }
    return out;
}

QVariantList Library::lyricsForTrack(const QString &trackPath) const
{
    if (trackPath.isEmpty())
        return {};
    const QFileInfo fi(trackPath);
    const QString base = fi.absolutePath() + QLatin1Char('/') + fi.completeBaseName();

    // 1. External sidecar .lrc file (supports [mm:ss.xx] timestamps and [offset:±ms]).
    const QString lrcPath = base + QStringLiteral(".lrc");
    const QFileInfo lrcInfo(lrcPath);
    if (lrcInfo.isFile() && lrcInfo.size() <= (512 << 10)) {
        QFile lrc(lrcPath);
        if (lrc.open(QIODevice::ReadOnly | QIODevice::Text)) {
            const QVariantList parsed = parseLyricsText(QString::fromUtf8(lrc.read(512 << 10)));
            if (!parsed.isEmpty())
                return parsed;
        }
    }

    // 2. External sidecar .txt lyrics file.
    const QString txtPath = base + QStringLiteral(".txt");
    const QFileInfo txtInfo(txtPath);
    if (txtInfo.isFile() && txtInfo.size() <= (512 << 10)) {
        QFile txt(txtPath);
        if (txt.open(QIODevice::ReadOnly | QIODevice::Text)) {
            const QVariantList parsed = parseLyricsText(QString::fromUtf8(txt.read(512 << 10)));
            if (!parsed.isEmpty())
                return parsed;
        }
    }

    // 3. Embedded audio tag lyrics (ID3v2 USLT, MP4 ©lyr, Xiph LYRICS / UNSYNCEDLYRICS).
    const QByteArray native = QFile::encodeName(trackPath);
    const QString ext = fi.suffix().toLower();
    QString embedded;
    if (ext == QLatin1String("mp3")) {
        TagLib::MPEG::File f(native.constData());
        if (f.isValid())
            embedded = id3v2Lyrics(f.ID3v2Tag());
    } else if (ext == QLatin1String("m4a") || ext == QLatin1String("aac") || ext == QLatin1String("m4b") || ext == QLatin1String("alac")) {
        TagLib::MP4::File f(native.constData());
        if (f.isValid() && f.tag() && f.tag()->contains("\xa9lyr")) {
            const auto sl = f.tag()->item("\xa9lyr").toStringList();
            if (!sl.isEmpty())
                embedded = QString::fromStdString(sl.toString("\n").to8Bit(true));
        }
    } else if (ext == QLatin1String("flac")) {
        TagLib::FLAC::File f(native.constData());
        if (f.isValid()) {
            embedded = xiphLyrics(f.xiphComment(false));
            if (embedded.isEmpty() && f.hasID3v2Tag())
                embedded = id3v2Lyrics(f.ID3v2Tag(false));
        }
    } else if (ext == QLatin1String("ogg") || ext == QLatin1String("oga")) {
        TagLib::Vorbis::File f(native.constData());
        if (f.isValid())
            embedded = xiphLyrics(f.tag());
    } else if (ext == QLatin1String("opus")) {
        TagLib::Ogg::Opus::File f(native.constData());
        if (f.isValid())
            embedded = xiphLyrics(f.tag());
    } else if (ext == QLatin1String("wav")) {
        TagLib::RIFF::WAV::File f(native.constData());
        if (f.isValid() && f.hasID3v2Tag())
            embedded = id3v2Lyrics(f.ID3v2Tag());
    } else if (ext == QLatin1String("aiff") || ext == QLatin1String("aif")) {
        TagLib::RIFF::AIFF::File f(native.constData());
        if (f.isValid() && f.hasID3v2Tag())
            embedded = id3v2Lyrics(f.tag());
    }
    if (!embedded.isEmpty())
        return parseLyricsText(embedded);
    return {};
}
