#pragma once

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QImage>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QProcess>
#include <QSet>
#include <QStandardPaths>
#include <QString>
#include <QStringList>
#include <QTemporaryFile>

// Respect System Settings ▸ General ▸ Language & Region ▸ Live Text (default on),
// cached by settings.json mtime so hover checks stay allocation-free.
inline bool kitLiveTextEnabled()
{
    QString cfgDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgDir.isEmpty())
        cfgDir = QDir::homePath() + QStringLiteral("/.config");
    const QString cfg = cfgDir + QStringLiteral("/ambrosia/settings.json");
    static qint64 s_mtime = -2;
    static qint64 s_size = -2;
    static bool s_enabled = true;
    const QFileInfo fi(cfg);
    const qint64 mt = fi.exists() ? fi.lastModified().toMSecsSinceEpoch() : -1;
    const qint64 sz = fi.exists() ? fi.size() : -1;
    if (mt != s_mtime || sz != s_size) {
        s_mtime = mt;
        s_size = sz;
        if (!fi.exists()) {
            s_enabled = true;
        } else if (fi.isFile() && fi.size() <= (1 << 20)) {
            QFile f(cfg);
            if (f.open(QIODevice::ReadOnly)) {
                QJsonParseError err;
                const QJsonDocument doc = QJsonDocument::fromJson(f.read(1 << 20), &err);
                if (err.error == QJsonParseError::NoError && doc.isObject())
                    s_enabled = doc.object().value(QStringLiteral("liveText")).toBool(true);
            }
        }
    }
    return s_enabled;
}

// Resolve installed tesseract traineddata language string combining English
// with the user's system locale language when available (e.g. "eng+kor").
inline QString kitTesseractLangs(const QString &bin)
{
    static QString s_cached;
    static bool s_checked = false;
    if (s_checked)
        return s_cached;
    s_checked = true;

    QProcess listProc;
    // Tesseract 5.x prints --list-langs to stdout, while Tesseract 4.x prints to stderr.
    listProc.setProcessChannelMode(QProcess::MergedChannels);
    listProc.start(bin, {QStringLiteral("--list-langs")});
    if (!listProc.waitForStarted(2000) || !listProc.waitForFinished(3000)) {
        listProc.kill();
        listProc.waitForFinished(1000);
        return s_cached;
    }
    if (listProc.exitStatus() != QProcess::NormalExit || listProc.exitCode() != 0)
        return s_cached;
    QSet<QString> installed;
    listProc.setReadChannel(QProcess::StandardOutput);
    const QStringList lines = QString::fromUtf8(listProc.read(64 * 1024)).split(QLatin1Char('\n'), Qt::SkipEmptyParts);
    for (const QString &raw : lines) {
        const QString code = raw.trimmed();
        if (!code.isEmpty() && !code.contains(QLatin1Char(' ')) && !code.contains(QLatin1Char(':')))
            installed.insert(code);
    }
    if (installed.isEmpty())
        return s_cached;

    QStringList wanted;
    if (installed.contains(QStringLiteral("eng")))
        wanted << QStringLiteral("eng");

    QStringList localeCodes;
    switch (QLocale().language()) {
    case QLocale::Korean:     localeCodes << QStringLiteral("kor"); break;
    case QLocale::Japanese:   localeCodes << QStringLiteral("jpn"); break;
    case QLocale::Chinese:
        localeCodes << (QLocale().script() == QLocale::TraditionalHanScript ? QStringLiteral("chi_tra") : QStringLiteral("chi_sim"));
        break;
    case QLocale::French:     localeCodes << QStringLiteral("fra"); break;
    case QLocale::German:     localeCodes << QStringLiteral("deu"); break;
    case QLocale::Spanish:    localeCodes << QStringLiteral("spa"); break;
    case QLocale::Italian:    localeCodes << QStringLiteral("ita"); break;
    case QLocale::Portuguese: localeCodes << QStringLiteral("por"); break;
    case QLocale::Russian:    localeCodes << QStringLiteral("rus"); break;
    case QLocale::Arabic:     localeCodes << QStringLiteral("ara"); break;
    case QLocale::Dutch:      localeCodes << QStringLiteral("nld"); break;
    case QLocale::Polish:     localeCodes << QStringLiteral("pol"); break;
    case QLocale::Swedish:    localeCodes << QStringLiteral("swe"); break;
    case QLocale::Turkish:    localeCodes << QStringLiteral("tur"); break;
    case QLocale::Vietnamese: localeCodes << QStringLiteral("vie"); break;
    case QLocale::Thai:       localeCodes << QStringLiteral("tha"); break;
    case QLocale::Hindi:      localeCodes << QStringLiteral("hin"); break;
    case QLocale::Ukrainian:  localeCodes << QStringLiteral("ukr"); break;
    default: break;
    }
    for (const QString &c : std::as_const(localeCodes)) {
        if (installed.contains(c) && !wanted.contains(c))
            wanted << c;
    }
    s_cached = wanted.join(QLatin1Char('+'));
    return s_cached;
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
    QString tmpBase = QStandardPaths::writableLocation(QStandardPaths::RuntimeLocation);
    if (tmpBase.isEmpty())
        tmpBase = QDir::tempPath();
    QTemporaryFile tmp(tmpBase + QStringLiteral("/ambrosia-livetext-XXXXXX.png"));
    tmp.setAutoRemove(true);
    if (!tmp.open())
        return {};
    tmp.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    const QString path = tmp.fileName();
    tmp.close();
    if (!image.save(path, "PNG"))
        return {};

    QStringList args{path, QStringLiteral("stdout"), QStringLiteral("--psm"), QStringLiteral("3")};
    const QString langs = kitTesseractLangs(bin);
    if (!langs.isEmpty())
        args << QStringLiteral("-l") << langs;

    QProcess proc;
    proc.start(bin, args);
    if (!proc.waitForStarted(3000) || !proc.waitForFinished(12000)) {
        proc.kill();
        proc.waitForFinished(1000);
        return {};
    }
    if (proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0)
        return {};
    proc.setReadChannel(QProcess::StandardOutput);
    return QString::fromUtf8(proc.read(4 << 20)).trimmed();
}
