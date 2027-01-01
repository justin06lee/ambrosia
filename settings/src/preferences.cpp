#include "preferences.h"
#include "privacy_path.h"
#include "../../kit/highlight.h"

#include <KConfigGroup>
#include <KSharedConfig>
#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QProcess>
#include <QFileDialog>
#include <QFileInfo>
#include <QGuiApplication>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonParseError>
#include <QSaveFile>
#include <QStandardPaths>
#include <QWindow>
#include <algorithm>
#include <cmath>

namespace
{
KConfigGroup desktop()
{
    static KSharedConfigPtr config = KSharedConfig::openConfig(QStringLiteral("kdeglobals"), KConfig::NoGlobals);
    config->reparseConfiguration();
    return config->group(QStringLiteral("KDE"));
}

bool hasTouchpad()
{
    const QDir inputDir(QStringLiteral("/sys/class/input"));
    const QStringList events = inputDir.entryList({QStringLiteral("event*")}, QDir::Dirs | QDir::NoDotAndDotDot);
    for (const QString &ev : events) {
        QFile f(inputDir.filePath(ev + QStringLiteral("/device/name")));
        if (!f.open(QIODevice::ReadOnly))
            continue;
        const QString name = QString::fromUtf8(f.read(4096)).trimmed().toLower();
        if (name.contains(QLatin1String("touchpad")) || name.contains(QLatin1String("trackpad")))
            return true;
    }
    return false;
}

// How many added pictures are offered again.
constexpr int recentPictures = 11;

// Over the window it was asked from, and gone when it closes.
void present(QDialog *dialog)
{
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->winId();
    if (QWindow *parent = QGuiApplication::focusWindow(); parent && dialog->windowHandle())
        dialog->windowHandle()->setTransientParent(parent);
    dialog->open();
}

QString settingsJsonPath()
{
    const QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    return (cfg.isEmpty() ? QDir::homePath() + QStringLiteral("/.config") : cfg) + QStringLiteral("/ambrosia/settings.json");
}

void writeLastGoodCopy(const QString &path, const QByteArray &payload)
{
    if (payload.isEmpty())
        return;
    const QString lgPath = path + QStringLiteral(".last-good");
    const QFileInfo lgInfo(lgPath);
    if (lgInfo.isSymLink())
        return;
    if (lgInfo.exists() && lgInfo.size() == payload.size()) {
        QFile existing(lgPath);
        if (existing.open(QIODevice::ReadOnly) && existing.read(payload.size() + 1) == payload)
            return;
    }
    QSaveFile lg(lgPath);
    if (!lg.open(QIODevice::WriteOnly))
        return;
    lg.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (lg.write(payload) != payload.size()) {
        lg.cancelWriting();
        return;
    }
    lg.commit();
}

bool quarantineCorruptFile(const QString &path, QString *outBackupName, QJsonObject *outRestored, bool *outFromLastGood)
{
    const QFileInfo fi(path);
    if (!fi.exists() || !fi.isFile() || fi.isSymLink())
        return false;
    // Refuse to move a file we cannot read (e.g. chmod 000).
    {
        QFile probe(path);
        if (!probe.open(QIODevice::ReadOnly))
            return false;
    }
    const QDir dir = fi.dir();
    const QString stamp = QDateTime::currentDateTime().toString(QStringLiteral("yyyyMMdd-HHmmss"));
    QString bakName = QStringLiteral("settings.json.corrupt-%1").arg(stamp);
    QString bakPath = dir.filePath(bakName);
    for (int n = 1; QFileInfo::exists(bakPath) && n < 1000; ++n) {
        bakName = QStringLiteral("settings.json.corrupt-%1-%2").arg(stamp).arg(n);
        bakPath = dir.filePath(bakName);
    }
    if (!QFile::rename(path, bakPath))
        return false;

    bool fromLastGood = false;
    QJsonObject restored;
    const QString lgPath = path + QStringLiteral(".last-good");
    const QFileInfo lgFi(lgPath);
    constexpr qint64 kMaxBytes = 1 << 20;
    if (lgFi.exists() && lgFi.isFile() && !lgFi.isSymLink() && lgFi.size() > 0 && lgFi.size() <= kMaxBytes) {
        QFile lg(lgPath);
        if (lg.open(QIODevice::ReadOnly)) {
            QJsonParseError err{};
            const QJsonDocument doc = QJsonDocument::fromJson(lg.read(kMaxBytes + 1), &err);
            if (err.error == QJsonParseError::NoError && doc.isObject()) {
                restored = doc.object();
                fromLastGood = true;
            }
        }
    }
    if (!fromLastGood)
        restored.insert(QStringLiteral("welcome"), false);
    if (outBackupName)
        *outBackupName = bakName;
    if (outRestored)
        *outRestored = restored;
    if (outFromLastGood)
        *outFromLastGood = fromLastGood;
    return true;
}

void notifySettingsRecovery(const QString &bakName, bool fromLastGood)
{
    if (qEnvironmentVariableIntValue("AMBROSIA_NO_NOTIFY") == 1)
        return;
    const QString title = fromLastGood
        ? QCoreApplication::translate("Ambrosia", "Settings Restored")
        : QCoreApplication::translate("Ambrosia", "Settings Reset to Defaults");
    const QString body = fromLastGood
        ? QCoreApplication::translate("Ambrosia", "Your settings file was damaged and moved aside as %1. Your previous settings were restored and changes will continue to save.").arg(bakName)
        : QCoreApplication::translate("Ambrosia", "Your settings file was damaged and moved aside as %1. Default settings are now in use and changes will continue to save.").arg(bakName);
    QProcess::startDetached(QStringLiteral("notify-send"), {QStringLiteral("-a"), QCoreApplication::translate("Ambrosia", "System Settings"), title, body});
}
}

