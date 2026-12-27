#include "prefs.h"

#include "app.h"
#include "folderview.h"
#include "places.h"

#include <KConfig>
#include <KConfigGroup>

#include <QCoreApplication>
#include <QDir>
#include <QFileInfo>
#include <QJSEngine>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStandardPaths>

using namespace Qt::StringLiterals;

namespace {

// The sidebar as it is before anyone chooses: a Mac's leaves Movies, Music
// and Pictures out too.
const QStringList defaultSidebar{u"recents"_s, u"shared"_s, u"applications"_s, u"desktop"_s, u"documents"_s, u"downloads"_s,
                                 u"icloud"_s, u"cloudStorage"_s, u"home"_s, u"disks"_s, u"external"_s, u"optical"_s,
                                 u"airdrop"_s, u"bonjour"_s, u"servers"_s, u"network"_s, u"trash"_s, u"tags"_s};

// The home Trash, as KDE's trash names it in ktrashrc.
QString trashGroup()
{
    QString data = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (data.isEmpty())
        data = QDir::homePath() + u"/.local/share"_s;
    return data + u"/Trash"_s;
}

QString filesConfPath()
{
    QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        cfg = QDir::homePath() + u"/.config"_s;
    return cfg + u"/ambrosia/files.conf"_s;
}

}

Prefs *Prefs::instance()
{
    static Prefs *prefs = new Prefs;
    return prefs;
}

Prefs *Prefs::create(QQmlEngine *, QJSEngine *)
{
    QJSEngine::setObjectOwnership(instance(), QJSEngine::CppOwnership);
    return instance();
}

Prefs::Prefs(QObject *parent)
    : QObject(parent)
    , m_settings(filesConfPath(), QSettings::IniFormat)
{
    const QString conf = filesConfPath();
    FolderViewPrefs::ensureWatched(m_watcher, conf);
    refreshConfHash();
    m_recents.loadFrom(m_settings);
    connect(&m_recents.timer(), &QTimer::timeout, this, [this] { flushRecentFolders(false); });
    if (QCoreApplication *app = QCoreApplication::instance())
        connect(app, &QCoreApplication::aboutToQuit, this, [this] { flushRecentFolders(true); });
    auto reload = [this] {
        if (!FolderViewPrefs::syncIfContentsChanged(m_watcher, m_settings, m_confHash))
            return;
        applyExternalReload(false, false, false);
    };
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, this, [reload](const QString &) { reload(); });
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [reload](const QString &) { reload(); });
}

Prefs::~Prefs()
{
    flushRecentFolders(true);
}

void Prefs::flushRecentFolders(bool onQuit)
{
    bool listChanged = false;
    runCommit([this, onQuit, &listChanged](FolderViewPrefs::CommitHashSync *hs) {
        return m_recents.flush(m_settings, hs, onQuit ? 1000 : 50, &listChanged, !onQuit);
    }, /*emitsChanged=*/false, /*emitsFolderViews=*/false, /*emitsRecents=*/true);
    if (listChanged)
        Q_EMIT recentFoldersChanged();
}

void Prefs::refreshConfHash()
{
    bool ok = false;
    const QByteArray h = FolderViewPrefs::fileContentHash(m_settings.fileName(), &ok);
    if (ok)
        m_confHash = h;
}

void Prefs::applyExternalReload(bool alreadyChanged, bool alreadyFolderViews, bool alreadyRecents, bool alreadySidebar)
{
    if (!alreadyRecents && m_recents.reloadIfClean(m_settings))
        Q_EMIT recentFoldersChanged();
    if (!alreadySidebar)
        Q_EMIT sidebarChanged();
    if (!alreadyChanged)
        Q_EMIT changed();
    if (!alreadyFolderViews)
        Q_EMIT folderViewsChanged();
}

