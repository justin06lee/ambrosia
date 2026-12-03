#pragma once

#include <QDateTime>
#include <QString>
#include <QVariantList>

// What the inspector says of a file (Tools ▸ Show Inspector), in a Mac's
// words. Rows are [label, value] pairs; an empty row is a rule between
// groups of them.
namespace Info
{
// "102 KB", as a Mac counts (a thousand bytes to the KB).
QString bytes(qint64 count);
// "December 3, 2026 at 4:34 PM"; "-" for no date.
QString date(const QDateTime &when);
// File name, Document type, File size.
QVariantList file(const QString &path);
// General Info for a picture: the file's rows and dates, a rule, then
// its size in pixels, pixels to the inch, color model and color profile,
// read from the picture as it stands (edits.h).
QVariantList picture(const QString &path);
// More Info for a picture: groups, [{title, rows}]. General (what the
// picture is made of), then what its camera or maker wrote in it, as
// libexif reads a JPEG's: Exif, GPS, TIFF. Only the groups it has.
QVariantList pictureMore(const QString &path);
}
