#pragma once

#include <QByteArray>
#include <QIcon>
#include <QImage>
#include <QQuickImageProvider>
#include <QSizeF>
#include <QString>
#include <QTextCharFormat>

// The files rich documents hold beside their text (editor.h says how one
// stands in it). Their bytes are kept here for as long as the program
// runs, each under what it is made of: the same file put in twice, or
// into two windows, is kept once.
namespace Attachments
{
// The kind of text object an attachment's character is, and what its
// format says: what it is made of (the name it is kept under here) and
// the file's name.
const int Object = QTextFormat::UserObject + 1;
enum Property {
    Id = QTextFormat::UserProperty + 1,
    Name,
};

struct Kept {
    QByteArray bytes;
    // A picture, and how large in points; else its kind's icon's name.
    bool picture = false;
    QSizeF points;
    QString icon;
};

// Takes a file's bytes in; the name they are kept under.
QString keep(const QByteArray &bytes, const QString &name);
// A file's, read; nothing when it can't be.
QString read(const QString &path);
// A picture as a PNG, under `name`.
QString keep(const QImage &image, const QString &name);
const Kept *kept(const QString &id);
// A picture read, the right way up; null for what is none.
QImage image(const QString &id);

// A kind's icon by its name, or a plain document's.
QIcon icon(const QString &name);

bool is(const QTextFormat &format);
QString idOf(const QTextFormat &format);
QString nameOf(const QTextFormat &format);
// An attachment's character format, on the text's where it goes.
QTextCharFormat format(QTextCharFormat base, const QString &id, const QString &name);
// A format without what makes it an attachment's: for what is typed
// after one.
QTextCharFormat bare(QTextCharFormat format);
}

// image://attachment/ID: an attachment as the window draws it over its
// place in the text (EditorWindow.qml): a picture, or any other file's
// icon, at the size asked for.
class AttachmentImages : public QQuickImageProvider
{
public:
    AttachmentImages();
    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override;
};