bool Prefs::set(const QString &key, const QVariant &value)
{
    bool changedLocal = false;
    bool ext = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::commitKeyTransform(
                m_settings,
                key,
                [&](const QSettings &stage, QVariant &valueOut) -> FolderViewPrefs::TransformAction {
                    if (stage.contains(key)) {
                        const QVariant cur = stage.value(key);
                        const bool same = value.metaType().id() == QMetaType::Bool
                            ? (cur.toBool() == value.toBool())
                            : value.metaType().id() == QMetaType::QStringList
                                ? (cur.toStringList() == value.toStringList())
                                : value.metaType().id() == QMetaType::QString
                                    ? (cur.toString() == value.toString())
                                    : (cur == value);
                        if (same)
                            return FolderViewPrefs::TransformAction::NoChange;
                    }
                    changedLocal = true;
                    valueOut = value;
                    return FolderViewPrefs::TransformAction::Write;
                },
                5000,
                hs);
        }, /*emitsChanged=*/false, false, false, false, &ext)) {
        App::tell({
            {QStringLiteral("heading"), QStringLiteral("Files setting couldn’t be saved.")},
            {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
        });
        return false;
    }
    if (changedLocal && !ext)
        Q_EMIT changed();
    return true;
}

QString Prefs::newWindow() const
{
    return m_settings.value(u"newWindow"_s, u"home"_s).toString();
}

void Prefs::setNewWindow(const QString &place)
{
    set(u"newWindow"_s, place);
}

QUrl Prefs::newWindowUrl() const
{
    const QUrl url = Places::urlOf(newWindow());
    return url.isValid() ? url : Places::urlOf(u"home"_s);
}

QStringList Prefs::sidebarItems() const
{
    return m_settings.value(u"sidebarItems"_s, defaultSidebar).toStringList();
}

bool Prefs::sidebarShows(const QString &id) const
{
    return sidebarItems().contains(id);
}

void Prefs::setSidebarShows(const QString &id, bool shows)
{
    bool changedLocal = false;
    bool ext = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::setSidebarItem(m_settings, defaultSidebar, id, shows, &changedLocal, hs);
        }, false, false, false, false, &ext)) {
        App::tell({
            {QStringLiteral("heading"), QStringLiteral("Sidebar setting couldn’t be saved.")},
            {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
        });
        return;
    }
    if (changedLocal && !ext)
        Q_EMIT sidebarChanged();
}

bool Prefs::desktopHardDisks() const { return m_settings.value(u"desktopHardDisks"_s, false).toBool(); }
void Prefs::setDesktopHardDisks(bool on) { set(u"desktopHardDisks"_s, on); }
bool Prefs::desktopExternalDisks() const { return m_settings.value(u"desktopExternalDisks"_s, true).toBool(); }
void Prefs::setDesktopExternalDisks(bool on) { set(u"desktopExternalDisks"_s, on); }
bool Prefs::desktopOptical() const { return m_settings.value(u"desktopOptical"_s, true).toBool(); }
void Prefs::setDesktopOptical(bool on) { set(u"desktopOptical"_s, on); }
bool Prefs::desktopServers() const { return m_settings.value(u"desktopServers"_s, false).toBool(); }
void Prefs::setDesktopServers(bool on) { set(u"desktopServers"_s, on); }
bool Prefs::syncDesktopDocuments() const { return m_settings.value(u"syncDesktopDocuments"_s, false).toBool(); }
void Prefs::setSyncDesktopDocuments(bool on) { set(u"syncDesktopDocuments"_s, on); }
bool Prefs::openFoldersInTabs() const { return m_settings.value(u"openFoldersInTabs"_s, true).toBool(); }
void Prefs::setOpenFoldersInTabs(bool on) { set(u"openFoldersInTabs"_s, on); }
bool Prefs::suggestFileNames() const { return m_settings.value(u"suggestFileNames"_s, true).toBool(); }
void Prefs::setSuggestFileNames(bool on) { set(u"suggestFileNames"_s, on); }

bool Prefs::showAllExtensions() const { return m_settings.value(u"showAllExtensions"_s, false).toBool(); }
void Prefs::setShowAllExtensions(bool on)
{
    if (on == showAllExtensions())
        return;
    if (!set(u"showAllExtensions"_s, on))
        return;
    Q_EMIT showAllExtensionsChanged();
}

