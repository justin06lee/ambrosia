#include "video.h"

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QProcess>
#include <QStandardPaths>
#include <QStringList>

#include <cmath>

namespace
{
// What a program printed, or nothing where it failed or took too long.
QByteArray run(const QString &program, const QStringList &arguments, int patience)
{
    QProcess process;
    process.setProcessChannelMode(QProcess::SeparateChannels);
    process.setStandardErrorFile(QProcess::nullDevice());
    process.start(program, arguments, QIODevice::ReadOnly);
    if (!process.waitForStarted(3000))
        return {};
    if (!process.waitForFinished(patience)) {
        process.kill();
        process.waitForFinished(1000);
        return {};
    }
    if (process.exitStatus() != QProcess::NormalExit || process.exitCode() != 0)
        return {};
    return process.readAllStandardOutput();
}

QImage still(const QString &path, int side, const QSize &within, bool fromStart)
{
    QStringList arguments{QStringLiteral("-v"), QStringLiteral("error"), QStringLiteral("-nostdin")};
    if (!fromStart)
        arguments << QStringLiteral("-ss") << QStringLiteral("1");
    arguments << QStringLiteral("-i") << path << QStringLiteral("-frames:v") << QStringLiteral("1");
    // (After ffmpeg has turned it as it plays: iw and ih are as shown.)
    if (side > 0) {
        arguments << QStringLiteral("-vf")
                  << QStringLiteral("scale=w='if(lt(iw,ih),%1,-2)':h='if(lt(iw,ih),-2,%1)'").arg(side);
    } else if (within.isValid() && !within.isEmpty()) {
        arguments << QStringLiteral("-vf")
                  << QStringLiteral("scale=w='min(iw,%1)':h='min(ih,%2)':force_original_aspect_ratio=decrease").arg(within.width()).arg(within.height());
    }
    arguments << QStringLiteral("-f") << QStringLiteral("image2pipe") << QStringLiteral("-c:v") << QStringLiteral("bmp") << QStringLiteral("-");
    return QImage::fromData(run(QStringLiteral("ffmpeg"), arguments, 20000), "BMP");
}
}

bool Video::available()
{
    static const bool there = !QStandardPaths::findExecutable(QStringLiteral("ffprobe")).isEmpty()
        && !QStandardPaths::findExecutable(QStringLiteral("ffmpeg")).isEmpty();
    return there;
}

const QStringList &Video::kinds()
{
    static const QStringList kinds{QStringLiteral("mp4"), QStringLiteral("m4v"), QStringLiteral("mov"), QStringLiteral("mkv"),
                                   QStringLiteral("webm"), QStringLiteral("avi"), QStringLiteral("3gp"), QStringLiteral("mts"),
                                   QStringLiteral("m2ts"), QStringLiteral("mpg"), QStringLiteral("mpeg"), QStringLiteral("ogv")};
    return kinds;
}

bool Video::is(const QString &path)
{
    return available() && kinds().contains(QFileInfo(path).suffix().toLower());
}

bool Video::probe(const QString &path, Facts &facts)
{
    const QByteArray said = run(QStringLiteral("ffprobe"),
                                {QStringLiteral("-v"), QStringLiteral("error"), QStringLiteral("-select_streams"), QStringLiteral("v:0"),
                                 QStringLiteral("-show_entries"),
                                 QStringLiteral("stream=width,height,duration:stream_tags=rotate:stream_side_data=rotation:format=duration:format_tags=creation_time"),
                                 QStringLiteral("-of"), QStringLiteral("json"), path},
                                10000);
    const QJsonObject all = QJsonDocument::fromJson(said).object();
    const QJsonArray streams = all.value(QLatin1String("streams")).toArray();
    if (streams.isEmpty())
        return false;
    const QJsonObject stream = streams.first().toObject();
    facts.width = stream.value(QLatin1String("width")).toInt();
    facts.height = stream.value(QLatin1String("height")).toInt();
    if (facts.width <= 0 || facts.height <= 0)
        return false;
    // Held on its side: a quarter turn, said one of two ways.
    double turn = stream.value(QLatin1String("tags")).toObject().value(QLatin1String("rotate")).toString().toDouble();
    const QJsonArray sides = stream.value(QLatin1String("side_data_list")).toArray();
    for (const QJsonValue side : sides) {
        const QJsonValue rotation = side.toObject().value(QLatin1String("rotation"));
        if (!rotation.isUndefined())
            turn = rotation.isString() ? rotation.toString().toDouble() : rotation.toDouble();
    }
    if (std::lround(std::fabs(turn)) % 180 == 90)
        std::swap(facts.width, facts.height);
    const QJsonObject format = all.value(QLatin1String("format")).toObject();
    double seconds = format.value(QLatin1String("duration")).toString().toDouble();
    if (seconds <= 0)
        seconds = stream.value(QLatin1String("duration")).toString().toDouble();
    facts.duration = std::max<qint64>(1, std::llround(seconds * 1000));
    const QDateTime made = QDateTime::fromString(format.value(QLatin1String("tags")).toObject().value(QLatin1String("creation_time")).toString(),
                                                 Qt::ISODateWithMs);
    // (A file that never knew the time says 1904 or 1970.)
    facts.taken = made.isValid() && made.date().year() > 1980 ? made.toMSecsSinceEpoch() : 0;
    return true;
}