Preferences::Preferences(QObject *parent)
    : QObject(parent)
    , m_path(settingsJsonPath())
{
    QDir().mkpath(QFileInfo(m_path).path());
    // A write replaces the file, so its folder is watched too.
    m_watcher.addPath(QFileInfo(m_path).path());
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, &Preferences::read);
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, this, &Preferences::read);
    read();
}

void Preferences::read()
{
    const QFileInfo fi(m_path);
    if (!fi.exists()) {
        m_corrupt = false;
        return;
    }
    if (!fi.isFile() || fi.isSymLink()) {
        m_corrupt = true;
        return;
    }
    if (!m_watcher.files().contains(m_path))
        m_watcher.addPath(m_path);
    constexpr qint64 kMaxBytes = 1 << 20;
    bool damaged = fi.size() > kMaxBytes;
    QByteArray raw;
    if (!damaged) {
        QFile file(m_path);
        if (!file.open(QIODevice::ReadOnly)) {
            m_corrupt = true;
            return;
        }
        raw = file.read(kMaxBytes + 1);
        if (raw.size() > kMaxBytes)
            damaged = true;
    }
    if (!damaged && raw == m_lastBytes && !m_settings.isEmpty()) {
        m_corrupt = false;
        return;
    }
    QJsonParseError err{};
    QJsonDocument doc;
    if (!damaged) {
        doc = QJsonDocument::fromJson(raw, &err);
        if (err.error != QJsonParseError::NoError || !doc.isObject())
            damaged = true;
    }
    if (damaged) {
        QString bakName;
        QJsonObject restored;
        bool fromLastGood = false;
        if (!quarantineCorruptFile(m_path, &bakName, &restored, &fromLastGood)) {
            m_corrupt = true;
            return;
        }
        m_corrupt = false;
        m_settings = restored;
        m_committedSettings = restored;
        const QByteArray payload = QJsonDocument(m_settings).toJson();
        QSaveFile out(m_path);
        if (out.open(QIODevice::WriteOnly)) {
            out.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
            if (out.write(payload) == payload.size() && out.commit()) {
                m_lastBytes = payload;
                writeLastGoodCopy(m_path, payload);
            } else {
                out.cancelWriting();
            }
        }
        notifySettingsRecovery(bakName, fromLastGood);
        Q_EMIT changed();
        return;
    }
    m_corrupt = false;
    m_lastBytes = raw;
    writeLastGoodCopy(m_path, raw);
    const QJsonObject settings = doc.object();
    if (settings.isEmpty() || settings == m_settings) {
        if (!settings.isEmpty())
            m_committedSettings = settings;
        return;
    }
    m_settings = settings;
    m_committedSettings = settings;
    Q_EMIT changed();
}

