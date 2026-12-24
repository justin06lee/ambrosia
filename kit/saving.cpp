#include "saving.h"

#include "shadow.h"

#include <KWindowShadow>

#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QGuiApplication>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStandardPaths>
#include <QTimer>
#include <QWindow>

#include <cerrno>
#include <sys/xattr.h>

namespace {

bool writeTagsXattr(const QString &path, const QStringList &tags)
{
    if (!QFileInfo::exists(path))
        return false;
    const QByteArray encoded = QFile::encodeName(path);
    if (tags.isEmpty()) {
#ifdef Q_OS_MAC
        const int rc = removexattr(encoded.constData(), "user.xdg.tags", XATTR_NOFOLLOW);
        return rc == 0 || errno == ENOATTR;
#else
        const int rc = lremovexattr(encoded.constData(), "user.xdg.tags");
        return rc == 0 || errno == ENODATA;
#endif
    }
    const QByteArray value = tags.join(QLatin1Char(',')).toUtf8();
#ifdef Q_OS_MAC
    return setxattr(encoded.constData(), "user.xdg.tags", value.constData(), size_t(value.size()), 0, XATTR_NOFOLLOW) == 0;
#else
    return lsetxattr(encoded.constData(), "user.xdg.tags", value.constData(), size_t(value.size()), 0) == 0;
#endif
}

}

Places::Places(QObject *parent)
    : QObject(parent)
{
}

QVariantList Places::list() const
{
    QVariantList places;
    QStringList seen;
    for (const auto where : {QStandardPaths::DesktopLocation, QStandardPaths::DocumentsLocation, QStandardPaths::DownloadLocation, QStandardPaths::HomeLocation}) {
        const QString path = QStandardPaths::writableLocation(where);
        if (path.isEmpty() || seen.contains(path) || !QFileInfo(path).isDir())
            continue;
        seen << path;
        places << QVariantMap{{QStringLiteral("name"), name(path)}, {QStringLiteral("path"), path}};
    }
    return places;
}

QString Places::documents() const
{
    const QString path = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    return QFileInfo(path).isDir() ? path : QDir::homePath();
}

QString Places::desktop() const
{
    const QString path = QStandardPaths::writableLocation(QStandardPaths::DesktopLocation);
    return QFileInfo(path).isDir() ? path : QString();
}

QString Places::downloads() const
{
    const QString path = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation);
    return QFileInfo(path).isDir() ? path : QString();
}

QString Places::home() const
{
    return QDir::homePath();
}

QString Places::name(const QString &folder) const
{
    const QString clean = QDir::cleanPath(folder);
    if (clean == QLatin1String("/"))
        return QStringLiteral("Computer");
    return QFileInfo(clean).fileName();
}

bool Places::exists(const QString &path) const
{
    return QFileInfo::exists(path);
}

bool Places::isFolder(const QString &path) const
{
    return QFileInfo(path).isDir();
}

QUrl Places::url(const QString &path) const
{
    return QUrl::fromLocalFile(path);
}

void Places::browse(int id, const QString &folder, const QString &name, const QString &filter)
{
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Save"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::AnyFile);
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    if (!filter.isEmpty())
        dialog->setNameFilter(filter);
    if (!folder.isEmpty())
        dialog->setDirectory(folder);
    dialog->selectFile(name);
    connect(dialog, &QFileDialog::finished, this, [this, dialog, id](int result) {
        const QList<QUrl> urls = result == QDialog::Accepted ? dialog->selectedUrls() : QList<QUrl>();
        Q_EMIT browsed(id, !urls.isEmpty() && urls.constFirst().isLocalFile() ? urls.constFirst().toLocalFile() : QString());
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

void Places::shade(QQuickWindow *window, int radius)
{
    if (!window || QGuiApplication::platformName() == QLatin1String("offscreen"))
        return;
    KWindowShadow *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("Save panel: KWin took no shadow for the window");
}

QVariantList Places::knownTags() const
{
    QVariantList out;
    QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        cfg = QDir::homePath() + QStringLiteral("/.config");
    const QString store = cfg + QStringLiteral("/ambrosia/files/tags.json");
    QFile f(store);
    if (QFileInfo(store).isFile() && f.open(QIODevice::ReadOnly) && f.size() <= (4 << 20)) {
        QJsonParseError err;
        const QJsonDocument doc = QJsonDocument::fromJson(f.read(4 << 20), &err);
        const QJsonArray arr = (err.error == QJsonParseError::NoError)
            ? (doc.isArray() ? doc.array() : doc.object().value(QStringLiteral("tags")).toArray())
            : QJsonArray{};
        for (const QJsonValue &v : arr) {
            const QJsonObject o = v.toObject();
            if (o.value(QStringLiteral("hidden")).toBool())
                continue;
            const QString n = o.value(QStringLiteral("name")).toString().trimmed();
            if (!n.isEmpty()) {
                out.append(QVariantMap{
                    {QStringLiteral("name"), n},
                    {QStringLiteral("color"), o.value(QStringLiteral("color")).toString(QStringLiteral("none"))},
                });
            }
        }
    }
    if (out.isEmpty()) {
        const std::pair<const char *, const char *> defaults[] = {
            {"Red", "red"}, {"Orange", "orange"}, {"Yellow", "yellow"},
            {"Green", "green"}, {"Blue", "blue"}, {"Purple", "purple"}, {"Gray", "gray"},
        };
        for (const auto &[n, c] : defaults) {
            out.append(QVariantMap{
                {QStringLiteral("name"), QLatin1String(n)},
                {QStringLiteral("color"), QLatin1String(c)},
            });
        }
    }
    return out;
}

void Places::applyTags(const QString &path, const QStringList &tags)
{
    QStringList clean;
    for (const QString &raw : tags) {
        const QString t = raw.trimmed();
        if (!t.isEmpty() && !clean.contains(t))
            clean.append(t);
    }
    if (path.isEmpty())
        return;
    if (writeTagsXattr(path, clean))
        return;
    // Retry shortly for asynchronous writers (e.g. Preview export).
    QTimer::singleShot(350, this, [path, clean] {
        if (!writeTagsXattr(path, clean)) {
            if (auto *app = QGuiApplication::instance()) {
                QTimer::singleShot(1200, app, [path, clean] {
                    writeTagsXattr(path, clean);
                });
            }
        }
    });
}
