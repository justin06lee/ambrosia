#pragma once

#include <QByteArray>
#include <QList>
#include <QString>
#include <QVariantMap>

#include <utility>

// A Word document (.docx) is a zip of XML parts and pictures, and so is
// an OpenDocument text (.odt): opened and closed here (KArchive). What
// their parts say, and what goes into them, is qml/docx.mjs's and
// qml/odt.mjs's.
namespace Docx
{
// Whether these are a zip's bytes at all.
bool isZip(const QByteArray &data);
// A zip's XML parts as text, each under its path in the zip, and its
// pictures (what its media folders hold) put in a folder of their own
// under their names, where Editor::setModel finds them as it does an
// .rtfd's: `media`, empty when it has none. `kind` says which it is,
// "docx" (it has Word's list of its parts' kinds) or "odt" (it says so
// in its `mimetype`). False when it can't be read or is neither.
bool read(const QByteArray &data, QVariantMap *parts, QString *media, QString *kind);
// Writes a zip of the parts (text, under their paths) and the files
// (bytes, under theirs), whole or not at all; what went wrong, or nothing.
// A part named `mimetype` (an .odt's) goes in first and as it is, where
// a program that only looks at a file's first bytes finds it.
QString write(const QString &target, const QVariantMap &parts, const QList<std::pair<QString, QByteArray>> &files);
}
