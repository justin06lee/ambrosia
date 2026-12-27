#pragma once

#include <QImage>
#include <QSize>
#include <QString>

#include <atomic>
#include <memory>

// Films among the pictures: what a file says of itself (ffprobe) and a
// still of it (ffmpeg), each by running the program: nothing of FFmpeg's
// is linked in. Without the two programs there are no films here. (They
// are played by Qt Multimedia, in the window: qml/Viewer.qml.)
namespace Video
{
// The two programs are on this machine.
bool available();
// The file is a film by its name (and films can be shown here).
bool is(const QString &path);
// The endings of films' names, lower case.
const QStringList &kinds();

struct Facts {
    int width = 0;       // as shown (turned as it plays)
    int height = 0;
    qint64 duration = 0; // ms
    qint64 taken = 0;    // ms since 1970 (0: the file doesn't say)
};
// False where it is no film after all.
bool probe(const QString &path, Facts &facts);
// A still from a second in (from its start, where it is shorter), turned
// as it plays: its shorter side `side` long; with no side, within
// `within`, or whole.
QImage frame(const QString &path, int side, const QSize &within);
// Lossless 90-degree stream metadata rotation via ffmpeg (-c copy).
bool rotate(const QString &path, bool left);
// Lossless stream-copy trim [startMs, endMs] via ffmpeg; returns output path or empty on error.
QString trim(const QString &path, qint64 startMs, qint64 endMs, bool replaceOriginal = false);
// Export a photo/video slideshow to an H.264 MP4 with optional looping background music
// (or fit-to-music per-slide duration probed via ffprobe). Honors cancelFlag between
// slides and during ffmpeg/ffprobe execution, killing the subprocess and removing staging files.
bool exportSlideshow(const QStringList &paths, const QString &outputPath, double secondsPerSlide, const QString &audioPath = {}, bool fitToMusic = false, int width = 1920, int height = 1080, const std::shared_ptr<std::atomic<bool>> &cancelFlag = nullptr);
}
