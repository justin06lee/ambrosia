#pragma once

#include <QImage>
#include <QQuickImageProvider>
#include <QString>

// Pictures changed in a window and not yet saved (cropped, resized,
// flipped), by path: kept in memory until Save writes one or its window
// lets it go. Everything that reads a picture (the view, the clipboard,
// Export, printing) reads it from here, so it gets the picture as it
// stands. Safe from any thread.
namespace Edits
{
// The picture as it stands: the changed one, else the file's, turned as
// its camera says. Null, with the reason in `why`, when it can't be read.
QImage read(const QString &path, QString *why = nullptr);
bool has(const QString &path);
void set(const QString &path, const QImage &picture);
// Remember the original image format when a file is opened/read so Save Again
// still knows what format to write if the file is later deleted on disk.
void rememberFormat(const QString &path, const QByteArray &format);
QByteArray rememberedFormat(const QString &path);
QByteArray formatForSave(const QString &path);
// Extract EXIF (with orientation reset to 1), IPTC, COM, and optionally APP2
// ICC profile segments from a JPEG on disk, and inject them after SOI/APP0.
QByteArray extractJpegMetadata(const QString &srcPath, bool includeIcc);
QByteArray injectJpegMetadata(const QByteArray &dst, const QByteArray &preserved);
// Save an edited/turned picture (tries lossless JPEG turn when unedited, then
// re-encodes). Refuses locked target files up front with a plain message
// without falling through between paths.
bool savePicture(const QString &path, int quarterTurns, QString *why = nullptr);
// Losslessly turn an unedited JPEG via jpegtran -perfect: resolves symlinks
// to their target so the link is preserved, fsyncs the staged output before
// rename, and fsyncs the target's parent directory after rename.
bool losslessTurnJpeg(const QString &path, int quarterTurns);
// Write an edited/turned picture atomically to `path`, using `formatForSave`
// when the original file was deleted on disk and deciding JPEG ICC preservation
// from the actual picture written. Fails plainly if `!has(path)` and the file
// on disk is gone.
bool writePicture(const QString &path, int quarterTurns, QString *why = nullptr);
// Fully decode `path` from disk (rejecting truncated/corrupt files that only
// pass header checks) before dropping in-memory edits. If `forceDrop` is true
// (window close discard), drops edits unconditionally.
bool revertFromDisk(const QString &path, bool forceDrop = false);
// Replace the active image without pushing a new undo step (for live slider previews).
void previewReplace(const QString &path, const QImage &picture);
// Snapshot or restore the clean base image for a live adjustment session.
QImage readBase(const QString &path, bool resetBase = false);
void keepBase(const QString &path, const QImage &base);
void drop(const QString &path);
// Undo & Redo: the picture as it was before/after its last change (up to 20 kept).
// False when there is none to go back or forward to.
bool undo(const QString &path);
bool redo(const QString &path);
// The file itself was written anew (Save).
void touch(const QString &path);
// How many times the picture has changed here: 0 until it first does.
int revision(const QString &path);
// The URL an Image shows it by: the file's own until it changes, then
// one of the provider's below that names the revision, so each change is
// read anew.
QUrl shownAs(const QString &path);
}

// image://edit/<revision>/<the path, base64>: a picture from Edits, no
// larger than asked.
class EditProvider : public QQuickImageProvider
{
public:
    EditProvider();
    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override;
};
