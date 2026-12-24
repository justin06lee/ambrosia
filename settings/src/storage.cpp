#include "storage.h"
#include "dryrun.h"

#include <KConfigGroup>
#include <KSharedConfig>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QSet>
#include <QStandardPaths>
#include <QStorageInfo>
#include <QUrl>
#include <QVariantMap>
#include <algorithm>

using namespace Qt::StringLiterals;

namespace
{
QString bytesText(qint64 bytes)
{
    if (bytes >= 1000000000000LL)
        return QStringLiteral("%1 TB").arg(bytes / 1e12, 0, 'f', 2);
    if (bytes >= 1000000000LL)
        return QStringLiteral("%1 GB").arg(bytes / 1e9, 0, 'f', 2);
    if (bytes >= 1000000LL)
        return QStringLiteral("%1 MB").arg(bytes / 1e6, 0, 'f', 1);
    if (bytes >= 1000LL)
        return QStringLiteral("%1 KB").arg(qRound(bytes / 1e3));
    const qint64 clamped = std::max<qint64>(0, bytes);
    return clamped == 1 ? QStringLiteral("1 byte") : QStringLiteral("%1 bytes").arg(clamped);
}

struct Category {
    const char *name;
    QStringList paths;
};

QString trashRoot()
{
    QString data = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (data.isEmpty())
        data = QDir::homePath() + u"/.local/share"_s;
    return QDir::cleanPath(data + u"/Trash"_s);
}

QList<Category> categoriesToScan()
{
    const QString home = QDir::homePath();
    return {
        {QT_TR_NOOP("Applications"), {u"/usr"_s, u"/opt"_s}},
        {QT_TR_NOOP("Documents"), {home + u"/Desktop"_s, home + u"/Documents"_s, home + u"/Downloads"_s,
                                   home + u"/Pictures"_s, home + u"/Music"_s, home + u"/Videos"_s}},
        {QT_TR_NOOP("Trash"), {trashRoot()}},
    };
}

KConfigGroup trashSettings()
{
    return KSharedConfig::openConfig(u"ktrashrc"_s)->group(trashRoot());
}
}

Storage::Storage(QObject *parent)
    : QObject(parent)
{
    connect(&m_du, &QProcess::finished, this, [this](int, QProcess::ExitStatus status) {
        if (status != QProcess::NormalExit || m_scanning < 0 || m_scanning >= m_sizes.size())
            return;
        // du's last line is the total, whatever it couldn't read (bounded read).
        const QList<QByteArray> lines = m_du.read(1 << 20).trimmed().split('\n');
        m_sizes[m_scanning] = lines.isEmpty() ? 0 : lines.last().split('\t').first().toLongLong();
        Q_EMIT changed();
        next();
    });
    connect(&m_du, &QProcess::errorOccurred, this, [this](QProcess::ProcessError err) {
        if (err != QProcess::FailedToStart || m_scanning < 0 || m_scanning >= m_sizes.size())
            return;
        m_sizes[m_scanning] = 0;
        Q_EMIT changed();
        next();
    });
    connect(&m_detailDu, &QProcess::errorOccurred, this, [this](QProcess::ProcessError err) {
        if (err != QProcess::FailedToStart)
            return;
        m_details.clear();
        m_detailsLoading = false;
        Q_EMIT detailsChanged();
    });
    connect(&m_detailDu, &QProcess::finished, this, [this](int, QProcess::ExitStatus) {
        struct Entry {
            QString name;
            QString path;
            qint64 bytes;
        };
        QList<Entry> rows;
        const QString home = QDir::homePath();
        const QList<QByteArray> lines = m_detailDu.read(8 << 20).trimmed().split('\n');
        QSet<QString> roots;
        for (const Category &c : categoriesToScan()) {
            if (tr(c.name) == m_detailCategory) {
                for (const QString &p : c.paths)
                    roots.insert(QDir::cleanPath(p));
            }
        }
        roots.insert(trashRoot() + u"/files"_s);
        for (const QByteArray &rawLine : lines) {
            const int tab = rawLine.indexOf('\t');
            if (tab <= 0)
                continue;
            const qint64 bytes = rawLine.left(tab).toLongLong();
            const QString path = QDir::cleanPath(QString::fromLocal8Bit(rawLine.mid(tab + 1)));
            if (bytes <= 0 || path.isEmpty() || roots.contains(path))
                continue;
            QString label = QFileInfo(path).fileName();
            if (label.isEmpty())
                label = path;
            rows.append({label, path, bytes});
        }
        std::sort(rows.begin(), rows.end(), [](const Entry &a, const Entry &b) { return a.bytes > b.bytes; });
        QVariantList out;
        const int cap = std::min<int>(rows.size(), 18);
        for (int i = 0; i < cap; ++i) {
            QString display = rows[i].path;
            if (display.startsWith(home + u"/"_s))
                display = u"~"_s + display.mid(home.size());
            out.append(QVariantMap{
                {u"name"_s, rows[i].name},
                {u"path"_s, rows[i].path},
                {u"displayPath"_s, display},
                {u"bytes"_s, qreal(rows[i].bytes)},
                {u"text"_s, bytesText(rows[i].bytes)},
            });
        }
        m_details = out;
        m_detailsLoading = false;
        Q_EMIT detailsChanged();
    });
}