void Prefs::notifyHideExtension(const QUrl &url)
{
    Q_EMIT hideExtensionChanged(url);
}

bool Prefs::warnExtension() const
{
    return m_settings.value(u"warnExtension"_s, true).toBool();
}

void Prefs::setWarnExtension(bool on)
{
    set(u"warnExtension"_s, on);
}

bool Prefs::warnRemoveICloud() const { return m_settings.value(u"warnRemoveICloud"_s, true).toBool(); }
void Prefs::setWarnRemoveICloud(bool on) { set(u"warnRemoveICloud"_s, on); }

bool Prefs::sidebar() const
{
    return m_settings.value(u"sidebar"_s, true).toBool();
}

void Prefs::setSidebar(bool on)
{
    set(u"sidebar"_s, on);
}

bool Prefs::pathBar() const
{
    return m_settings.value(u"pathBar"_s, false).toBool();
}

void Prefs::setPathBar(bool on)
{
    set(u"pathBar"_s, on);
}

bool Prefs::tintFolders() const
{
    return m_settings.value(u"tintFolders"_s, true).toBool();
}

void Prefs::setTintFolders(bool on)
{
    set(u"tintFolders"_s, on);
}

bool Prefs::statusBar() const
{
    return m_settings.value(u"statusBar"_s, false).toBool();
}

void Prefs::setStatusBar(bool on)
{
    set(u"statusBar"_s, on);
}

bool Prefs::warnEmptyTrash() const
{
    return m_settings.value(u"warnEmptyTrash"_s, true).toBool();
}

void Prefs::setWarnEmptyTrash(bool on)
{
    set(u"warnEmptyTrash"_s, on);
}

bool Prefs::trashExpires() const
{
    const KConfig config(u"ktrashrc"_s, KConfig::SimpleConfig);
    const KConfigGroup group = config.group(trashGroup());
    return group.readEntry("UseTimeLimit", false) && group.readEntry("Days", 7) == trashDays;
}

void Prefs::setTrashExpires(bool on)
{
    if (trashExpires() == on)
        return;
    KConfig config(u"ktrashrc"_s, KConfig::SimpleConfig);
    KConfigGroup group = config.group(trashGroup());
    group.writeEntry("UseTimeLimit", on);
    if (on)
        group.writeEntry("Days", trashDays);
    config.sync();
    Q_EMIT changed();
    Q_EMIT trashExpiresChanged();
}

bool Prefs::foldersFirst() const
{
    return m_settings.value(u"foldersFirst"_s, false).toBool();
}

void Prefs::setFoldersFirst(bool on)
{
    bool changedLocal = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::commitKeyTransform(
                m_settings,
                u"foldersFirst"_s,
                [&](const QSettings &stage, QVariant &valueOut) -> FolderViewPrefs::TransformAction {
                    if (stage.value(u"foldersFirst"_s, false).toBool() == on)
                        return FolderViewPrefs::TransformAction::NoChange;
                    changedLocal = true;
                    valueOut = on;
                    return FolderViewPrefs::TransformAction::Write;
                },
                5000,
                hs);
        })) {
        App::tell({
            {QStringLiteral("heading"), QStringLiteral("Files setting couldn’t be saved.")},
            {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
        });
        return;
    }
    if (changedLocal)
        Q_EMIT foldersFirstChanged();
}

bool Prefs::foldersFirstDesktop() const { return m_settings.value(u"foldersFirstDesktop"_s, false).toBool(); }
void Prefs::setFoldersFirstDesktop(bool on) { set(u"foldersFirstDesktop"_s, on); }

QString Prefs::searchScope() const
{
    return m_settings.value(u"searchScope"_s, u"computer"_s).toString();
}

void Prefs::setSearchScope(const QString &scope)
{
    set(u"searchScope"_s, scope);
}

QString Prefs::archiveExpandInto() const
{
    return m_settings.value(u"archiveExpandInto"_s, u"same"_s).toString();
}