QImage Video::frame(const QString &path, int side, const QSize &within)
{
    QImage picture = still(path, side, within, false);
    if (picture.isNull())
        picture = still(path, side, within, true);
    return picture;
}

bool Video::rotate(const QString &path, bool left)
{
    if (!is(path))
        return false;
    const QByteArray said = run(QStringLiteral("ffprobe"),
                                {QStringLiteral("-v"), QStringLiteral("error"), QStringLiteral("-select_streams"), QStringLiteral("v:0"),
                                 QStringLiteral("-show_entries"), QStringLiteral("stream_tags=rotate:stream_side_data=rotation"),
                                 QStringLiteral("-of"), QStringLiteral("json"), path},
                                10000);
    int cur = 0;
    const QJsonArray streams = QJsonDocument::fromJson(said).object().value(QLatin1String("streams")).toArray();
    if (!streams.isEmpty()) {
        const QJsonObject stream = streams.first().toObject();
        cur = int(std::lround(stream.value(QLatin1String("tags")).toObject().value(QLatin1String("rotate")).toString().toDouble()));
        for (const QJsonValue side : stream.value(QLatin1String("side_data_list")).toArray()) {
            const QJsonValue r = side.toObject().value(QLatin1String("rotation"));
            if (!r.isUndefined())
                cur = int(std::lround(r.isString() ? r.toString().toDouble() : r.toDouble()));
        }
    }
    const int next = ((cur + (left ? 90 : 270)) % 360 + 360) % 360;
    const QFileInfo info(path);
    const QString tmp = info.dir().filePath(QStringLiteral(".amb-rot-%1.%2").arg(info.completeBaseName(), info.suffix()));
    QFile::remove(tmp);
    QProcess proc;
    proc.setProcessChannelMode(QProcess::SeparateChannels);
    proc.setStandardErrorFile(QProcess::nullDevice());
    proc.start(QStringLiteral("ffmpeg"),
               {QStringLiteral("-y"), QStringLiteral("-v"), QStringLiteral("error"), QStringLiteral("-nostdin"),
                QStringLiteral("-i"), path, QStringLiteral("-c"), QStringLiteral("copy"),
                QStringLiteral("-metadata:s:v:0"), QStringLiteral("rotate=%1").arg(next), tmp});
    if (!proc.waitForFinished(30000) || proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0 || !QFileInfo::exists(tmp)) {
        QFile::remove(tmp);
        return false;
    }
    QFile::remove(path);
    if (!QFile::rename(tmp, path)) {
        QFile::remove(tmp);
        return false;
    }
    return true;
}

QString Video::trim(const QString &path, qint64 startMs, qint64 endMs, bool replaceOriginal)
{
    if (!is(path) || startMs < 0 || endMs <= startMs + 100)
        return {};
    const QFileInfo info(path);
    const QString ext = info.suffix();
    QString target;
    if (replaceOriginal) {
        target = info.dir().filePath(QStringLiteral(".amb-trim-%1.%2").arg(info.completeBaseName(), ext));
    } else {
        target = info.dir().filePath(QStringLiteral("%1 (Trimmed).%2").arg(info.completeBaseName(), ext));
        for (int n = 2; QFileInfo::exists(target); ++n)
            target = info.dir().filePath(QStringLiteral("%1 (Trimmed %2).%3").arg(info.completeBaseName()).arg(n).arg(ext));
    }
    QFile::remove(target);
    const QString startSec = QString::number(double(startMs) / 1000.0, 'f', 3);
    const QString endSec = QString::number(double(endMs) / 1000.0, 'f', 3);
    QProcess proc;
    proc.setProcessChannelMode(QProcess::SeparateChannels);
    proc.setStandardErrorFile(QProcess::nullDevice());
    proc.start(QStringLiteral("ffmpeg"),
               {QStringLiteral("-y"), QStringLiteral("-v"), QStringLiteral("error"), QStringLiteral("-nostdin"),
                QStringLiteral("-ss"), startSec, QStringLiteral("-to"), endSec,
                QStringLiteral("-i"), path, QStringLiteral("-c"), QStringLiteral("copy"),
                QStringLiteral("-avoid_negative_ts"), QStringLiteral("make_zero"), target});
    if (!proc.waitForFinished(60000) || proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0 || !QFileInfo::exists(target)) {
        QFile::remove(target);
        return {};
    }
    if (replaceOriginal) {
        QFile::remove(path);
        if (!QFile::rename(target, path)) {
            QFile::remove(target);
            return {};
        }
        return path;
    }
    return target;
}
