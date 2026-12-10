#pragma once

#include <QQuickAsyncImageProvider>
#include <QThreadPool>

#include <atomic>

// image://photo/<size>/<the file's time>/<its path, base64>: a picture
// of the library, read on other threads. <size> is the length of its
// shorter side: 256, 512 or 1024 for a thumbnail, which is made once and
// kept (in the library's cache, by the file's path and time), and handed
// over no larger than covers the size asked; 0 for the picture itself,
// no larger than asked. The newest asking is served
// first: what scrolled past waits behind what is in view.
class Thumbs : public QQuickAsyncImageProvider
{
public:
    explicit Thumbs(const QString &cache);
    // The name a picture's thumbnail is kept by, in the folder of its size:
    // by its path and its file's time (the Library sweeps out the others).
    static QString nameOf(const QString &path, const QString &time);
    QQuickImageResponse *requestImageResponse(const QString &id, const QSize &requestedSize) override;

private:
    QString m_cache;
    QThreadPool m_pool;
    std::atomic<int> m_asked = 0;
};