bool Preferences::write()
{
    if (m_corrupt) {
        m_settings = m_committedSettings;
        Q_EMIT saveError(tr("Couldn’t save settings: your settings file couldn’t be read or moved and was left unchanged."));
        Q_EMIT changed();
        return false;
    }
    QDir().mkpath(QFileInfo(m_path).absolutePath());
    QSaveFile file(m_path);
    const QByteArray payload = QJsonDocument(m_settings).toJson();
    bool ok = false;
    QString err;
    if (!file.open(QIODevice::WriteOnly)) {
        err = file.errorString();
        qWarning("Settings: couldn't write %s", qPrintable(m_path));
    } else {
        file.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
        if (file.write(payload) != payload.size()) {
            err = file.errorString();
            file.cancelWriting();
            qWarning("Settings: couldn't write %s", qPrintable(m_path));
        } else if (!file.commit()) {
            err = file.errorString();
            qWarning("Settings: couldn't write %s", qPrintable(m_path));
        } else {
            ok = true;
        }
    }
    if (ok) {
        m_committedSettings = m_settings;
        m_lastBytes = payload;
        writeLastGoodCopy(m_path, payload);
    } else {
        m_settings = m_committedSettings;
        Q_EMIT saveError(tr("Couldn’t save settings (%1). Check disk space and permissions.").arg(err));
    }
    Q_EMIT changed();
    return ok;
}

QString Preferences::appearance() const
{
    return m_settings.value(QStringLiteral("appearance")).toString(
        m_settings.value(QStringLiteral("dark")).toBool() ? QStringLiteral("dark") : QStringLiteral("light"));
}

void Preferences::setAppearance(const QString &appearance)
{
    read();
    m_settings.insert(QStringLiteral("appearance"), appearance);
    // Auto's light or dark is the shell's to say.
    if (appearance != QLatin1String("auto"))
        m_settings.insert(QStringLiteral("dark"), appearance == QLatin1String("dark"));
    write();
}

QString Preferences::accent() const
{
    return m_settings.value(QStringLiteral("accent")).toString(QStringLiteral("blue"));
}

void Preferences::setAccent(const QString &accent)
{
    read();
    m_settings.insert(QStringLiteral("accent"), accent);
    write();
}

bool Preferences::jumpToClick() const
{
    return !desktop().readEntry("ScrollbarLeftClickNavigatesByPage", true);
}

void Preferences::setJumpToClick(bool on)
{
    KConfigGroup group = desktop();
    group.writeEntry("ScrollbarLeftClickNavigatesByPage", !on, KConfig::Notify);
    group.sync();
    QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/gtk-appearance"), {QStringLiteral("sync")});
    Q_EMIT changed();
}

QString Preferences::scrollBarVisibility() const
{
    const QString v = m_settings.value(QStringLiteral("scrollBarVisibility")).toString(QStringLiteral("auto"));
    return (v == QLatin1String("whenScrolling") || v == QLatin1String("always")) ? v : QStringLiteral("auto");
}

void Preferences::setScrollBarVisibility(const QString &mode)
{
    const QString clean = (mode == QLatin1String("whenScrolling") || mode == QLatin1String("always"))
        ? mode
        : QStringLiteral("auto");
    read();
    m_settings.insert(QStringLiteral("scrollBarVisibility"), clean);
    if (!write())
        return;
    const bool transient = clean == QLatin1String("whenScrolling")
        || (clean == QLatin1String("auto") && hasTouchpad());
    KConfigGroup group = desktop();
    group.writeEntry("ScrollBarTransient", transient, KConfig::Notify);
    group.sync();
    QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/gtk-appearance"), {QStringLiteral("sync")});
}

QString Preferences::wallpaper() const
{
    const QString wallpaper = m_settings.value(QStringLiteral("wallpaper")).toString(QStringLiteral("nectar"));
    return wallpaper.startsWith(QLatin1Char('/')) && !QFile::exists(wallpaper) ? QStringLiteral("nectar") : wallpaper;
}

void Preferences::setWallpaper(const QString &wallpaper)
{
    read();
    m_settings.insert(QStringLiteral("wallpaper"), wallpaper);
    m_settings.insert(QStringLiteral("wallpaperTintColor"), kitWallpaperColorFor(wallpaper, true, wallpaperFolder()));
    write();
}

QString Preferences::wallpaperColor() const
{
    return kitWallpaperColorFor(wallpaper(), true, wallpaperFolder());
}

QString Preferences::wallpaperColorFor(const QString &spec, bool dark) const
{
    return kitWallpaperColorFor(spec, dark, wallpaperFolder());
}

QString Preferences::wallpaperFit() const
{
    return m_settings.value(QStringLiteral("wallpaperFit")).toString(QStringLiteral("fill"));
}

void Preferences::setWallpaperFit(const QString &fit)
{
    read();
    m_settings.insert(QStringLiteral("wallpaperFit"), fit);
    write();
}

