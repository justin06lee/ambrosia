#pragma once

#include <QFile>
#include <QString>

#include <cerrno>
#include <cstring>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

namespace RestorePlan {

struct Result {
    bool ok = false;
    qint64 sourceBytes = 0;
    QString error;
};

// Pre-flight validation run BEFORE unmounting, unlocking, or opening the target
// volume writable in Disks::restore(). Uses O_NONBLOCK + fstat(S_ISREG) so a
// FIFO/named pipe can never hang Disk Utility, and refuses any source known to
// exceed the target block size before touching the target.
inline Result validateSource(const QString &sourcePath, const QString &targetBlock, qint64 sourceBlockBytes, qint64 targetBlockBytes)
{
    if (targetBlock.isEmpty() || sourcePath.isEmpty())
        return {false, 0, QStringLiteral("Both source and target must be specified.")};
    if (sourcePath == targetBlock)
        return {false, 0, QStringLiteral("Source and target volumes cannot be the same.")};

    if (sourcePath.startsWith(QLatin1String("/org/freedesktop/UDisks2/"))) {
        if (targetBlockBytes > 0 && sourceBlockBytes > targetBlockBytes) {
            return {false, sourceBlockBytes,
                    QStringLiteral("Source volume (%1 bytes) is larger than target volume (%2 bytes).")
                        .arg(sourceBlockBytes)
                        .arg(targetBlockBytes)};
        }
        return {true, sourceBlockBytes, {}};
    }

    const QByteArray raw = QFile::encodeName(sourcePath);
    const int fd = ::open(raw.constData(), O_RDONLY | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0)
        return {false, 0, QStringLiteral("Could not open restore image: %1").arg(QString::fromLocal8Bit(std::strerror(errno)))};

    struct stat st {};
    const int sr = ::fstat(fd, &st);
    const int savedErr = errno;
    ::close(fd);
    if (sr != 0)
        return {false, 0, QStringLiteral("Could not inspect restore image: %1").arg(QString::fromLocal8Bit(std::strerror(savedErr)))};
    if (!S_ISREG(st.st_mode))
        return {false, 0, QStringLiteral("Restore image must be a regular file.")};
    const qint64 sz = qint64(st.st_size);
    if (sz <= 0)
        return {false, 0, QStringLiteral("Restore image is empty.")};
    if (targetBlockBytes > 0 && sz > targetBlockBytes) {
        return {false, sz,
                QStringLiteral("Restore image (%1 bytes) is larger than target volume (%2 bytes).")
                    .arg(sz)
                    .arg(targetBlockBytes)};
    }
    return {true, sz, {}};
}

} // namespace RestorePlan
