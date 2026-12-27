#pragma once

#include "folderview.h"

#include <QFileSystemWatcher>
#include <QObject>
#include <QSettings>
#include <QStringList>
#include <QUrl>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

// What Files' Settings window sets (Finder Settings on a Mac), kept in
// ~/.config/ambrosia/files.conf and read live by every window of the one
// process: which folder a new window shows, which items the sidebar lists,
// the warnings, folders kept on top, and where a search looks first.
// "Remove items from the Trash after 30 days" is KDE's own trash setting
// (ktrashrc), so every app's trashing honors it; Files also sweeps the
// Trash itself (FileOps::sweepTrash), as nothing else does between trashes.
class Prefs : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    // "recents", "home", "desktop", "documents", "downloads" or "computer".
    Q_PROPERTY(QString newWindow READ newWindow WRITE setNewWindow NOTIFY changed)
    Q_PROPERTY(QUrl newWindowUrl READ newWindowUrl NOTIFY changed)
    Q_PROPERTY(bool desktopHardDisks READ desktopHardDisks WRITE setDesktopHardDisks NOTIFY changed)
    Q_PROPERTY(bool desktopExternalDisks READ desktopExternalDisks WRITE setDesktopExternalDisks NOTIFY changed)
    Q_PROPERTY(bool desktopOptical READ desktopOptical WRITE setDesktopOptical NOTIFY changed)
    Q_PROPERTY(bool desktopServers READ desktopServers WRITE setDesktopServers NOTIFY changed)
    Q_PROPERTY(bool syncDesktopDocuments READ syncDesktopDocuments WRITE setSyncDesktopDocuments NOTIFY changed)
    Q_PROPERTY(bool openFoldersInTabs READ openFoldersInTabs WRITE setOpenFoldersInTabs NOTIFY changed)
    Q_PROPERTY(bool suggestFileNames READ suggestFileNames WRITE setSuggestFileNames NOTIFY changed)
    // The sidebar's items that show, by id (Places::sections names them).
    Q_PROPERTY(QStringList sidebarItems READ sidebarItems NOTIFY sidebarChanged)
    // User-pinned custom sidebar folders (File ▸ Add to Sidebar, ⌃⌘T).
    Q_PROPERTY(QStringList customFavorites READ customFavorites NOTIFY sidebarChanged)
    // User-saved Smart Folders (File ▸ New Smart Folder / ScopeBar Save).
    Q_PROPERTY(QVariantList smartFolders READ smartFolders NOTIFY sidebarChanged)
    Q_PROPERTY(bool showAllExtensions READ showAllExtensions WRITE setShowAllExtensions NOTIFY changed)
    Q_PROPERTY(bool warnExtension READ warnExtension WRITE setWarnExtension NOTIFY changed)
    Q_PROPERTY(bool warnRemoveICloud READ warnRemoveICloud WRITE setWarnRemoveICloud NOTIFY changed)
    // View ▸ Show Path Bar and Show Status Bar: every window's, and kept,
    // as Finder's. Neither shows until asked for, as on a Mac.
    // View ▸ Hide Sidebar, the same way.
    Q_PROPERTY(bool sidebar READ sidebar WRITE setSidebar NOTIFY changed)
    Q_PROPERTY(bool pathBar READ pathBar WRITE setPathBar NOTIFY changed)
    Q_PROPERTY(bool statusBar READ statusBar WRITE setStatusBar NOTIFY changed)
    // Settings' Tags tab: a folder with a tag is drawn in the tag's color.
    Q_PROPERTY(bool tintFolders READ tintFolders WRITE setTintFolders NOTIFY changed)
    Q_PROPERTY(bool warnEmptyTrash READ warnEmptyTrash WRITE setWarnEmptyTrash NOTIFY changed)
    Q_PROPERTY(bool trashExpires READ trashExpires WRITE setTrashExpires NOTIFY changed)
    Q_PROPERTY(bool foldersFirst READ foldersFirst WRITE setFoldersFirst NOTIFY foldersFirstChanged)
    Q_PROPERTY(bool foldersFirstDesktop READ foldersFirstDesktop WRITE setFoldersFirstDesktop NOTIFY changed)
    // "computer", "folder" or "previous" (the scope the last search had).
    Q_PROPERTY(QString searchScope READ searchScope WRITE setSearchScope NOTIFY changed)
    // Archive Utility preferences: destination ("same" | "downloads" | "desktop"),
    // post-expansion action ("leave" | "trash" | "delete"), and reveal flag.
    Q_PROPERTY(QString archiveExpandInto READ archiveExpandInto WRITE setArchiveExpandInto NOTIFY changed)
    Q_PROPERTY(QString archiveAfterExpand READ archiveAfterExpand WRITE setArchiveAfterExpand NOTIFY changed)
    Q_PROPERTY(bool archiveRevealExpanded READ archiveRevealExpanded WRITE setArchiveRevealExpanded NOTIFY changed)
    // Disabled Finder Quick Action IDs (Customize… in Quick Actions menu & Settings).
    Q_PROPERTY(QStringList quickActionsDisabled READ quickActionsDisabled NOTIFY changed)
    // Recently visited local folders (Go ▸ Recent Folders), newest first, capped at 10.
    Q_PROPERTY(QStringList recentFolders READ recentFolders NOTIFY recentFoldersChanged)
    // The Settings window's tab, kept while Files runs.
    Q_PROPERTY(int tab MEMBER m_tab NOTIFY changed)

