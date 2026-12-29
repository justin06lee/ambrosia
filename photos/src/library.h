#pragma once

#include <QAbstractListModel>
#include <QFileSystemWatcher>
#include <QHash>
#include <QList>
#include <QSet>
#include <QSizeF>
#include <QStringList>
#include <QThreadPool>
#include <QTimer>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

#include <atomic>
#include <memory>

class QQmlEngine;
class QJSEngine;
class Shelf;

// One picture of the library: a file under the pictures folder.
struct Photo {
    QString path;
    qint64 taken = 0;    // when it was taken (ms since 1970): the camera's word, else the file's
    qint64 added = 0;    // when the file came to be here
    qint64 modified = 0; // the file's own time, in ms: with its size, how a change is seen
    qint64 size = 0;
    int width = 0;       // as shown (turned as the camera was held)
    int height = 0;
    qint64 duration = 0; // a film's length in ms (0: a picture)
    bool operator==(const Photo &other) const = default;
};

// The library: every picture under the pictures folder (~/Pictures, or
// the folder Settings names), found by a walk on another thread and
// watched for changes; and what is kept about them, which no file of
// theirs holds: the favorites, the hidden, titles, and the albums (each a
// list of pictures). Nothing is copied or moved to be in it: the files
// stay where they are, and a picture deleted here goes to the Trash.
// What was read of each file (its date, its size in pixels) is cached, so
// a later start reads only what is new.
class Library : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    // Goes up with every change to what is shown.
    Q_PROPERTY(int revision READ revision NOTIFY changed)
    // The first walk of a session is under way.
    Q_PROPERTY(bool scanning READ scanning NOTIFY scanningChanged)
    Q_PROPERTY(QString root READ root NOTIFY rootChanged)
    // [{ id, name, count, cover }]: cover is a picture's key for the
    // thumbnails ("" in an album with nothing in it).
    Q_PROPERTY(QVariantList albums READ albums NOTIFY changed)
    // [{ id, name, matchMode, rules, count, cover }]
    Q_PROPERTY(QVariantList smartAlbums READ smartAlbums NOTIFY changed)
    // User-created folders organizing albums: [{ id, name, count }]
    Q_PROPERTY(QVariantList albumFolders READ albumFolders NOTIFY changed)
    // The folders under the pictures folder with pictures in them or in
    // the folders inside them: [{ path, name, depth, count }].
    Q_PROPERTY(QVariantList folders READ folders NOTIFY changed)
    // Duplicate clusters (exact byte matches + same-second perceptual matches):
    // [{ key, count, bestPath, savedBytes, taken, items: [{ path, key, name, width, height, size, isBest }] }].
    Q_PROPERTY(QVariantList duplicateGroups READ duplicateGroups NOTIFY changed)
    Q_PROPERTY(bool preparingEdits READ preparingEdits NOTIFY prepareEditsChanged)
    Q_PROPERTY(bool hasActiveJobs READ hasActiveJobs NOTIFY prepareEditsChanged)
    Q_PROPERTY(bool exportingSlideshow READ exportingSlideshow NOTIFY prepareEditsChanged)
    Q_PROPERTY(int prepareDone READ prepareDone NOTIFY prepareEditsChanged)
    Q_PROPERTY(int prepareTotal READ prepareTotal NOTIFY prepareEditsChanged)
    Q_PROPERTY(QString prepareLabel READ prepareLabel NOTIFY prepareEditsChanged)

