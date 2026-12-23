#pragma once

#include <QDir>
#include <QImage>
#include <QProcess>
#include <QStandardPaths>
#include <QString>
#include <QTemporaryFile>

// Shared macOS-style Live Text (OCR) helper backed by local tesseract.
// Returns recognized UTF-8 text (trimmed), or empty string if tesseract is
// unavailable or no text was recognized.
inline QString kitExtractLiveText(const QImage &image)
{
    if (image.isNull())
        return {};
    const QString bin = QStandardPaths::findExecutable(QStringLiteral("tesseract"));
    if (bin.isEmpty())
        return {};
    QTemporaryFile tmp(QDir::tempPath() + QStringLiteral("/ambrosia-livetext-XXXXXX.png"));
    tmp.setAutoRemove(true);
    if (!tmp.open())
        return {};
    const QString path = tmp.fileName();
    tmp.close();
    if (!image.save(path, "PNG"))
        return {};

    QProcess proc;
    proc.start(bin, {path, QStringLiteral("stdout"), QStringLiteral("--psm"), QStringLiteral("3")});
    if (!proc.waitForStarted(3000) || !proc.waitForFinished(12000)) {
        proc.kill();
        return {};
    }
    if (proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0)
        return {};
    return QString::fromUtf8(proc.readAllStandardOutput()).trimmed();
}
