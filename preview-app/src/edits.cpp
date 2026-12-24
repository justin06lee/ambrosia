#include "edits.h"

#include <QFileInfo>
#include <QHash>
#include <QList>
#include <QImageReader>
#include <QMutex>
#include <QMutexLocker>
#include <QUrl>

namespace
{
struct Store {
    QMutex lock;
    QHash<QString, QImage> pictures;
    // What each was before/after its last changes, newest last; a null one is
    // the file itself.
    QHash<QString, QList<QImage>> before;
    QHash<QString, QList<QImage>> after;
    // Unmodified base for the active Adjust Color session (so repeated drags don't compound).
    QHash<QString, QImage> bases;
    QHash<QString, int> revisions;
};
Store &store()
{
    static Store kept;
    return kept;
}
}

QImage Edits::read(const QString &path, QString *why)
{
    {
        QMutexLocker locker(&store().lock);
        const auto found = store().pictures.constFind(path);
        if (found != store().pictures.constEnd())
            return *found;
    }
    if (!QFileInfo(path).isFile()) {
        if (why)
            *why = QStringLiteral("Not a regular file.");
        return {};
    }
    QImageReader reader(path);
    reader.setAutoTransform(true);
    const QSize dims = reader.size();
    if (dims.isValid() && (dims.width() > 32768 || dims.height() > 32768
                           || qint64(dims.width()) * dims.height() > 200000000LL)) {
        if (why)
            *why = QStringLiteral("Image dimensions exceed safe memory limits.");
        return {};
    }
    const QImage picture = reader.read();
    if (picture.isNull() && why)
        *why = reader.errorString();
    return picture;
}

bool Edits::has(const QString &path)
{
    QMutexLocker locker(&store().lock);
    return store().pictures.contains(path);
}

void Edits::set(const QString &path, const QImage &picture)
{
    if (picture.isNull())
        return;
    QMutexLocker locker(&store().lock);
    QList<QImage> &before = store().before[path];
    before.append(store().pictures.value(path));
    if (before.size() > 20)
        before.removeFirst();
    store().after.remove(path);
    store().pictures.insert(path, picture);
    store().bases.remove(path);
    store().revisions[path] += 1;
}

void Edits::previewReplace(const QString &path, const QImage &picture)
{
    if (picture.isNull())
        return;
    QMutexLocker locker(&store().lock);
    store().pictures.insert(path, picture);
    store().revisions[path] += 1;
}

QImage Edits::readBase(const QString &path, bool resetBase)
{
    {
        QMutexLocker locker(&store().lock);
        if (!resetBase) {
            const auto found = store().bases.constFind(path);
            if (found != store().bases.constEnd())
                return *found;
        }
    }
    const QImage cur = read(path);
    if (!cur.isNull()) {
        QMutexLocker locker(&store().lock);
        store().bases.insert(path, cur);
    }
    return cur;
}

void Edits::keepBase(const QString &path, const QImage &base)
{
    QMutexLocker locker(&store().lock);
    store().bases.insert(path, base);
}

void Edits::drop(const QString &path)
{
    QMutexLocker locker(&store().lock);
    store().before.remove(path);
    store().after.remove(path);
    store().bases.remove(path);
    if (store().pictures.remove(path) > 0)
        store().revisions[path] += 1;
}

bool Edits::undo(const QString &path)
{
    QMutexLocker locker(&store().lock);
    store().bases.remove(path);
    const auto before = store().before.find(path);
    if (before == store().before.end() || before->isEmpty())
        return false;
    QList<QImage> &after = store().after[path];
    after.append(store().pictures.value(path));
    if (after.size() > 20)
        after.removeFirst();
    const QImage was = before->takeLast();
    if (was.isNull())
        store().pictures.remove(path);
    else
        store().pictures.insert(path, was);
    store().revisions[path] += 1;
    return true;
}

bool Edits::redo(const QString &path)
{
    QMutexLocker locker(&store().lock);
    store().bases.remove(path);
    const auto after = store().after.find(path);
    if (after == store().after.end() || after->isEmpty())
        return false;
    QList<QImage> &before = store().before[path];
    before.append(store().pictures.value(path));
    if (before.size() > 20)
        before.removeFirst();
    const QImage next = after->takeLast();
    if (next.isNull())
        store().pictures.remove(path);
    else
        store().pictures.insert(path, next);
    store().revisions[path] += 1;
    return true;
}

void Edits::touch(const QString &path)
{
    QMutexLocker locker(&store().lock);
    store().revisions[path] += 1;
}

int Edits::revision(const QString &path)
{
    QMutexLocker locker(&store().lock);
    return store().revisions.value(path, 0);
}

QUrl Edits::shownAs(const QString &path)
{
    const int revision = Edits::revision(path);
    if (revision == 0)
        return QUrl::fromLocalFile(path);
    return QUrl(QStringLiteral("image://edit/%1/%2").arg(revision).arg(QString::fromLatin1(path.toUtf8().toBase64(QByteArray::Base64UrlEncoding | QByteArray::OmitTrailingEquals))));
}

EditProvider::EditProvider()
    : QQuickImageProvider(QQuickImageProvider::Image)
{
}

QImage EditProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    const QString encoded = id.section(QLatin1Char('/'), 1);
    if (encoded.isEmpty())
        return {};
    const QString path = QString::fromUtf8(QByteArray::fromBase64(encoded.toLatin1(), QByteArray::Base64UrlEncoding));
    if (path.isEmpty())
        return {};
    QImage picture = Edits::read(path);
    if (size)
        *size = picture.size();
    if (picture.isNull())
        return picture;
    // As an Image's sourceSize asks of a file: one side given, the other
    // follows; never larger than the picture.
    QSize wanted = picture.size();
    if (requestedSize.width() > 0 && requestedSize.height() > 0)
        wanted.scale(requestedSize, Qt::KeepAspectRatio);
    else if (requestedSize.width() > 0)
        wanted.scale(requestedSize.width(), 1 << 24, Qt::KeepAspectRatio);
    else if (requestedSize.height() > 0)
        wanted.scale(1 << 24, requestedSize.height(), Qt::KeepAspectRatio);
    if (wanted.isValid() && (wanted.width() < picture.width() || wanted.height() < picture.height()))
        picture = picture.scaled(wanted, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
    return picture;
}
