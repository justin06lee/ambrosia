#include "pages.h"

#include <QHash>
#include <QMutex>
#include <QPainter>
#include <QPdfDocument>

#include <cmath>

namespace
{
struct Entry {
    std::shared_ptr<QPdfDocument> document;
    std::shared_ptr<QRecursiveMutex> lock;
};
QMutex s_lock;
QHash<QString, Entry> s_documents;
}

Pages::Pages()
    : QQuickImageProvider(QQuickImageProvider::Image, QQmlImageProviderBase::ForceAsynchronousImageLoading)
{
}

void Pages::add(const QString &id, const std::shared_ptr<QPdfDocument> &document, const std::shared_ptr<QRecursiveMutex> &lock)
{
    QMutexLocker locker(&s_lock);
    s_documents.insert(id, Entry{document, lock});
}

void Pages::remove(const QString &id)
{
    QMutexLocker locker(&s_lock);
    s_documents.remove(id);
}

QImage Pages::requestImage(const QString &id, QSize *size, const QSize &requested)
{
    const qsizetype slash = id.lastIndexOf(QLatin1Char('/'));
    if (slash <= 0)
        return {};
    Entry entry;
    {
        QMutexLocker locker(&s_lock);
        entry = s_documents.value(id.left(slash));
    }
    bool ok = false;
    const int page = id.mid(slash + 1).toInt(&ok);
    if (!ok || !entry.document || !entry.lock)
        return {};
    QImage drawn;
    {
        QMutexLocker docLock(entry.lock.get());
        if (page < 0 || page >= entry.document->pageCount())
            return {};
        const QSizeF points = entry.document->pagePointSize(page);
        if (!std::isfinite(points.width()) || !std::isfinite(points.height()) || points.width() <= 0 || points.height() <= 0)
            return {};
        // The size asked for; a width alone takes the page's shape, nothing the
        // page's own size in points.
        QSizeF wantF(requested.width(), requested.height());
        if (wantF.width() <= 0 && wantF.height() <= 0)
            wantF = points;
        else if (wantF.height() <= 0)
            wantF.setHeight(wantF.width() * points.height() / points.width());
        else if (wantF.width() <= 0)
            wantF.setWidth(wantF.height() * points.width() / points.height());
        const qreal longer = qMax(wantF.width(), wantF.height());
        if (longer > longest)
            wantF *= qreal(longest) / longer;
        const QSize want(qBound(1, qRound(wantF.width()), longest), qBound(1, qRound(wantF.height()), longest));
        drawn = entry.document->render(page, want);
    }
    if (drawn.isNull())
        return {};
    // PDFium leaves what the page doesn't paint transparent: paper is white.
    QImage paper(drawn.size(), QImage::Format_RGB32);
    paper.fill(Qt::white);
    QPainter painter(&paper);
    painter.drawImage(0, 0, drawn);
    painter.end();
    if (size)
        *size = paper.size();
    return paper;
}