public:
    static Prefs *instance();
    static Prefs *create(QQmlEngine *, QJSEngine *);
    ~Prefs() override;

    QString newWindow() const;
    void setNewWindow(const QString &place);
    QUrl newWindowUrl() const;

    QStringList sidebarItems() const;
    Q_INVOKABLE bool sidebarShows(const QString &id) const;
    Q_INVOKABLE void setSidebarShows(const QString &id, bool shows);
    QStringList customFavorites() const;
    Q_INVOKABLE bool hasCustomFavorite(const QUrl &url) const;
    Q_INVOKABLE bool addCustomFavorite(const QUrl &url);
    Q_INVOKABLE bool removeCustomFavorite(const QUrl &url);
    QVariantList smartFolders() const;
    Q_INVOKABLE bool addSmartFolder(const QString &name, const QUrl &url);
    Q_INVOKABLE bool renameSmartFolder(const QUrl &oldUrl, const QString &name, const QUrl &newUrl);
    Q_INVOKABLE bool removeSmartFolder(const QUrl &url);
    Q_INVOKABLE bool resetCorruptKey(const QString &settingsKey);

    bool desktopHardDisks() const;
    void setDesktopHardDisks(bool on);
    bool desktopExternalDisks() const;
    void setDesktopExternalDisks(bool on);
    bool desktopOptical() const;
    void setDesktopOptical(bool on);
    bool desktopServers() const;
    void setDesktopServers(bool on);
    bool syncDesktopDocuments() const;
    void setSyncDesktopDocuments(bool on);
    bool openFoldersInTabs() const;
    void setOpenFoldersInTabs(bool on);
    bool suggestFileNames() const;
    void setSuggestFileNames(bool on);

    bool showAllExtensions() const;
    void setShowAllExtensions(bool on);
    bool warnExtension() const;
    void setWarnExtension(bool on);
    bool warnRemoveICloud() const;
    void setWarnRemoveICloud(bool on);
    bool sidebar() const;
    void setSidebar(bool on);
    bool pathBar() const;
    void setPathBar(bool on);
    bool statusBar() const;
    void setStatusBar(bool on);
    bool tintFolders() const;
    void setTintFolders(bool on);
    bool warnEmptyTrash() const;
    void setWarnEmptyTrash(bool on);
    bool trashExpires() const;
    void setTrashExpires(bool on);
    bool foldersFirst() const;
    void setFoldersFirst(bool on);
    bool foldersFirstDesktop() const;
    void setFoldersFirstDesktop(bool on);
    QString searchScope() const;
    void setSearchScope(const QString &scope);
    QString archiveExpandInto() const;
    void setArchiveExpandInto(const QString &where);
    QString archiveAfterExpand() const;
    void setArchiveAfterExpand(const QString &action);
    bool archiveRevealExpanded() const;
    void setArchiveRevealExpanded(bool on);
    Q_INVOKABLE QString archiveDestinationDir(const QString &archivePath) const;
    QStringList quickActionsDisabled() const;
    Q_INVOKABLE bool quickActionEnabled(const QString &id) const;
    Q_INVOKABLE void setQuickActionEnabled(const QString &id, bool on);
    QStringList recentFolders() const;
    Q_INVOKABLE void recordRecentFolder(const QUrl &url);
    Q_INVOKABLE void clearRecentFolders();
    Q_INVOKABLE QString recentFolderLabel(const QString &urlString) const;

    // Where a search starts looking ("computer" or "folder"), and the
    // scope a search was given, for "previous".
    Q_INVOKABLE QString startScope() const;
    Q_INVOKABLE void usedScope(const QString &scope);
    Q_INVOKABLE QVariantMap viewDefaults() const;
    Q_INVOKABLE void saveViewDefaults(const QVariantMap &defaults);
    // Per-folder "Always open in <view>" and "Browse in <view>" (View Options ⌘J),
    // stored in files.conf as folderViewsJson and surviving restarts.
    Q_INVOKABLE QVariantMap folderView(const QUrl &url) const;
    Q_INVOKABLE QVariantMap resolveFolderView(const QUrl &url) const;
    Q_INVOKABLE QString effectiveViewFor(const QUrl &url) const;
    Q_INVOKABLE void setFolderView(const QUrl &url, const QString &view, bool browseIn);
    Q_INVOKABLE void clearFolderView(const QUrl &url);
    // Per-folder Icon View options (label position, background, icon size, etc.)
    // kept per folder until "Use as Defaults" writes viewDefaultsJson.
    Q_INVOKABLE QVariantMap folderOptions(const QUrl &url) const;
    Q_INVOKABLE void setFolderOption(const QUrl &url, const QString &key, const QVariant &value);
    Q_INVOKABLE void clearFolderOptions(const QUrl &url);

    // Days a trashed item is kept while trashExpires.
    static constexpr int trashDays = 30;
    void notifyHideExtension(const QUrl &url);

