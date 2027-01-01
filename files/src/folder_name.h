#pragma once

#include <QCoreApplication>
#include <QString>

namespace ambrosia::files
{
// Validates a user-entered folder name for NewFolderSheet / FileOps::newFolderNamed.
// Returns an error message when invalid, or empty string when safe to create.
inline QString validateFolderName(const QString &raw)
{
    const QString name = raw.trimmed();
    if (name.isEmpty())
        return QCoreApplication::translate("Ambrosia", "Enter a name for the new folder.");
    if (name == QLatin1String(".") || name == QLatin1String(".."))
        return QCoreApplication::translate("Ambrosia", "That name can’t be used.");
    if (name.contains(QLatin1Char('/')) || name.contains(QChar(0)))
        return QCoreApplication::translate("Ambrosia", "Folder names can’t contain “/”.");
    if (name.size() > 255)
        return QCoreApplication::translate("Ambrosia", "That folder name is too long.");
    return {};
}
}