public:
    // `own`: kept beside the pictures, in a hidden folder there, and not
    // with the user's own (a test's library, or a grab's).
    Library(const QString &root, bool own);
    ~Library() override;
    static Library *create(QQmlEngine *, QJSEngine *);
    static Library *instance() { return s_instance; }

    int revision() const { return m_revision; }
    bool scanning() const { return m_scanning; }
    QString root() const { return m_root; }
    QVariantList albums() const;
    QVariantList smartAlbums() const;
    QVariantList albumFolders() const;
    QVariantList folders() const;
    QVariantList duplicateGroups() const;
    // Where thumbnails are kept.
    QString cache() const { return m_cache; }

    // How many pictures a sidebar row holds ("library", "favorites",
    // "recents", "screenshots", "videos", "hidden", "album:ID",
    // "folder:PATH").
    Q_INVOKABLE int countOf(const QString &source) const;
    // Another folder's pictures from now on (Settings).
    Q_INVOKABLE void setRoot(const QString &path);
    Q_INVOKABLE void rescan();

    Q_INVOKABLE void setFavorite(const QStringList &paths, bool on);
    Q_INVOKABLE void setHidden(const QStringList &paths, bool on);
    Q_INVOKABLE bool isFavorite(const QString &path) const { return m_favorites.contains(path); }
    Q_INVOKABLE bool isHidden(const QString &path) const { return m_hidden.contains(path); }
    Q_INVOKABLE QString title(const QString &path) const { return m_titles.value(path); }
    Q_INVOKABLE void setTitle(const QString &path, const QString &title);
    Q_INVOKABLE QString caption(const QString &path) const { return m_captions.value(path); }
    Q_INVOKABLE void setCaption(const QString &path, const QString &caption);
    Q_INVOKABLE QStringList keywords(const QString &path) const { return m_keywords.value(path); }
    Q_INVOKABLE void setKeywords(const QString &path, const QStringList &keywords);
    // Library-wide keyword operations (single save() + tell(true) per call).
    Q_INVOKABLE QStringList allKeywords() const;
    Q_INVOKABLE int renameKeywordEverywhere(const QString &oldName, const QString &newName);
    Q_INVOKABLE int removeKeywordEverywhere(const QString &name);
    // Non-destructively shifts each selected photo's capture timestamp by `deltaMs`
    // (matching macOS Photos' Image ▸ Adjust Date and Time…); returns count updated.
    Q_INVOKABLE int adjustDateTime(const QStringList &paths, qint64 deltaMs);

    // A new album holding these: its id.
    Q_INVOKABLE QString newAlbum(const QString &name, const QStringList &paths);
    Q_INVOKABLE void renameAlbum(const QString &id, const QString &name);
    Q_INVOKABLE void deleteAlbum(const QString &id);
    Q_INVOKABLE bool addToAlbum(const QString &id, const QStringList &paths);
    Q_INVOKABLE bool removeFromAlbum(const QString &id, const QStringList &paths);
    Q_INVOKABLE bool insertIntoAlbumAt(const QString &id, const QVariantList &entries);
    Q_INVOKABLE void reorderAlbum(const QString &id, const QStringList &movedPaths, int targetIndex);
    Q_INVOKABLE void moveAlbumToFolder(const QString &albumId, const QString &folderId);
    Q_INVOKABLE QString albumName(const QString &id) const;
    Q_INVOKABLE QStringList albumPhotos(const QString &id) const;

    // Folders of albums (File ▸ New Folder ⇧⌘N).
    Q_INVOKABLE QString newAlbumFolder(const QString &name);
    Q_INVOKABLE void renameAlbumFolder(const QString &id, const QString &name);
    Q_INVOKABLE void deleteAlbumFolder(const QString &id);
    Q_INVOKABLE QString albumFolderName(const QString &id) const;

    // Live Smart Albums evaluated dynamically from predicate rules.
    Q_INVOKABLE QString newSmartAlbum(const QString &name, const QString &matchMode, const QVariantList &rules);
    Q_INVOKABLE void updateSmartAlbum(const QString &id, const QString &name, const QString &matchMode, const QVariantList &rules);
    Q_INVOKABLE void renameSmartAlbum(const QString &id, const QString &name);
    Q_INVOKABLE void deleteSmartAlbum(const QString &id);
    Q_INVOKABLE QString smartAlbumName(const QString &id) const;

    // Duplicate detection & merging (keeps highest resolution, merges metadata/albums, trashes extras).
    Q_INVOKABLE int mergeDuplicateGroup(const QString &key);
    Q_INVOKABLE int mergeAllDuplicates();

    // To the Trash: how many went.
    Q_INVOKABLE int trash(const QStringList &paths);
    // A quarter turn each, where they lie: how many turned (or the exact turned paths).
    Q_INVOKABLE int rotate(const QStringList &paths, bool left);
    Q_INVOKABLE QStringList rotatePaths(const QStringList &paths, bool left);
    Q_INVOKABLE QString lastRotateError() const { return m_lastRotateError; }
    // Losslessly trim a video to [startMs, endMs]; saves a trimmed copy beside
    // the original (or replaces it) and rescans the library.
    Q_INVOKABLE QString trimVideo(const QString &path, qint64 startMs, qint64 endMs, bool replaceOriginal = false);
    // Non-destructive photo editing: adjustment recipes live in library.json
    // and rendered copies live under <cache>/edits/ so originals are never altered.
    Q_INVOKABLE bool hasEdits(const QString &path) const { return m_edits.contains(path); }
    Q_INVOKABLE QVariantMap editParams(const QString &path) const;
    Q_INVOKABLE QUrl editedUrl(const QString &path) const;
    Q_INVOKABLE QString editRenderError(const QString &path) const { return m_editRenderErrors.value(path); }
    Q_INVOKABLE void retryFailedEdit(const QString &path);
    Q_INVOKABLE int prepareEditedFiles(const QStringList &paths, const QString &label = {});
    Q_INVOKABLE int sendOutAsync(const QStringList &paths, const QUrl &folder, const QVariantMap &options = {});
    Q_INVOKABLE void cancelPrepareEdits();
    Q_INVOKABLE void cancelAllJobsAndWait();
    Q_INVOKABLE QStringList lastActionFailures() const { return m_lastActionFailures; }
    void setLastActionFailures(const QStringList &names) { m_lastActionFailures = names; }
    bool preparingEdits() const { return m_preparingEdits; }
    bool hasActiveJobs() const { return m_preparingEdits || m_activePrepareJobId != 0 || !m_prepareQueue.isEmpty() || m_slideshowExportsRunning > 0; }
    bool exportingSlideshow() const { return m_slideshowExportsRunning > 0; }
    int prepareDone() const { return m_prepareDone; }
    int prepareTotal() const { return m_prepareTotal; }
    QString prepareLabel() const { return m_prepareLabel; }
    QString resolvedFileFor(const QString &path, bool *failedOut = nullptr) const;
    int editPoolMaxThreads() const { return m_editPool.maxThreadCount(); }
    Q_INVOKABLE bool applyEdits(const QString &path, const QVariantMap &params);
    Q_INVOKABLE QVariantMap autoEnhance(const QString &path);
    Q_INVOKABLE void revertEdits(const QString &path);
    // Duplicates each photo/video beside the original ("<stem> copy.<ext>"),
    // carrying over title, caption, keywords, favorite, and non-destructive edits.
    Q_INVOKABLE int duplicate(const QStringList &paths);
    // The files themselves on the clipboard (and one alone as a picture).
    Q_INVOKABLE void copy(const QStringList &paths);
    // The files' addresses (file://…): what a drag out of the window
    // carries.
    Q_INVOKABLE QStringList addresses(const QStringList &paths) const;
    // Import: copies of these files, and of the pictures in these
    // folders, into Imports in the pictures folder (not those already
    // under it). `brought` says how many came.
    Q_INVOKABLE void bringIn(const QList<QUrl> &files, bool copyFiles = true);
    // Export: writes chosen items to `folder`, applying macOS Photos export
    // options (photoKind, jpegQuality, colorProfile, sizeChoice, customDimension,
    // customPixels, includeMetadata, fileNameFormat, sequentialPrefix,
    // subfolderFormat, or unmodified: true for verbatim copy). Returns count written.
    Q_INVOKABLE int sendOut(const QStringList &paths, const QUrl &folder, const QVariantMap &options = {});
    // Print: renders chosen photos into a multi-page PDF sized for `paper` (points),
    // one centered aspect-fit photo per page, for kit/Printing.qml (CUPS).
    Q_INVOKABLE bool makePrintPdf(const QStringList &paths, const QUrl &target, const QSizeF &paper) const;
    // Export Slideshow: asynchronously encodes chosen photos/videos into an H.264 MP4
    // with optional looping background music (and fit-to-music duration); emits slideshowExported(ok, outputPath).
    Q_INVOKABLE bool exportSlideshow(const QStringList &paths, const QString &outputPath, double secondsPerSlide = 4.5, const QString &audioPath = {}, bool fitToMusic = false);
    // For the Info window: name, folder, title, taken, dated, width,
    // height, megapixels, bytes, kind, and the camera's values (shot.h).
    Q_INVOKABLE QVariantMap info(const QString &path) const;

    // For the shelves.
    struct SearchEntry {
        QString haystack;
        QString keywordsLow;
        QString yearStr;
    };
    const SearchEntry &searchEntryFor(int row) const;
    const QList<Photo> &photos() const { return m_photos; }
    int indexOf(const QString &path) const { return m_rows.value(path, -1); }
    bool holds(const QString &source, const Photo &photo) const;
    static QString keyOf(const Photo &photo);
    void enlist(Shelf *shelf) { m_shelves.append(shelf); }
    void delist(Shelf *shelf) { m_shelves.removeAll(shelf); }

