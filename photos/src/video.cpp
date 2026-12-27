#include "video.h"

#include <QDateTime>
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QProcess>
#include <QStandardPaths>
#include <QStringList>
#include <QTemporaryDir>
#include <QTextStream>
#include <QUuid>

#include <algorithm>
#include <cmath>
#include <cstdio>

namespace
{
bool waitProcessWithCancel(QProcess &proc, int timeoutMs, const std::shared_ptr<std::atomic<bool>> &cancelFlag)
{
    QElapsedTimer timer;
    timer.start();
    while (proc.state() != QProcess::NotRunning) {
        if (cancelFlag && cancelFlag->load()) {
            proc.kill();
            proc.waitForFinished(1000);
            return false;
        }
        const qint64 rem = qint64(timeoutMs) - timer.elapsed();
        if (rem <= 0) {
            proc.kill();
            proc.waitForFinished(1000);
            return false;
        }
        if (proc.waitForFinished(static_cast<int>(std::min<qint64>(50, rem))))
            break;
    }
    return !(cancelFlag && cancelFlag->load());
}

QByteArray runWithCancel(const QString &program, const QStringList &arguments, int patience,
                         const std::shared_ptr<std::atomic<bool>> &cancelFlag)
{
    if (cancelFlag && cancelFlag->load())
        return {};
    QProcess process;
    process.setProcessChannelMode(QProcess::SeparateChannels);
    process.setStandardErrorFile(QProcess::nullDevice());
    process.start(program, arguments, QIODevice::ReadOnly);
    if (!process.waitForStarted(3000))
        return {};
    if (!waitProcessWithCancel(process, patience, cancelFlag))
        return {};
    if (process.exitStatus() != QProcess::NormalExit || process.exitCode() != 0)
        return {};
    static constexpr qint64 kMaxToolStdout = 64 << 20;
    const QByteArray out = process.read(kMaxToolStdout + 1);
    return out.size() > kMaxToolStdout ? QByteArray() : out;
}

// What a program printed, or nothing where it failed or took too long.
QByteArray run(const QString &program, const QStringList &arguments, int patience)
{
    return runWithCancel(program, arguments, patience, nullptr);
}

QImage still(const QString &path, int side, const QSize &within, bool fromStart)
{
    const QString absPath = QFileInfo(path).absoluteFilePath();
    if (absPath.isEmpty() || !QFileInfo(absPath).isFile())
        return {};
    QStringList arguments{QStringLiteral("-v"), QStringLiteral("error"), QStringLiteral("-nostdin")};
    if (!fromStart)
        arguments << QStringLiteral("-ss") << QStringLiteral("1");
    arguments << QStringLiteral("-i") << absPath << QStringLiteral("-frames:v") << QStringLiteral("1");
    // (After ffmpeg has turned it as it plays: iw and ih are as shown.)
    if (side > 0) {
        const int clampedSide = std::clamp(side, 1, 4096);
        arguments << QStringLiteral("-vf")
                  << QStringLiteral("scale=w='if(lt(iw,ih),%1,-2)':h='if(lt(iw,ih),-2,%1)'").arg(clampedSide);
    } else if (within.isValid() && !within.isEmpty()) {
        const int w = std::clamp(within.width(), 1, 4096);
        const int h = std::clamp(within.height(), 1, 4096);
        arguments << QStringLiteral("-vf")
                  << QStringLiteral("scale=w='min(iw,%1)':h='min(ih,%2)':force_original_aspect_ratio=decrease").arg(w).arg(h);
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
    const QString absPath = QFileInfo(path).absoluteFilePath();
    if (absPath.isEmpty() || !QFileInfo(absPath).isFile())
        return false;
    const QByteArray said = run(QStringLiteral("ffprobe"),
                                {QStringLiteral("-v"), QStringLiteral("error"), QStringLiteral("-select_streams"), QStringLiteral("v:0"),
                                 QStringLiteral("-show_entries"),
                                 QStringLiteral("stream=width,height,duration:stream_tags=rotate:stream_side_data=rotation:format=duration:format_tags=creation_time"),
                                 QStringLiteral("-of"), QStringLiteral("json"), absPath},
                                10000);
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(said, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject())
        return false;
    const QJsonObject all = doc.object();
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
    if (std::isfinite(turn) && std::lround(std::fmod(std::fabs(turn), 360.0)) % 180 == 90)
        std::swap(facts.width, facts.height);
    const QJsonObject format = all.value(QLatin1String("format")).toObject();
    double seconds = format.value(QLatin1String("duration")).toString().toDouble();
    if (!std::isfinite(seconds) || seconds <= 0)
        seconds = stream.value(QLatin1String("duration")).toString().toDouble();
    facts.duration = (std::isfinite(seconds) && seconds > 0 && seconds < 1e9)
        ? std::max<qint64>(1, std::llround(seconds * 1000.0))
        : 1;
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
    const QString absPath = QFileInfo(path).absoluteFilePath();
    if (!is(absPath) || !QFileInfo(absPath).isFile())
        return false;
    const QByteArray said = run(QStringLiteral("ffprobe"),
                                {QStringLiteral("-v"), QStringLiteral("error"), QStringLiteral("-select_streams"), QStringLiteral("v:0"),
                                 QStringLiteral("-show_entries"), QStringLiteral("stream_tags=rotate:stream_side_data=rotation"),
                                 QStringLiteral("-of"), QStringLiteral("json"), absPath},
                                10000);
    int cur = 0;
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(said, &err);
    const QJsonArray streams = (err.error == QJsonParseError::NoError && doc.isObject())
        ? doc.object().value(QLatin1String("streams")).toArray()
        : QJsonArray{};
    if (!streams.isEmpty()) {
        const QJsonObject stream = streams.first().toObject();
        double rot = stream.value(QLatin1String("tags")).toObject().value(QLatin1String("rotate")).toString().toDouble();
        for (const QJsonValue side : stream.value(QLatin1String("side_data_list")).toArray()) {
            const QJsonValue r = side.toObject().value(QLatin1String("rotation"));
            if (!r.isUndefined())
                rot = r.isString() ? r.toString().toDouble() : r.toDouble();
        }
        if (std::isfinite(rot))
            cur = int(std::lround(std::fmod(rot, 360.0)));
    }
    const int next = ((cur + (left ? 90 : 270)) % 360 + 360) % 360;
    const QFileInfo info(absPath);
    const QString nonce = QUuid::createUuid().toString(QUuid::Id128).left(8);
    const QString tmp = info.dir().filePath(QStringLiteral(".amb-rot-%1-%2.%3").arg(nonce, info.completeBaseName(), info.suffix()));
    QFile::remove(tmp);
    QProcess proc;
    proc.setProcessChannelMode(QProcess::SeparateChannels);
    proc.setStandardErrorFile(QProcess::nullDevice());
    proc.start(QStringLiteral("ffmpeg"),
               {QStringLiteral("-y"), QStringLiteral("-v"), QStringLiteral("error"), QStringLiteral("-nostdin"),
                QStringLiteral("-display_rotation:v:0"), QString::number(next),
                QStringLiteral("-i"), absPath, QStringLiteral("-c"), QStringLiteral("copy"), tmp});
    const bool finished = proc.waitForFinished(30000);
    if (!finished) {
        proc.kill();
        proc.waitForFinished(1000);
    }
    if (!finished || proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0 || QFileInfo(tmp).size() <= 0) {
        QFile::remove(tmp);
        return false;
    }
    QFile::setPermissions(tmp, info.permissions());
    if (std::rename(QFile::encodeName(tmp).constData(), QFile::encodeName(absPath).constData()) != 0) {
        QFile::remove(tmp);
        return false;
    }
    return true;
}

QString Video::trim(const QString &path, qint64 startMs, qint64 endMs, bool replaceOriginal)
{
    const QString absPath = QFileInfo(path).absoluteFilePath();
    if (!is(absPath) || !QFileInfo(absPath).isFile() || startMs < 0 || endMs <= startMs + 100)
        return {};
    const QFileInfo info(absPath);
    const QString ext = info.suffix();
    QString target;
    if (replaceOriginal) {
        const QString nonce = QUuid::createUuid().toString(QUuid::Id128).left(8);
        target = info.dir().filePath(QStringLiteral(".amb-trim-%1-%2.%3").arg(nonce, info.completeBaseName(), ext));
    } else {
        target = info.dir().filePath(QStringLiteral("%1 (Trimmed).%2").arg(info.completeBaseName(), ext));
        for (int n = 2; QFileInfo::exists(target) && n < 10000; ++n)
            target = info.dir().filePath(QStringLiteral("%1 (Trimmed %2).%3").arg(info.completeBaseName()).arg(n).arg(ext));
        if (QFileInfo::exists(target))
            return {};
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
                QStringLiteral("-i"), absPath, QStringLiteral("-c"), QStringLiteral("copy"),
                QStringLiteral("-avoid_negative_ts"), QStringLiteral("make_zero"), target});
    const bool finished = proc.waitForFinished(60000);
    if (!finished) {
        proc.kill();
        proc.waitForFinished(1000);
    }
    if (!finished || proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0 || QFileInfo(target).size() <= 0) {
        QFile::remove(target);
        return {};
    }
    if (replaceOriginal) {
        QFile::setPermissions(target, info.permissions());
        if (std::rename(QFile::encodeName(target).constData(), QFile::encodeName(absPath).constData()) != 0) {
            QFile::remove(target);
            return {};
        }
        return absPath;
    }
    return target;
}

bool Video::exportSlideshow(const QStringList &paths, const QString &outputPath, double secondsPerSlide, const QString &audioPath, bool fitToMusic, int width, int height, const std::shared_ptr<std::atomic<bool>> &cancelFlag)
{
    if (cancelFlag && cancelFlag->load())
        return false;
    const QString absOut = QFileInfo(outputPath).absoluteFilePath();
    if (!available() || paths.isEmpty() || absOut.isEmpty())
        return false;
    const QFileInfo outInfo(absOut);
    if (outInfo.exists() && (!outInfo.isFile() || outInfo.isSymLink()))
        return false;
    double dur = std::isfinite(secondsPerSlide) ? qBound(1.0, secondsPerSlide, 30.0) : 4.0;
    const int w = qBound(320, width - (width % 2), 3840);
    const int h = qBound(240, height - (height % 2), 2160);

    QTemporaryDir tmp;
    if (!tmp.isValid())
        return false;

    QStringList frames;
    int idx = 0;
    for (const QString &p : paths) {
        if (cancelFlag && cancelFlag->load())
            return false;
        if (frames.size() >= 1000)
            break;
        const QString absSlide = QFileInfo(p).absoluteFilePath();
        if (absSlide.isEmpty() || !QFileInfo(absSlide).isFile()
            || absSlide.contains(QLatin1Char('\n')) || absSlide.contains(QLatin1Char('\r')) || absSlide.contains(QChar(0)))
            continue;
        if (is(absSlide)) {
            const QImage still = frame(absSlide, 0, QSize(w, h));
            if (cancelFlag && cancelFlag->load())
                return false;
            if (still.isNull())
                continue;
            const QString png = tmp.filePath(QStringLiteral("slide_%1.png").arg(idx++));
            if (still.save(png, "PNG"))
                frames.append(png);
        } else {
            frames.append(absSlide);
        }
    }
    if (frames.isEmpty() || (cancelFlag && cancelFlag->load()))
        return false;

    const QString absAudio = audioPath.isEmpty() ? QString() : QFileInfo(audioPath).absoluteFilePath();
    const bool hasMusic = !absAudio.isEmpty() && QFileInfo(absAudio).isFile();
    if (fitToMusic && hasMusic) {
        // Probe container duration directly (do NOT use Video::probe which filters `-select_streams v:0`
        // and therefore fails on audio-only MP3/M4A/WAV/FLAC files!).
        const QByteArray rawDur = runWithCancel(
            QStringLiteral("ffprobe"),
            {QStringLiteral("-v"), QStringLiteral("error"),
             QStringLiteral("-show_entries"), QStringLiteral("format=duration"),
             QStringLiteral("-of"), QStringLiteral("default=noprint_wrappers=1:nokey=1"),
             absAudio},
            10000, cancelFlag);
        if (cancelFlag && cancelFlag->load())
            return false;
        bool okDur = false;
        const double secs = QString::fromUtf8(rawDur).trimmed().toDouble(&okDur);
        if (okDur && std::isfinite(secs) && secs > 0.0 && secs < 1e6)
            dur = qBound(1.0, secs / double(frames.size()), 30.0);
    }

    const QString listPath = tmp.filePath(QStringLiteral("slides.txt"));
    QFile listFile(listPath);
    if (!listFile.open(QIODevice::WriteOnly | QIODevice::Text))
        return false;
    QTextStream ts(&listFile);
    auto quote = [](QString s) {
        s.replace(QLatin1Char('\''), QStringLiteral("'\\''"));
        return QStringLiteral("'") + s + QStringLiteral("'");
    };
    for (const QString &f : frames) {
        ts << "file " << quote(f) << "\n";
        ts << "duration " << QString::number(dur, 'f', 2) << "\n";
    }
    // ffmpeg concat demuxer requires repeating the final file without duration.
    ts << "file " << quote(frames.last()) << "\n";
    listFile.close();

    if (cancelFlag && cancelFlag->load())
        return false;

    const QString nonce = QUuid::createUuid().toString(QUuid::Id128).left(8);
    const QString stagingPath = outInfo.dir().filePath(QStringLiteral(".amb-slide-%1-%2.%3").arg(nonce, outInfo.completeBaseName(), outInfo.suffix().isEmpty() ? QStringLiteral("mp4") : outInfo.suffix()));
    QFile::remove(stagingPath);
    QStringList args{
        QStringLiteral("-y"), QStringLiteral("-v"), QStringLiteral("error"), QStringLiteral("-nostdin"),
        QStringLiteral("-f"), QStringLiteral("concat"), QStringLiteral("-safe"), QStringLiteral("0"),
        QStringLiteral("-i"), listPath,
    };
    if (hasMusic) {
        args << QStringLiteral("-stream_loop") << QStringLiteral("-1")
             << QStringLiteral("-i") << absAudio;
    }
    const QString vf = QStringLiteral("fps=30,scale=%1:%2:force_original_aspect_ratio=decrease,pad=%1:%2:(ow-iw)/2:(oh-ih)/2:black,format=yuv420p").arg(w).arg(h);
    const QString totalDur = QString::number(dur * double(frames.size()), 'f', 2);
    args << QStringLiteral("-vf") << vf
         << QStringLiteral("-c:v") << QStringLiteral("libx264")
         << QStringLiteral("-movflags") << QStringLiteral("+faststart");
    if (hasMusic) {
        args << QStringLiteral("-c:a") << QStringLiteral("aac")
             << QStringLiteral("-b:a") << QStringLiteral("160k");
    }
    args << QStringLiteral("-t") << totalDur << stagingPath;

    QProcess proc;
    proc.setProcessChannelMode(QProcess::SeparateChannels);
    proc.setStandardErrorFile(QProcess::nullDevice());
    proc.start(QStringLiteral("ffmpeg"), args);
    const bool finished = proc.waitForStarted(3000) && waitProcessWithCancel(proc, 300000, cancelFlag);
    if (!finished || (cancelFlag && cancelFlag->load()) || proc.exitStatus() != QProcess::NormalExit
        || proc.exitCode() != 0 || QFileInfo(stagingPath).size() <= 0) {
        if (proc.state() != QProcess::NotRunning) {
            proc.kill();
            proc.waitForFinished(1000);
        }
        QFile::remove(stagingPath);
        return false;
    }
    if (outInfo.exists())
        QFile::setPermissions(stagingPath, outInfo.permissions());
    if (std::rename(QFile::encodeName(stagingPath).constData(), QFile::encodeName(absOut).constData()) != 0) {
        QFile::remove(stagingPath);
        return false;
    }
    return QFileInfo(absOut).size() > 0;
}
