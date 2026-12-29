#include "store.h"
#include "../../kit/docmeta.h"

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJSEngine>
#include <QSaveFile>
#include <QStandardPaths>
#include <QVariantMap>

namespace
{
const QString suffix = QStringLiteral(".ics");
// A list larger than this is not one of ours.
const qint64 largest = 16 * 1024 * 1024;

// A name that stays inside the directory it is put in.
bool plain(const QString &name)
{
    return !name.isEmpty() && !name.contains(QLatin1Char('/')) && !name.contains(QLatin1Char('\\')) && !name.contains(QChar(0)) && !name.startsWith(QLatin1Char('.'));
}

QString defaultDataRoot()
{
    QString base = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (base.isEmpty())
        base = QDir::homePath() + QStringLiteral("/.local/share");
    return base + QStringLiteral("/ambrosia/reminders");
}
}

Store *Store::s_instance = nullptr;

Store::Store(const QString &root)
    : m_root(root.isEmpty() ? defaultDataRoot() : root)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    if (!QDir().mkpath(m_root))
        qWarning("Reminders: no place to keep reminders at %s", qPrintable(m_root));
    // Several changes that come together (a file written by way of
    // another) are told of once.
    m_settled.setSingleShot(true);
    m_settled.setInterval(250);
    connect(&m_settled, &QTimer::timeout, this, &Store::changed);
    // Watch both the directory (atomic renames / creations / removals)
    // and each .ics file inside it (in-place edits by external tools).
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [this] {
        watchFiles();
        m_settled.start();
    });
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, this, [this] {
        watchFiles();
        m_settled.start();
    });
    m_watcher.addPath(m_root);
    watchFiles();
}

void Store::watchFiles()
{
    if (!m_watcher.directories().contains(m_root) && QDir(m_root).exists())
        m_watcher.addPath(m_root);
    const QFileInfoList files = QDir(m_root).entryInfoList({QLatin1Char('*') + suffix}, QDir::Files | QDir::Readable, QDir::Name);
    QStringList wanted;
    wanted.reserve(files.size());
    for (const QFileInfo &info : files) {
        if (info.isFile() && !info.fileName().startsWith(QLatin1Char('.')))
            wanted.append(info.absoluteFilePath());
    }
    const QStringList current = m_watcher.files();
    for (const QString &p : current) {
        if (!wanted.contains(p))
            m_watcher.removePath(p);
    }
    for (const QString &p : wanted) {
        if (!current.contains(p))
            m_watcher.addPath(p);
    }
}

Store *Store::create(QQmlEngine *, QJSEngine *)
{
    return s_instance;
}

QString Store::file(const QString &id) const
{
    return plain(id) ? m_root + QLatin1Char('/') + id + suffix : QString();
}

QVariantList Store::read() const
{
    QVariantList lists;
    const QFileInfoList files = QDir(m_root).entryInfoList({QLatin1Char('*') + suffix}, QDir::Files | QDir::Readable, QDir::Name);
    for (const QFileInfo &info : files) {
        if (!info.isFile() || info.size() > largest || info.fileName().startsWith(QLatin1Char('.')))
            continue;
        QFile source(info.absoluteFilePath());
        if (!source.open(QIODevice::ReadOnly))
            continue;
        const QByteArray raw = source.read(largest + 1);
        if (raw.size() > largest)
            continue;
        lists.append(QVariantMap{
            {QStringLiteral("id"), info.completeBaseName()},
            {QStringLiteral("text"), QString::fromUtf8(raw)},
            {QStringLiteral("stamp"), info.lastModified().toMSecsSinceEpoch()},
        });
    }
    return lists;
}

bool Store::write(const QString &id, const QString &text)
{
    const QString rawPath = file(id);
    if (rawPath.isEmpty() || !QDir().mkpath(m_root))
        return false;
    const QString path = DocMeta::resolveSaveTarget(rawPath);
    const QFileInfo existing(path);
    if (existing.exists() && (!existing.isFile() || existing.size() > largest || !existing.isWritable()))
        return false;
    // Whole or not at all: a list is never left half written.
    QSaveFile target(path);
    if (!target.open(QIODevice::WriteOnly))
        return false;
    target.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    const QByteArray bytes = text.toUtf8();
    if (target.write(bytes) != bytes.size() || !target.flush()
        || (target.handle() >= 0 && ::fsync(target.handle()) != 0)) {
        target.cancelWriting();
        return false;
    }
    if (!target.commit())
        return false;
    DocMeta::fsyncParentDir(path);
    return true;
}

bool Store::remove(const QString &id)
{
    const QString path = file(id);
    return !path.isEmpty() && (!QFile::exists(path) || QFile::remove(path));
}

QString Store::templateFile(const QString &id) const
{
    return plain(id) ? m_root + QStringLiteral("/templates/") + id + suffix : QString();
}

QVariantList Store::readTemplates() const
{
    QVariantList lists;
    const QString dir = m_root + QStringLiteral("/templates");
    const QFileInfoList files = QDir(dir).entryInfoList({QLatin1Char('*') + suffix}, QDir::Files | QDir::Readable, QDir::Name);
    for (const QFileInfo &info : files) {
        if (!info.isFile() || info.size() > largest || info.fileName().startsWith(QLatin1Char('.')))
            continue;
        QFile source(info.absoluteFilePath());
        if (!source.open(QIODevice::ReadOnly))
            continue;
        const QByteArray raw = source.read(largest + 1);
        if (raw.size() > largest)
            continue;
        lists.append(QVariantMap{
            {QStringLiteral("id"), info.completeBaseName()},
            {QStringLiteral("text"), QString::fromUtf8(raw)},
            {QStringLiteral("stamp"), info.lastModified().toMSecsSinceEpoch()},
        });
    }
    return lists;
}

bool Store::writeTemplate(const QString &id, const QString &text)
{
    const QString rawPath = templateFile(id);
    if (rawPath.isEmpty() || !QDir().mkpath(m_root + QStringLiteral("/templates")))
        return false;
    const QString path = DocMeta::resolveSaveTarget(rawPath);
    if (DocMeta::isLocked(path))
        return false;
    QSaveFile target(path);
    if (!target.open(QIODevice::WriteOnly))
        return false;
    target.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    const QByteArray bytes = text.toUtf8();
    if (target.write(bytes) != bytes.size() || !target.flush()
        || (target.handle() >= 0 && ::fsync(target.handle()) != 0)) {
        target.cancelWriting();
        return false;
    }
    if (!target.commit())
        return false;
    DocMeta::fsyncParentDir(path);
    return true;
}

bool Store::removeTemplate(const QString &id)
{
    const QString path = templateFile(id);
    return !path.isEmpty() && (!QFile::exists(path) || QFile::remove(path));
}