Q_SIGNALS:
    void changed();
    void scanningChanged();
    void rootChanged();
    void brought(int count);
    void slideshowExported(bool ok, const QString &outputPath);
    void rescanFinished(bool ok, int count, const QString &error);
    void saveError(const QString &message);
    void prepareEditsChanged();
    void editsPrepared(int jobId, const QStringList &readyPaths, const QStringList &failedPaths, bool canceled);
    void exportFinished(int jobId, int written, int total, const QStringList &failedNames, bool canceled);

private:
    struct Album {
        QString id;
        QString name;
        QStringList photos;
        QString folderId;
    };
    struct AlbumFolder {
        QString id;
        QString name;
    };
    struct SmartRule {
        QString field;
        QString op;
        QString value;
    };
    struct SmartAlbum {
        QString id;
        QString name;
        QString matchMode; // "all" | "any"
        QList<SmartRule> rules;
    };
    struct DuplicateCluster {
        QString key;
        QString bestPath;
        QStringList paths;
        qint64 savedBytes = 0;
        qint64 newestTaken = 0;
    };

    void load();
    void reconcileEditFiles();
    void removeSupersededEditFile(const QString &path);
    void releaseClipboardPins();
    void ensureEditRenderedAsync(const QString &path) const;
    void startNextPrepareJob();
    bool save() const;
    bool commitSave(const QString &what);
    void loadIndex();
    void saveIndex() const;
    void recomputeDuplicates();
    bool mergeMetadataIntoBest(const QString &bestPath, const QStringList &extras);
    bool renderEditStaged(const QString &path, const QVariantMap &params, QString *outPath, QString *stagedPath) const;
    void take(const QList<Photo> &found, const QStringList &folders, bool done,
              const QHash<QString, QByteArray> &shaUpdates = {},
              const QHash<QString, quint64> &dhashUpdates = {});
    // The thumbnails kept for pictures that are gone, or as they were
    // before they changed, are removed (on another thread).
    void sweep() const;
    // Everything shown may have changed (all: the pictures themselves;
    // else only what is said of these paths).
    void tell(bool all, const QStringList &paths = {});
    const Album *album(const QString &id) const;
    Album *album(const QString &id);
    const AlbumFolder *albumFolder(const QString &id) const;
    AlbumFolder *albumFolder(const QString &id);
    const SmartAlbum *smartAlbum(const QString &id) const;
    SmartAlbum *smartAlbum(const QString &id);
    bool matchesRule(const SmartRule &rule, const Photo &photo) const;
    bool matchesSmartAlbum(const SmartAlbum &smart, const Photo &photo) const;

    static Library *s_instance;
    QString m_root;
    QString m_kept;  // library.json
    QString m_cache; // thumbnails and the index
    QList<Photo> m_photos;
    QHash<QString, int> m_rows;
    QSet<QString> m_favorites, m_hidden;
    QHash<QString, QString> m_titles;
    QHash<QString, QString> m_captions;
    QHash<QString, QStringList> m_keywords;
    QHash<QString, qint64> m_adjustedDates;
    QHash<QString, QVariantMap> m_edits;
    mutable QHash<QString, QString> m_editFiles;
    mutable QHash<QString, QString> m_editRenderErrors;
    mutable QSet<QString> m_renderingEdits;
    QSet<QString> m_clipboardPinnedFiles;
    QSet<QString> m_deferredDeleteEdits;
    quint64 m_clipboardGen = 0;
    bool m_settingClipboard = false;
    mutable QThreadPool m_editPool;
    mutable QStringList m_lastActionFailures;
    struct PrepareJob {
        int jobId = 0;
        QStringList paths;
        QString label;
        int retryCount = 0;
        bool isExport = false;
        QUrl exportFolder;
        QVariantMap exportOptions;
    };
    QList<PrepareJob> m_prepareQueue;
    bool m_preparingEdits = false;
    int m_prepareDone = 0;
    int m_prepareTotal = 0;
    QString m_prepareLabel;
    int m_prepareJobId = 0;
    int m_activePrepareJobId = 0;
    int m_slideshowExportsRunning = 0;
    QString m_lastRotateError;
    std::shared_ptr<std::atomic<bool>> m_prepareCancel;
    std::shared_ptr<std::atomic<bool>> m_shutdownCancel = std::make_shared<std::atomic<bool>>(false);
    QList<Album> m_albums;
    QList<AlbumFolder> m_albumFolders;
    QList<SmartAlbum> m_smartAlbums;
    mutable QHash<QString, QByteArray> m_shaCache;
    mutable QHash<QString, quint64> m_dhashCache;
    mutable int m_searchCacheRev = -1;
    mutable QList<SearchEntry> m_searchCache;
    QList<DuplicateCluster> m_duplicates;
    QSet<QString> m_duplicatePaths;
    QList<Shelf *> m_shelves;
    int m_revision = 0;
    bool m_scanning = false;
    bool m_walking = false;
    bool m_again = false;
    bool m_indexStale = false;
    bool m_swept = false;
    bool m_corrupt = false;
    // The walk's number: one that was overtaken says nothing.
    std::shared_ptr<std::atomic<int>> m_walk = std::make_shared<std::atomic<int>>(0);
    QFileSystemWatcher m_watcher;
    QTimer m_settle;
};

