#pragma once

#include <QString>

namespace ambrosia::files
{
// Validates a user-entered folder name for NewFolderSheet / FileOps::newFolderNamed.
// Returns an error message when invalid, or empty string when safe to create.
inline QString validateFolderName(const QString &raw)
{
    const QString name = raw.trimmed();
    if (name.isEmpty())
        return QStringLiteral("Enter a name for the new folder.");
    if (name == QLatin1String(".") || name == QLatin1String(".."))
        return QStringLiteral("That name can’t be used.");
    if (name.contains(QLatin1Char('/')) || name.contains(QChar(0)))
        return QStringLiteral("Folder names can’t contain “/”.");
    if (name.size() > 255)
        return QStringLiteral("That folder name is too long.");
    return {};
}
}