void Prefs::setArchiveExpandInto(const QString &where)
{
    set(u"archiveExpandInto"_s, where);
}

QString Prefs::archiveAfterExpand() const
{
    return m_settings.value(u"archiveAfterExpand"_s, u"leave"_s).toString();
}

void Prefs::setArchiveAfterExpand(const QString &action)
{
    set(u"archiveAfterExpand"_s, action);
}

bool Prefs::archiveRevealExpanded() const
{
    return m_settings.value(u"archiveRevealExpanded"_s, true).toBool();
}

void Prefs::setArchiveRevealExpanded(bool on)
{
    set(u"archiveRevealExpanded"_s, on);
}

QString Prefs::archiveDestinationDir(const QString &archivePath) const
{
    const QString where = archiveExpandInto();
    if (where == "downloads"_L1) {
        const QString dl = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation);
        if (!dl.isEmpty())
            return dl;
    }
    if (where == "desktop"_L1) {
        const QString dt = QStandardPaths::writableLocation(QStandardPaths::DesktopLocation);
        if (!dt.isEmpty())
            return dt;
    }
    const QString canon = QFileInfo(archivePath).canonicalPath();
    return canon.isEmpty() ? QFileInfo(archivePath).absolutePath() : canon;
}

QStringList Prefs::quickActionsDisabled() const
{
    return m_settings.value(u"quickActionsDisabled"_s).toStringList();
}

bool Prefs::quickActionEnabled(const QString &id) const
{
    return !quickActionsDisabled().contains(id);
}

void Prefs::setQuickActionEnabled(const QString &id, bool on)
{
    bool changedLocal = false;
    bool ext = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::setQuickActionEnabled(m_settings, id, on, &changedLocal, hs);
        }, false, false, false, false, &ext)) {
        App::tell({
            {QStringLiteral("heading"), QStringLiteral("Files setting couldn’t be saved.")},
            {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
        });
        return;
    }
    if (changedLocal && !ext)
        Q_EMIT changed();
}

QStringList Prefs::recentFolders() const
{
    return m_recents.list();
}

void Prefs::recordRecentFolder(const QUrl &url)
{
    if (m_recents.record(url))
        Q_EMIT recentFoldersChanged();
}

void Prefs::clearRecentFolders()
{
    if (m_recents.list().isEmpty() && !m_recents.isDirty())
        return;
    if (!runCommit([this](FolderViewPrefs::CommitHashSync *hs) {
            return m_recents.clear(m_settings, hs, 5000);
        }, /*emitsChanged=*/false, /*emitsFolderViews=*/false, /*emitsRecents=*/true)) {
        App::tell({
            {QStringLiteral("heading"), QStringLiteral("Recent folders couldn’t be cleared.")},
            {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
        });
        return;
    }
    Q_EMIT recentFoldersChanged();
}

QString Prefs::recentFolderLabel(const QString &urlString) const
{
    const QUrl u(urlString);
    if (!u.isLocalFile())
        return urlString;
    const QString path = QDir::cleanPath(u.toLocalFile());
    if (path == "/"_L1)
        return u"/"_s;
    const QString name = QFileInfo(path).fileName();
    return name.isEmpty() ? path : name;
}

QString Prefs::startScope() const
{
    const QString scope = searchScope();
    if (scope == "previous"_L1)
        return m_settings.value(u"lastSearchScope"_s, u"computer"_s).toString();
    return scope == "folder"_L1 ? scope : u"computer"_s;
}

void Prefs::usedScope(const QString &scope)
{
    runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
        return FolderViewPrefs::commitKeyTransform(
            m_settings,
            u"lastSearchScope"_s,
            [&](const QSettings &stage, QVariant &valueOut) -> FolderViewPrefs::TransformAction {
                if (stage.value(u"lastSearchScope"_s).toString() == scope)
                    return FolderViewPrefs::TransformAction::NoChange;
                valueOut = scope;
                return FolderViewPrefs::TransformAction::Write;
            },
            50,
            hs);
    });
}

