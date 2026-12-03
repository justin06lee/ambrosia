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
void drop(const QString &path);
// Undo: the picture as it was before its last change (a few are kept).
// False when there is none to go back to.
bool undo(const QString &path);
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
