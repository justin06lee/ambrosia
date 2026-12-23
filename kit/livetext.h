#pragma once

#include <QDir>
#include <QFile>
#include <QImage>
#include <QJsonDocument>
#include <QJsonObject>
#include <QProcess>
#include <QStandardPaths>
#include <QString>
#include <QTemporaryFile>

// Respect System Settings ▸ General ▸ Language & Region ▸ Live Text (default on).
inline bool kitLiveTextEnabled()
{
    const QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation)
        + QStringLiteral("/ambrosia/settings.json");
    QFile f(cfg);
    if (!f.open(QIODevice::ReadOnly))
        return true;
    const QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
    return obj.value(QStringLiteral("liveText")).toBool(true);
}

// Shared macOS-style Live Text (OCR) helper backed by local tesseract.
// Returns recognized UTF-8 text (trimmed), or empty string if Live Text is
// disabled in System Settings, tesseract is unavailable, or no text was recognized.
inline QString kitExtractLiveText(const QImage &image)
{
    if (image.isNull() || !kitLiveTextEnabled())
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