QStringList Preferences::wallpaperRecent() const
{
    QStringList recent;
    const QJsonArray saved = m_settings.value(QStringLiteral("wallpaperRecent")).toArray();
    for (const QJsonValue &path : saved) {
        if (QFile::exists(path.toString()))
            recent.append(path.toString());
    }
    return recent;
}

QString Preferences::wallpaperFolder() const
{
    const QString folder = qEnvironmentVariable("AMBROSIA_WALLPAPERS");
    return folder.isEmpty() ? QStringLiteral("/usr/share/ambrosia/wallpapers") : folder;
}

QUrl Preferences::pictureUrl(const QString &path) const
{
    return QUrl::fromLocalFile(path);
}

void Preferences::addWallpaperPicture()
{
    auto *dialog = new QFileDialog(nullptr, tr("Add Photo"),
                                   QStandardPaths::writableLocation(QStandardPaths::PicturesLocation),
                                   tr("Pictures (*.png *.jpg *.jpeg *.webp *.avif *.heic *.bmp *.tif *.tiff)"));
    dialog->setFileMode(QFileDialog::ExistingFile);
    connect(dialog, &QFileDialog::fileSelected, this, [this](const QString &path) {
        read();
        QJsonArray recent{path};
        const QJsonArray saved = m_settings.value(QStringLiteral("wallpaperRecent")).toArray();
        for (const QJsonValue &other : saved) {
            if (other.toString() != path && recent.size() < recentPictures)
                recent.append(other);
        }
        m_settings.insert(QStringLiteral("wallpaperRecent"), recent);
        m_settings.insert(QStringLiteral("wallpaper"), path);
        m_settings.insert(QStringLiteral("wallpaperTintColor"), kitWallpaperColorFor(path, true, wallpaperFolder()));
        write();
    });
    present(dialog);
}

QVariantMap Preferences::validatePrivacyFolder(const QString &raw) const
{
    const auto res = ambrosia::privacy::resolveExcludedFolder(raw, QDir::homePath());
    return {
        {QStringLiteral("ok"), res.ok},
        {QStringLiteral("path"), res.path},
        {QStringLiteral("error"), res.error},
    };
}

void Preferences::pickSearchPrivacyFolder()
{
    auto *dialog = new QFileDialog(nullptr, tr("Choose Folder to Exclude"), QDir::homePath());
    dialog->setFileMode(QFileDialog::Directory);
    dialog->setOption(QFileDialog::ShowDirsOnly, true);
    connect(dialog, &QFileDialog::fileSelected, this, [this](const QString &path) {
        const auto res = ambrosia::privacy::resolveExcludedFolder(path, QDir::homePath());
        if (res.ok)
            Q_EMIT searchPrivacyFolderPicked(res.path);
    });
    present(dialog);
}

QVariantMap Preferences::all() const
{
    return m_settings.toVariantMap();
}

void Preferences::set(const QString &key, const QVariant &value)
{
    if (key.isEmpty())
        return;
    read();
    m_settings.insert(key, QJsonValue::fromVariant(value));
    write();
}

int Preferences::dockSize() const
{
    return m_settings.value(QStringLiteral("dockSize")).toInt(52);
}

void Preferences::setDockSize(int size)
{
    set(QStringLiteral("dockSize"), std::clamp(size, 16, 128));
}

qreal Preferences::dockMagnification() const
{
    return m_settings.value(QStringLiteral("dockMagnification")).toDouble(0);
}

void Preferences::setDockMagnification(qreal amount)
{
    if (!std::isfinite(amount))
        return;
    set(QStringLiteral("dockMagnification"), std::clamp(amount, 0.0, 1.0));
}

QString Preferences::dockPosition() const
{
    return m_settings.value(QStringLiteral("dockPosition")).toString(QStringLiteral("bottom"));
}

void Preferences::setDockPosition(const QString &position)
{
    set(QStringLiteral("dockPosition"), position);
}

bool Preferences::dockAutohide() const
{
    return m_settings.value(QStringLiteral("dockAutohide")).toBool(false);
}

void Preferences::setDockAutohide(bool on)
{
    set(QStringLiteral("dockAutohide"), on);
}

bool Preferences::dockBounce() const
{
    return m_settings.value(QStringLiteral("dockBounce")).toBool(true);
}

void Preferences::setDockBounce(bool on)
{
    set(QStringLiteral("dockBounce"), on);
}

bool Preferences::dockIndicators() const
{
    return m_settings.value(QStringLiteral("dockIndicators")).toBool(true);
}

void Preferences::setDockIndicators(bool on)
{
    set(QStringLiteral("dockIndicators"), on);
}
