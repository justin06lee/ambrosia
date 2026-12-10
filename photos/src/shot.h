#pragma once

#include <QString>
#include <QVariantMap>

// What a camera wrote in a picture's file (a JPEG's EXIF, read by
// libexif): when it was taken, with what, and how it was held.
namespace Shot
{
// When the picture was taken, as milliseconds since 1970 in this place's
// time (a camera writes no zone); 0 where the file doesn't say.
qint64 taken(const QString &path);
// The camera's own words for the Info window: camera, lens, iso, focal,
// ev, aperture, shutter. Only those the file has.
QVariantMap values(const QString &path);
// Turns a JPEG a quarter by changing only the note that says how the
// camera was held (two bytes; no pixel is touched). False where the file
// has no such note, or one that also mirrors: it is turned another way.
bool turn(const QString &path, bool left);
}
