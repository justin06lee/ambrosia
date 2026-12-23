#include "flow.h"

#include "previews.h"
#include "thumbnailer.h"

#include <QClipboard>
#include <QFile>
#include <QFileInfo>
#include <QFutureWatcher>
#include <QGuiApplication>
#include <QHash>
#include <QMutex>
#include <QUrl>
#include <QtConcurrent>

#include <cmath>

namespace {

QMutex shownLock;
QHash<quint64, std::shared_ptr<const Previews::Flow>> shown;
quint64 lastId = 0;

// The file a thumbnail source names: image://thumb/MTIME/PATH[/…].
QString pathOf(const QString &thumb)
{
    static const QLatin1String prefix("image://thumb/");
    if (!thumb.startsWith(prefix))
        return {};
    return QUrl::fromPercentEncoding(thumb.mid(prefix.size()).section(QLatin1Char('/'), 1, 1).toUtf8());
}

} // namespace

DocumentFlow::DocumentFlow(QObject *parent) : QObject(parent) {}

DocumentFlow::~DocumentFlow()
{
    keep(nullptr);
}

bool DocumentFlow::flows(const QString &name)
{
    static const QStringList kinds = {QStringLiteral("rtf"),  QStringLiteral("rtfd"), QStringLiteral("docx"), QStringLiteral("docm"),
                                      QStringLiteral("dotx"), QStringLiteral("dotm"), QStringLiteral("odt"),  QStringLiteral("ott")};
    return kinds.contains(name.section(QLatin1Char('.'), -1).toLower());
}

void DocumentFlow::setThumb(const QString &thumb)
{
    if (thumb == m_thumb)
        return;
    m_thumb = thumb;
    emit thumbChanged();
    load();
}

void DocumentFlow::setInk(const QColor &ink)
{
    if (ink == m_ink)
        return;
    m_ink = ink;
    emit inkChanged();
    if (m_loading || m_flow)
        load();
}

void DocumentFlow::load()
{
    const quint64 asked = ++m_asked;
    const QString path = pathOf(m_thumb);
    keep(nullptr);
    m_loading = !path.isEmpty() && flows(path);
    emit changed();
    if (!m_loading)
        return;
    auto *watcher = new QFutureWatcher<std::shared_ptr<const Previews::Flow>>(this);
    connect(watcher, &QFutureWatcherBase::finished, this, [this, watcher, asked] {
        watcher->deleteLater();
        if (asked != m_asked)
            return;
        m_loading = false;
        keep(watcher->result());
        emit changed();
    });
    watcher->setFuture(QtConcurrent::run([path, ink = m_ink]() -> std::shared_ptr<const Previews::Flow> {
        QFile file;
        QString package;
        if (!Thumbnailer::openDocument(file, path, &package))
            return {};
        return Previews::Flow::read(file, QFileInfo(path).suffix().toLower(), package, ink);
    }));
}

void DocumentFlow::keep(std::shared_ptr<const Previews::Flow> flow)
{
    const QMutexLocker locker(&shownLock);
    if (m_flow)
        shown.remove(m_id);
    m_flow = std::move(flow);
    if (m_flow) {
        m_id = ++lastId;
        shown.insert(m_id, m_flow);
    }
}

qreal DocumentFlow::wide() const
{
    return m_flow ? m_flow->width() : 0;
}

qreal DocumentFlow::tall() const
{
    return m_flow ? m_flow->height() : 0;
}

qreal DocumentFlow::pageTall() const
{
    return m_flow ? m_flow->page() : 0;
}

bool DocumentFlow::sheet() const
{
    return m_flow && m_flow->sheet();
}

int DocumentFlow::strips() const
{
    return m_flow && m_flow->height() > 0 ? int(std::ceil(m_flow->height() / stripTall())) : 0;
}

QString DocumentFlow::source() const
{
    return m_flow ? QStringLiteral("image://flow/") + QString::number(m_id) : QString();
}

QString DocumentFlow::plainText() const
{
    return m_flow ? m_flow->plainText() : QString();
}

void DocumentFlow::copyAll() const
{
    const QString text = plainText();
    if (!text.isEmpty()) {
        if (QClipboard *cb = QGuiApplication::clipboard())
            cb->setText(text);
    }
}

FlowStrips::FlowStrips() : QQuickImageProvider(QQuickImageProvider::Image, QQmlImageProviderBase::ForceAsynchronousImageLoading) {}

QImage FlowStrips::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    std::shared_ptr<const Previews::Flow> flow;
    {
        const QMutexLocker locker(&shownLock);
        flow = shown.value(id.section(QLatin1Char('/'), 0, 0).toULongLong());
    }
    if (!flow || flow->width() <= 0 || flow->height() <= 0)
        return {};
    const int tall = 512; // DocumentFlow::stripTall
    const qreal scale = requestedSize.width() > 0 ? std::clamp(requestedSize.width() / flow->width(), 0.25, 4.0) : 1.0;
    const int stripIdx = qMax(0, id.section(QLatin1Char('/'), 1, 1).toInt());
    const QImage image = flow->strip(stripIdx * qreal(tall), tall, scale);
    if (size)
        *size = image.size();
    return image;
}
