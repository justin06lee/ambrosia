#pragma once

#include <QCoreApplication>
#include <QDir>
#include <QFileInfo>
#include <QString>
#include <QUrl>

namespace ambrosia::privacy
{
struct FolderCheck {
    bool ok = false;
    QString path;
    QString error;
};

// Resolves and validates a Spotlight Search Privacy exclusion path:
// - Expands leading "~" or "~/" against homeDir (never leaves "~" unexpanded).
// - Refuses relative paths and "~otheruser" forms.
// - Verifies the target exists and is a directory (refusing regular files and
//   non-existent paths).
inline FolderCheck resolveExcludedFolder(const QString &raw, const QString &homeDir = QDir::homePath())
{
    FolderCheck res;
    QString s = raw.trimmed();
    if (s.isEmpty()) {
        res.error = QCoreApplication::translate("Ambrosia", "Choose or enter a folder path.");
        return res;
    }
    if (s.startsWith(QLatin1String("file://")))
        s = QUrl(s).toLocalFile();
    if (s == QLatin1String("~")) {
        s = homeDir;
    } else if (s.startsWith(QLatin1String("~/"))) {
        if (homeDir.isEmpty()) {
            res.error = QCoreApplication::translate("Ambrosia", "Couldn't determine your home folder.");
            return res;
        }
        s = homeDir + s.mid(1);
    } else if (s.startsWith(QLatin1Char('~'))) {
        res.error = QCoreApplication::translate("Ambrosia", "Enter a full folder path starting with / or ~/.");
        return res;
    }
    if (!s.startsWith(QLatin1Char('/'))) {
        res.error = QCoreApplication::translate("Ambrosia", "Enter a full folder path starting with / or ~/.");
        return res;
    }
    QString cleaned = QDir::cleanPath(s);
    while (cleaned.size() > 1 && cleaned.endsWith(QLatin1Char('/')))
        cleaned.chop(1);
    const QFileInfo fi(cleaned);
    if (!fi.exists()) {
        res.error = QCoreApplication::translate("Ambrosia", "That folder doesn't exist.");
        return res;
    }
    if (!fi.isDir()) {
        res.error = QCoreApplication::translate("Ambrosia", "Only folders can be excluded from Spotlight.");
        return res;
    }
    res.ok = true;
    res.path = cleaned;
    return res;
}
}
