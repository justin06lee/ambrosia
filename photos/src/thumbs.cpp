#include "thumbs.h"
#include "video.h"

#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QImage>
#include <QImageReader>
#include <QPainter>
#include <QRunnable>
#include <QThread>
#include <QUuid>

#include <algorithm>
#include <cmath>
#include <cstdio>

namespace
{
// The picture at path, turned as its camera says, its shorter side no
// longer than `side` (0: within `within`, or whole).
QImage read(const QString &path, int side, const QSize &within)
{
    // A film: a still of it.
    if (Video::is(path))
        return Video::frame(path, side, within);
    const QFileInfo fi(path);
    constexpr qint64 kMaxImageBytes = 256ll << 20;
    if (!fi.isFile() || fi.size() <= 0 || fi.size() > kMaxImageBytes)
        return {};
    QImageReader reader(path);
    reader.setAutoTransform(true);
    const QSize whole = reader.size();
    double scale = 1;
    if (whole.isValid() && !whole.isEmpty()) {
        if (whole.width() > 32768 || whole.height() > 32768
            || qint64(whole.width()) * whole.height() > 200000000LL)
            return {};
        if (side > 0) {
            scale = double(side) / std::min(whole.width(), whole.height());
        } else if (within.isValid() && !within.isEmpty()) {
            QSize shown = whole;
            if (reader.transformation() & QImageIOHandler::TransformationRotate90)
                shown.transpose();
            scale = std::min(double(within.width()) / shown.width(), double(within.height()) / shown.height());
        }
        // Keep decoded thumbnails/previews within safe GPU texture bounds even for extreme panoramas.
        const int longest = std::max(whole.width(), whole.height());
        if (longest > 8192)
            scale = std::min(scale, 8192.0 / double(longest));
        // (At the size wanted: a JPEG is decoded at an eighth of the work.)
        if (std::isfinite(scale) && scale > 0.0 && scale < 1.0)
            reader.setScaledSize(QSize(std::clamp(qRound(whole.width() * scale), 1, 8192),
                                       std::clamp(qRound(whole.height() * scale), 1, 8192)));
    }
    QImage picture = reader.read();
    if (!picture.isNull() && side > 0 && std::min(picture.width(), picture.height()) > side * 1.2) {
        // (A reader that knew no size beforehand.)
        picture = picture.width() < picture.height() ? picture.scaledToWidth(side, Qt::SmoothTransformation)
                                                     : picture.scaledToHeight(side, Qt::SmoothTransformation);
    }
    return picture;
}

class Response : public QQuickImageResponse, public QRunnable
{
public:
    Response(const QString &id, const QSize &asked, const QString &cache)
        : m_id(id)
        , m_asked(asked)
        , m_cache(cache)
    {
        setAutoDelete(false);
    }

    QQuickTextureFactory *textureFactory() const override { return QQuickTextureFactory::textureFactoryForImage(m_picture); }
    QString errorString() const override { return m_error; }
    void cancel() override { m_cancelled = true; }

    void run() override
    {
        if (!m_cancelled)
            make();
        // (Nothing of this is touched after: the engine may delete it.)
        Q_EMIT finished();
    }

private:
    void make()
    {
        const int side = std::min(m_id.section(QLatin1Char('/'), 0, 0).toInt(), 4096);
        const QString time = m_id.section(QLatin1Char('/'), 1, 1);
        const QString path = QString::fromUtf8(QByteArray::fromBase64(m_id.section(QLatin1Char('/'), 2).toLatin1(), QByteArray::Base64UrlEncoding));
        if (path.isEmpty() || !QFileInfo(path).isFile()) {
            m_error = QCoreApplication::translate("Ambrosia", "No such picture");
            return;
        }
        if (side <= 0) {
            const QSize bounded = m_asked.isValid() && !m_asked.isEmpty()
                ? QSize(std::clamp(m_asked.width(), 1, 8192), std::clamp(m_asked.height(), 1, 8192))
                : QSize();
            m_picture = read(path, 0, bounded);
            if (m_picture.isNull())
                m_error = QCoreApplication::translate("Ambrosia", "The picture can't be read");
            return;
        }
        const QString folder = m_cache + QStringLiteral("/thumbs/") + QString::number(side);
        const QString kept = folder + QLatin1Char('/') + Thumbs::nameOf(path, time);
        if (m_picture.load(kept)) {
            fit();
            return;
        }
        m_picture = read(path, side, {});
        if (m_picture.isNull()) {
            m_error = QCoreApplication::translate("Ambrosia", "The picture can't be read");
            return;
        }
        // (A JPEG holds nothing see-through: such a picture lies on white.)
        if (m_picture.hasAlphaChannel()) {
            QImage flat(m_picture.size(), QImage::Format_RGB32);
            flat.fill(Qt::white);
            QPainter painter(&flat);
            painter.drawImage(0, 0, m_picture);
            painter.end();
            m_picture = flat;
        }
        if (QDir().mkpath(folder)) {
            const QString making = kept + QStringLiteral(".") + QUuid::createUuid().toString(QUuid::Id128) + QStringLiteral(".tmp");
            if (!m_picture.save(making, "JPEG", 86)
                || std::rename(QFile::encodeName(making).constData(), QFile::encodeName(kept).constData()) != 0)
                QFile::remove(making);
        }
        fit();
    }

    // A thumbnail asked for a cell smaller than it: handed over no
    // larger than covers the cell (a grid of small cells holds a
    // quarter of the memory, or less).
    void fit()
    {
        const int cell = std::min(std::max(m_asked.width(), m_asked.height()), 4096);
        if (cell > 0 && std::min(m_picture.width(), m_picture.height()) > cell * 1.15)
            m_picture = m_picture.scaled(cell, cell, Qt::KeepAspectRatioByExpanding, Qt::SmoothTransformation);
    }

    QString m_id;
    QSize m_asked;
    QString m_cache;
    QImage m_picture;
    QString m_error;
    std::atomic<bool> m_cancelled = false;
};
}

Thumbs::Thumbs(const QString &cache)
    : m_cache(cache)
{
    m_pool.setMaxThreadCount(std::clamp(QThread::idealThreadCount() - 1, 2, 6));
    // (A large photograph is more than Qt allows a picture by default.)
    QImageReader::setAllocationLimit(2048);
}

QString Thumbs::nameOf(const QString &path, const QString &time)
{
    QString safeTime;
    safeTime.reserve(time.size());
    for (const QChar c : time) {
        if (c.isLetterOrNumber() || c == QLatin1Char('-') || c == QLatin1Char('_'))
            safeTime.append(c);
    }
    return QString::fromLatin1(QCryptographicHash::hash(path.toUtf8(), QCryptographicHash::Sha1).toHex()) + QLatin1Char('-') + safeTime
        + QStringLiteral(".jpg");
}

QQuickImageResponse *Thumbs::requestImageResponse(const QString &id, const QSize &requestedSize)
{
    auto *response = new Response(id, requestedSize, m_cache);
    m_pool.start(response, ++m_asked);
    return response;
}
