#pragma once

#include <QFileInfo>
#include <QSettings>
#include <QString>
#include <QUrl>

// Verifies that a QtCore.Settings key actually landed on disk after store.sync()
// by opening a fresh QSettings reader on the backing .conf file. Returns false if
// the file is missing, unreadable, had a QSettings error, or holds a different value.
inline bool kitVerifyConfKey(const QUrl &location, const QString &category, const QString &key, const QString &expected)
{
    const QString path = location.isLocalFile() ? location.toLocalFile() : location.toString();
    if (path.isEmpty() || !QFileInfo(path).isFile())
        return false;
    QSettings check(path, QSettings::IniFormat);
    if (check.status() != QSettings::NoError)
        return false;
    const QString fullKey = category.isEmpty() ? key : (category + QLatin1Char('/') + key);
    return check.value(fullKey).toString() == expected;
}