// The pictures one view shows, oldest first: those of a sidebar row
// (source, as Library::countOf names them) that a search's words fit.
// A model for a grid: each row a picture's path, its key for thumbnails,
// when it was taken, its shape, whether it is a favorite.
class Shelf : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString source READ source WRITE setSource NOTIFY sourceChanged)
    Q_PROPERTY(QString query READ query WRITE setQuery NOTIFY queryChanged)
    Q_PROPERTY(int count READ count NOTIFY countChanged)
    // How many of them are films.
    Q_PROPERTY(int videos READ videos NOTIFY refilled)
    // Goes up whenever the rows were made again.
    Q_PROPERTY(int revision READ revision NOTIFY refilled)

public:
    enum Role { PathRole = Qt::UserRole + 1, KeyRole, StampRole, RatioRole, FavoriteRole, NameRole, DurationRole };

    explicit Shelf(QObject *parent = nullptr);
    ~Shelf() override;

    QString source() const { return m_source; }
    void setSource(const QString &source);
    QString query() const { return m_query; }
    void setQuery(const QString &query);
    int count() const { return int(m_rows.size()); }
    int videos() const { return m_videos; }
    int revision() const { return m_revision; }

    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    // { path, key, stamp, ratio, favorite, name, width, height, duration
    // (a film's, in ms; 0 for a picture) }, or nothing past the ends.
    Q_INVOKABLE QVariantMap get(int row) const;
    Q_INVOKABLE QString pathAt(int row) const;
    Q_INVOKABLE double stampAt(int row) const;
    Q_INVOKABLE int rowOf(const QString &path) const { return m_at.value(path, -1); }
    // The first picture taken at or after a time (the last, past them all).
    Q_INVOKABLE int rowFrom(double stamp) const;
    Q_INVOKABLE QStringList paths(int from, int to) const;
    // How many of these are films.
    Q_INVOKABLE int videosAmong(const QStringList &paths) const;
    // The months and the years the pictures fall in, oldest first:
    // [{ key ("2026-12" or "2026"), year, month, count, row, stamp,
    //    cover (a picture's key: a favorite's where there is one) }].
    Q_INVOKABLE QVariantList months() const { return groups(true); }
    Q_INVOKABLE QVariantList years() const { return groups(false); }

    // From the Library.
    void refill();
    void retell(const QStringList &paths);

Q_SIGNALS:
    void sourceChanged();
    void queryChanged();
    void countChanged();
    void refilled();

private:
    QVariantList groups(bool byMonth) const;
    const Photo *photo(int row) const;

    QString m_source = QStringLiteral("library");
    QString m_query;
    QList<int> m_rows; // into the Library's pictures
    QHash<QString, int> m_at;
    int m_videos = 0;
    int m_revision = 0;
};