Q_SIGNALS:
    void changed();
    void sidebarChanged();
    void foldersFirstChanged();
    void trashExpiresChanged();
    void showAllExtensionsChanged();
    void hideExtensionChanged(const QUrl &url);
    void recentFoldersChanged();
    void folderViewsChanged();

private:
    explicit Prefs(QObject *parent = nullptr);
    bool set(const QString &key, const QVariant &value);
    void refreshConfHash();
    void flushRecentFolders(bool onQuit = false);
    void applyExternalReload(bool alreadyChanged, bool alreadyFolderViews, bool alreadyRecents = false, bool alreadySidebar = false);
    template <typename Fn>
    bool runCommit(Fn &&fn, bool emitsChanged = false, bool emitsFolderViews = false, bool emitsRecents = false, bool emitsSidebar = false, bool *externalOut = nullptr)
    {
        if (externalOut)
            *externalOut = false;
        FolderViewPrefs::CommitHashSync hs{&m_confHash, false};
        if (!fn(&hs))
            return false;
        if (externalOut)
            *externalOut = hs.externalChanged;
        if (hs.externalChanged)
            applyExternalReload(emitsChanged, emitsFolderViews, emitsRecents, emitsSidebar);
        return true;
    }
    void warnCorruptKey(const QString &settingsKey, const QString &heading, const QString &what);

    mutable QSettings m_settings;
    QFileSystemWatcher m_watcher;
    QByteArray m_confHash;
    FolderViewPrefs::RecentFoldersBuffer m_recents;
    int m_tab = 0;
    bool m_folderViewsCorruptWarned = false;
    bool m_folderOptionsCorruptWarned = false;
};