QVariantMap Prefs::viewDefaults() const
{
    const QByteArray raw = m_settings.value(u"viewDefaultsJson"_s).toString().toUtf8();
    if (raw.isEmpty())
        return {};
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    return (err.error == QJsonParseError::NoError && doc.isObject()) ? doc.object().toVariantMap() : QVariantMap{};
}

void Prefs::saveViewDefaults(const QVariantMap &defaults)
{
    const QString json = QString::fromUtf8(QJsonDocument(QJsonObject::fromVariantMap(defaults)).toJson(QJsonDocument::Compact));
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::commitKey(m_settings, u"viewDefaultsJson"_s, json, false, 5000, hs);
        }, /*emitsChanged=*/true)) {
        App::tell({
            {QStringLiteral("heading"), QStringLiteral("Default view options couldn’t be saved.")},
            {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
        });
        return;
    }
    Q_EMIT changed();
}

QVariantMap Prefs::folderView(const QUrl &url) const
{
    return FolderViewPrefs::get(m_settings, url);
}

QVariantMap Prefs::resolveFolderView(const QUrl &url) const
{
    return FolderViewPrefs::resolve(m_settings, url);
}

QString Prefs::effectiveViewFor(const QUrl &url) const
{
    return FolderViewPrefs::effectiveView(m_settings, url);
}

bool Prefs::resetCorruptKey(const QString &settingsKey)
{
    QString backupPath;
    const bool emitsFV = (settingsKey == QLatin1String("folderViewsJson")
                          || settingsKey == QLatin1String("folderOptionsJson"));
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::backupAndResetKey(m_settings, settingsKey, &backupPath, hs);
        }, /*emitsChanged=*/true, /*emitsFolderViews=*/emitsFV))
        return false;
    if (settingsKey == QLatin1String("folderViewsJson")) {
        m_folderViewsCorruptWarned = false;
        Q_EMIT folderViewsChanged();
    } else if (settingsKey == QLatin1String("folderOptionsJson")) {
        m_folderOptionsCorruptWarned = false;
        Q_EMIT folderViewsChanged();
    } else if (settingsKey == QLatin1String("sidebar/smartFolders")) {
        Q_EMIT sidebarChanged();
    }
    Q_EMIT changed();
    return true;
}

void Prefs::warnCorruptKey(const QString &settingsKey, const QString &heading, const QString &what)
{
    const QString confPath = m_settings.fileName();
    const QVariantList buttons{
        QVariantMap{{QStringLiteral("text"), QStringLiteral("Reset Key")}, {QStringLiteral("role"), QStringLiteral("reset")}},
        QVariantMap{{QStringLiteral("text"), QStringLiteral("Leave As Is")}, {QStringLiteral("role"), QStringLiteral("cancel")}, {QStringLiteral("primary"), true}, {QStringLiteral("cancel"), true}},
    };
    App::tell({
        {QStringLiteral("heading"), heading},
        {QStringLiteral("detail"), QStringLiteral("Stored %1 (key “%2”) in “%3” is corrupt and was left unchanged. You can back up that value beside the file and reset only that key without affecting your other Files settings.").arg(what, settingsKey, confPath)},
        {QStringLiteral("buttons"), buttons},
    }, [this, settingsKey](const QString &role, const QString &) {
        if (role != QLatin1String("reset"))
            return;
        if (!resetCorruptKey(settingsKey)) {
            App::tell({
                {QStringLiteral("heading"), QStringLiteral("Couldn’t reset corrupt setting.")},
                {QStringLiteral("detail"), QStringLiteral("The backup file couldn’t be written beside “%1”, so key “%2” was left unchanged.").arg(m_settings.fileName(), settingsKey)},
            });
        }
    });
}