void Storage::start()
{
    stop();
    m_sizes = QList<qint64>(categoriesToScan().size(), -1);
    m_scanning = -1;
    Q_EMIT changed();
    next();
}

void Storage::stop()
{
    m_scanning = -1;
    if (m_du.state() != QProcess::NotRunning) {
        m_du.kill();
        m_du.waitForFinished(1000);
    }
    if (m_detailDu.state() != QProcess::NotRunning) {
        m_detailDu.kill();
        m_detailDu.waitForFinished(500);
    }
}

void Storage::loadCategory(const QString &name)
{
    if (m_detailDu.state() != QProcess::NotRunning) {
        m_detailDu.kill();
        m_detailDu.waitForFinished(500);
    }
    m_detailCategory = name;
    m_details.clear();
    QStringList paths;
    if (name == tr("Trash")) {
        const QString trashFiles = trashRoot() + u"/files"_s;
        if (QFileInfo::exists(trashFiles))
            paths << trashFiles;
    } else if (name == tr("System Data")) {
        for (const QString &p : {u"/var"_s, QStandardPaths::writableLocation(QStandardPaths::CacheLocation),
                                 QDir::homePath() + u"/.cache"_s, QDir::homePath() + u"/.local/share"_s}) {
            if (QFileInfo::exists(p) && !paths.contains(p))
                paths << p;
        }
    } else {
        for (const Category &c : categoriesToScan()) {
            if (tr(c.name) == name) {
                for (const QString &p : c.paths) {
                    if (QFileInfo::exists(p))
                        paths << p;
                }
                break;
            }
        }
    }
    if (paths.isEmpty()) {
        m_detailsLoading = false;
        Q_EMIT detailsChanged();
        return;
    }
    m_detailsLoading = true;
    Q_EMIT detailsChanged();
    if (!QStandardPaths::findExecutable(u"ionice"_s).isEmpty())
        m_detailDu.start(u"ionice"_s, QStringList{u"-c3"_s, u"nice"_s, u"-n19"_s, u"du"_s, u"-xbd"_s, u"1"_s, u"--"_s} + paths);
    else
        m_detailDu.start(u"du"_s, QStringList{u"-xbd"_s, u"1"_s, u"--"_s} + paths);
}

void Storage::revealInFiles(const QString &path) const
{
    if (path.isEmpty() || dryRun("reveal path in Files"))
        return;
    const QFileInfo fi(path);
    if (fi.isDir()) {
        QProcess::startDetached(u"ambrosia-files"_s, {u"--"_s, fi.absoluteFilePath()});
        return;
    }
    QDBusConnection bus = QDBusConnection::sessionBus();
    if (bus.isConnected() && bus.interface() && bus.interface()->isServiceRegistered(u"org.ambrosia.files"_s)) {
        QDBusMessage call = QDBusMessage::createMethodCall(
            u"org.ambrosia.files"_s,
            u"/org/freedesktop/FileManager1"_s,
            u"org.freedesktop.FileManager1"_s,
            u"ShowItems"_s);
        call << QStringList{QUrl::fromLocalFile(fi.absoluteFilePath()).toString()} << QString();
        bus.asyncCall(call);
        return;
    }
    QProcess::startDetached(u"ambrosia-files"_s, {u"--select"_s, fi.fileName(), u"--"_s, fi.absolutePath()});
}