void Prefs::setFolderView(const QUrl &url, const QString &view, bool browseIn)
{
    bool corrupt = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::set(m_settings, url, view, browseIn, &corrupt, hs);
        }, /*emitsChanged=*/true, /*emitsFolderViews=*/true)) {
        if (corrupt && !m_folderViewsCorruptWarned) {
            m_folderViewsCorruptWarned = true;
            warnCorruptKey(QStringLiteral("folderViewsJson"),
                           QStringLiteral("Folder view settings couldn’t be saved."),
                           QStringLiteral("folder view data"));
        } else if (!corrupt && !m_folderViewsCorruptWarned) {
            m_folderViewsCorruptWarned = true;
            App::tell({
                {QStringLiteral("heading"), QStringLiteral("Folder view settings couldn’t be saved.")},
                {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
            });
        }
        return;
    }
    m_folderViewsCorruptWarned = false;
    Q_EMIT folderViewsChanged();
    Q_EMIT changed();
}

void Prefs::clearFolderView(const QUrl &url)
{
    bool corrupt = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::clear(m_settings, url, &corrupt, hs);
        }, /*emitsChanged=*/true, /*emitsFolderViews=*/true)) {
        if (corrupt && !m_folderViewsCorruptWarned) {
            m_folderViewsCorruptWarned = true;
            warnCorruptKey(QStringLiteral("folderViewsJson"),
                           QStringLiteral("Folder view settings couldn’t be saved."),
                           QStringLiteral("folder view data"));
        } else if (!corrupt && !m_folderViewsCorruptWarned) {
            m_folderViewsCorruptWarned = true;
            App::tell({
                {QStringLiteral("heading"), QStringLiteral("Folder view settings couldn’t be saved.")},
                {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
            });
        }
        return;
    }
    m_folderViewsCorruptWarned = false;
    Q_EMIT folderViewsChanged();
    Q_EMIT changed();
}

QVariantMap Prefs::folderOptions(const QUrl &url) const
{
    return FolderViewPrefs::getOptions(m_settings, url);
}

void Prefs::setFolderOption(const QUrl &url, const QString &key, const QVariant &value)
{
    bool corrupt = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::setOption(m_settings, url, key, value, &corrupt, hs);
        }, /*emitsChanged=*/true, /*emitsFolderViews=*/true)) {
        if (corrupt && !m_folderOptionsCorruptWarned) {
            m_folderOptionsCorruptWarned = true;
            warnCorruptKey(QStringLiteral("folderOptionsJson"),
                           QStringLiteral("Folder view options couldn’t be saved."),
                           QStringLiteral("folder view options"));
        } else if (!corrupt && !m_folderOptionsCorruptWarned) {
            m_folderOptionsCorruptWarned = true;
            App::tell({
                {QStringLiteral("heading"), QStringLiteral("Folder view options couldn’t be saved.")},
                {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
            });
        }
        return;
    }
    m_folderOptionsCorruptWarned = false;
    Q_EMIT folderViewsChanged();
    Q_EMIT changed();
}

void Prefs::clearFolderOptions(const QUrl &url)
{
    bool corrupt = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::clearOptions(m_settings, url, &corrupt, hs);
        }, /*emitsChanged=*/true, /*emitsFolderViews=*/true)) {
        if (corrupt && !m_folderOptionsCorruptWarned) {
            m_folderOptionsCorruptWarned = true;
            warnCorruptKey(QStringLiteral("folderOptionsJson"),
                           QStringLiteral("Folder view options couldn’t be saved."),
                           QStringLiteral("folder view options"));
        } else if (!corrupt && !m_folderOptionsCorruptWarned) {
            m_folderOptionsCorruptWarned = true;
            App::tell({
                {QStringLiteral("heading"), QStringLiteral("Folder view options couldn’t be saved.")},
                {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
            });
        }
        return;
    }
    m_folderOptionsCorruptWarned = false;
    Q_EMIT folderViewsChanged();
    Q_EMIT changed();
}

QStringList Prefs::customFavorites() const
{
    return m_settings.value(u"sidebar/customFavorites"_s).toStringList();
}

bool Prefs::hasCustomFavorite(const QUrl &url) const
{
    if (!url.isLocalFile())
        return false;
    const QString path = QFileInfo(url.toLocalFile()).canonicalFilePath();
    if (path.isEmpty())
        return false;
    return customFavorites().contains(path);
}

bool Prefs::addCustomFavorite(const QUrl &url)
{
    if (!url.isLocalFile())
        return false;
    const QFileInfo fi(url.toLocalFile());
    if (!fi.exists() || !fi.isDir())
        return false;
    const QString path = fi.canonicalFilePath();
    if (path.isEmpty() || path == "/"_L1)
        return false;
    bool changedLocal = false;
    bool ext = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::addCustomFavorite(m_settings, path, &changedLocal, hs);
        }, false, false, false, false, &ext)) {
        App::tell({
            {QStringLiteral("heading"), QStringLiteral("Sidebar favorites couldn’t be saved.")},
            {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
        });
        return false;
    }
    if (changedLocal && !ext)
        Q_EMIT sidebarChanged();
    return true;
}

bool Prefs::removeCustomFavorite(const QUrl &url)
{
    const QString raw = url.isLocalFile() ? url.toLocalFile() : url.toString();
    const QString canonical = QFileInfo(raw).canonicalFilePath();
    bool changedLocal = false;
    bool ext = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::removeCustomFavorite(m_settings, raw, canonical, &changedLocal, hs);
        }, false, false, false, false, &ext)) {
        App::tell({
            {QStringLiteral("heading"), QStringLiteral("Sidebar favorites couldn’t be saved.")},
            {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
        });
        return false;
    }
    if (changedLocal && !ext)
        Q_EMIT sidebarChanged();
    return true;
}

QVariantList Prefs::smartFolders() const
{
    return FolderViewPrefs::loadSmartFolders(m_settings);
}

bool Prefs::addSmartFolder(const QString &name, const QUrl &url)
{
    bool corrupt = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::saveSmartFolder(m_settings, name, url, {}, &corrupt, hs);
        })) {
        if (corrupt) {
            warnCorruptKey(QStringLiteral("sidebar/smartFolders"),
                           QStringLiteral("Smart folders couldn’t be saved."),
                           QStringLiteral("smart folders"));
        } else if (!name.trimmed().isEmpty() && url.toString().trimmed().startsWith(u"search:"_s)) {
            App::tell({
                {QStringLiteral("heading"), QStringLiteral("Smart folders couldn’t be saved.")},
                {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
            });
        }
        return false;
    }
    Q_EMIT sidebarChanged();
    return true;
}

bool Prefs::renameSmartFolder(const QUrl &oldUrl, const QString &name, const QUrl &newUrl)
{
    bool corrupt = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::saveSmartFolder(m_settings, name, newUrl, oldUrl, &corrupt, hs);
        })) {
        if (corrupt) {
            warnCorruptKey(QStringLiteral("sidebar/smartFolders"),
                           QStringLiteral("Smart folders couldn’t be saved."),
                           QStringLiteral("smart folders"));
        } else if (!name.trimmed().isEmpty() && newUrl.toString().trimmed().startsWith(u"search:"_s)) {
            App::tell({
                {QStringLiteral("heading"), QStringLiteral("Smart folders couldn’t be saved.")},
                {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
            });
        }
        return false;
    }
    Q_EMIT sidebarChanged();
    return true;
}

bool Prefs::removeSmartFolder(const QUrl &url)
{
    bool corrupt = false;
    if (!runCommit([&](FolderViewPrefs::CommitHashSync *hs) {
            return FolderViewPrefs::removeSmartFolder(m_settings, url, &corrupt, hs);
        })) {
        if (corrupt) {
            warnCorruptKey(QStringLiteral("sidebar/smartFolders"),
                           QStringLiteral("Smart folders couldn’t be saved."),
                           QStringLiteral("smart folders"));
        } else {
            App::tell({
                {QStringLiteral("heading"), QStringLiteral("Smart folders couldn’t be saved.")},
                {QStringLiteral("detail"), QStringLiteral("Check that “%1” is writable and has free disk space.").arg(m_settings.fileName())},
            });
        }
        return false;
    }
    Q_EMIT sidebarChanged();
    return true;
}