void Storage::trashItem(const QString &path, const QString &categoryName)
{
    if (path.isEmpty() || dryRun("move storage item to Trash"))
        return;
    // Only allow trashing canonical user home items (never home itself or Trash).
    const QString home = QDir::cleanPath(QFileInfo(QDir::homePath()).canonicalFilePath());
    const QString trashRaw = trashRoot();
    const QString trashCanon = QFileInfo(trashRaw).canonicalFilePath();
    const QString trash = trashCanon.isEmpty() ? trashRaw : QDir::cleanPath(trashCanon);
    const QString clean = QDir::cleanPath(QFileInfo(path).canonicalFilePath());
    if (home.isEmpty() || clean.isEmpty() || !clean.startsWith(home + u"/"_s))
        return;
    if (clean == trash || clean.startsWith(trash + u"/"_s))
        return;
    if (QFile::moveToTrash(clean)) {
        loadCategory(categoryName);
        start();
    }
}

void Storage::emptyTrashNow()
{
    if (dryRun("empty Trash (ktrash6 --empty)"))
        return;
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::finished, this, [this, proc] {
        proc->deleteLater();
        loadCategory(tr("Trash"));
        start();
    });
    connect(proc, &QProcess::errorOccurred, this, [proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart)
            proc->deleteLater();
    });
    proc->start(u"ktrash6"_s, {u"--empty"_s});
}

void Storage::next()
{
    const QList<Category> all = categoriesToScan();
    if (++m_scanning >= all.size()) {
        m_scanning = -1;
        return;
    }
    QStringList paths;
    for (const QString &path : all[m_scanning].paths) {
        if (QFileInfo::exists(path))
            paths.append(path);
    }
    if (paths.isEmpty()) {
        m_sizes[m_scanning] = 0;
        Q_EMIT changed();
        next();
        return;
    }
    if (!QStandardPaths::findExecutable(u"ionice"_s).isEmpty())
        m_du.start(u"ionice"_s, QStringList{u"-c3"_s, u"nice"_s, u"-n19"_s, u"du"_s, u"-xsbc"_s, u"--"_s} + paths);
    else
        m_du.start(u"du"_s, QStringList{u"-xsbc"_s, u"--"_s} + paths);
}

QString Storage::volume() const
{
    const QString name = QStorageInfo::root().name();
    return name.isEmpty() ? tr("System") : name;
}

qreal Storage::total() const
{
    return qreal(QStorageInfo::root().bytesTotal());
}

qreal Storage::used() const
{
    const QStorageInfo root = QStorageInfo::root();
    return qreal(qMax<qint64>(0, root.bytesTotal() - root.bytesAvailable()));
}

QString Storage::usedText() const
{
    const QStorageInfo root = QStorageInfo::root();
    return tr("%1 of %2 used").arg(bytesText(qMax<qint64>(0, root.bytesTotal() - root.bytesAvailable())), bytesText(qMax<qint64>(0, root.bytesTotal())));
}

QVariantList Storage::categories() const
{
    QVariantList list;
    const QList<Category> all = categoriesToScan();
    const QStorageInfo root = QStorageInfo::root();
    qint64 rest = root.bytesTotal() - root.bytesAvailable();
    bool known = !m_sizes.isEmpty();
    for (int i = 0; i < all.size(); ++i) {
        const qint64 bytes = m_sizes.value(i, -1);
        known = known && bytes >= 0;
        if (bytes > 0)
            rest -= bytes;
        list.append(QVariantMap{{u"name"_s, tr(all[i].name)}, {u"bytes"_s, qreal(bytes)}, {u"text"_s, bytes < 0 ? tr("Calculating…") : bytesText(bytes)}});
    }
    list.append(QVariantMap{{u"name"_s, tr("System Data")}, {u"bytes"_s, known ? qreal(qMax<qint64>(rest, 0)) : qreal(-1)},
                            {u"text"_s, known ? bytesText(qMax<qint64>(rest, 0)) : tr("Calculating…")}});
    return list;
}

bool Storage::emptyTrash() const
{
    return trashSettings().readEntry("UseTimeLimit", false);
}

void Storage::setEmptyTrash(bool on)
{
    if (dryRun(on ? "enable automatic Trash cleanup after 30 days (ktrashrc)" : "disable automatic Trash cleanup (ktrashrc)"))
        return;
    KConfigGroup group = trashSettings();
    group.writeEntry("UseTimeLimit", on);
    group.writeEntry("Days", 30);
    group.sync();
    Q_EMIT changed();
}
