#pragma once

#include "../../kit/speech.h"

#include <QColor>
#include <QImage>
#include <QMutex>
#include <QObject>
#include <QQuickWindow>
#include <QRectF>
#include <QSize>
#include <QStringList>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

#include <atomic>
#include <functional>
#include <memory>

class QQmlEngine;
class QJSEngine;

// What the windows can't do from QML: the system's appearance, each
// window's shadow (KWin draws it), the clipboard, what kind of file a path
// holds, the Open panel, and files handed over by a second launch.
class App : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Preview")
    Q_PROPERTY(bool dark READ dark NOTIFY appearanceChanged)
    Q_PROPERTY(QColor accent READ accent NOTIFY appearanceChanged)
    Q_PROPERTY(QString highlightColor READ highlightColor NOTIFY appearanceChanged)
    Q_PROPERTY(bool differentiateWithoutColor READ differentiateWithoutColor NOTIFY appearanceChanged)
    Q_PROPERTY(bool reduceMotion READ reduceMotion NOTIFY appearanceChanged)
    Q_PROPERTY(bool increaseContrast READ increaseContrast NOTIFY appearanceChanged)
    Q_PROPERTY(bool showBorders READ showBorders NOTIFY appearanceChanged)
    Q_PROPERTY(bool reduceTransparency READ reduceTransparency NOTIFY appearanceChanged)
    Q_PROPERTY(bool wallpaperTint READ wallpaperTint NOTIFY appearanceChanged)
    Q_PROPERTY(QString wallpaperColor READ wallpaperColor NOTIFY appearanceChanged)
    Q_PROPERTY(bool showWindowTitleIcons READ showWindowTitleIcons NOTIFY appearanceChanged)
    // Draw windows as the one in front (for grabs, where none is).
    Q_PROPERTY(bool active READ active CONSTANT)
    Q_PROPERTY(bool offscreen READ offscreen CONSTANT)
    // The files asked for on the command line, as URLs.
    Q_PROPERTY(QStringList files READ files CONSTANT)
    // File ▸ Open Recent: the documents last opened, newest first, each
    // { url, name } (../kit/recents.h).
    Q_PROPERTY(QVariantList recents READ recents NOTIFY recentsChanged)
    // For grabs: what to search a PDF for, the zoom, and the sidebar
    // ("none", "thumbnails", "outline") as it opens; 0 and "" leave them be.
    Q_PROPERTY(QString find READ find CONSTANT)
    Q_PROPERTY(qreal zoom READ zoom CONSTANT)
    Q_PROPERTY(QString sidebar READ sidebar CONSTANT)
    Q_PROPERTY(bool markup READ markup CONSTANT)
    Q_PROPERTY(QString settings READ settings CONSTANT)
    // Counts every change to a picture here (an edit, a save, a revert):
    // what shows one reads it again when this moves.
    Q_PROPERTY(int revision READ revision NOTIFY pictureChanged)
    Q_PROPERTY(bool clipboardHasImage READ clipboardHasImage NOTIFY clipboardChanged)
    Q_PROPERTY(bool speaking READ speaking NOTIFY speakingChanged)

public:
    struct Options {
        QStringList files;
        QString appearance; // "light" or "dark" forces it
        QString grab;       // save the first window to this PNG once shown, then quit
        QString find;
        QString sidebar;
        QString settings;
        qreal zoom = 0;
        bool active = false;
        bool markup = false;
    };

    explicit App(const Options &options);
    static App *create(QQmlEngine *, QJSEngine *);

    bool dark() const;
    QColor accent() const;
    QString highlightColor() const;
    bool differentiateWithoutColor() const;
    bool reduceMotion() const;
    bool increaseContrast() const;
    bool showBorders() const;
    bool reduceTransparency() const;
    bool wallpaperTint() const;
    QString wallpaperColor() const;
    bool showWindowTitleIcons() const;
    Q_INVOKABLE void titleBarDoubleClick(QQuickWindow *window) const;
    Q_INVOKABLE void offerWindowMenu(int localX, int localY) const;
    bool active() const { return m_options.active; }
    bool offscreen() const;
    QStringList files() const { return m_options.files; }
    QString find() const { return m_options.find; }
    QString sidebar() const { return m_options.sidebar; }
    bool markup() const { return m_options.markup; }
    QString settings() const { return m_options.settings; }
    qreal zoom() const { return m_options.zoom; }
    int revision() const { return m_revision; }

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    Q_INVOKABLE void shown(QQuickWindow *window);
    Q_INVOKABLE void activate(QQuickWindow *window);
    Q_INVOKABLE void copy(const QString &text);
    bool clipboardHasImage() const;
    Q_INVOKABLE bool newFromClipboard();
    // A picture to the clipboard, turned as it shows; `part` of it (in
    // its pixels as shown) when one is selected (rect, ellipse, or lasso).
    Q_INVOKABLE void copyPicture(const QUrl &file, int quarterTurns, const QRectF &part = QRectF(), bool inverted = false, const QString &shape = QStringLiteral("rect"), const QVariantList &points = {});
    Q_INVOKABLE bool clearSelection(const QUrl &file, int quarterTurns, const QRectF &part, bool inverted = false, const QString &shape = QStringLiteral("rect"), const QVariantList &points = {});
    Q_INVOKABLE bool instantAlpha(const QUrl &file, int quarterTurns, int seedX, int seedY, int tolerance);
    // Tools' changes to a picture (edits.h keeps the changed picture until
    // it is saved). Each takes the quarter turns the view shows it by and
    // makes them part of the picture: the view then shows it unturned.
    // `part` and the sizes are in the picture's pixels as shown. False
    // when the picture can't be read.
    Q_INVOKABLE bool crop(const QUrl &file, int quarterTurns, const QRectF &part, const QString &shape = QStringLiteral("rect"), const QVariantList &points = {});
    Q_INVOKABLE bool resize(const QUrl &file, int quarterTurns, int width, int height, double dpi = 0, bool resample = true);
    Q_INVOKABLE int imageDpi(const QUrl &file) const;
    Q_INVOKABLE qint64 fileSize(const QUrl &file) const;
    // Content/mtime fingerprint of `file` on disk ("missing" if absent) so
    // PreviewWindow detects external edits or deletions before overwriting.
    Q_INVOKABLE QString fileStamp(const QUrl &file) const;
    Q_INVOKABLE QString canonicalUrl(const QUrl &file) const;
    Q_INVOKABLE bool flip(const QUrl &file, int quarterTurns, bool sideways);
    // Tools ▸ Remove Background (⇧⌘K): edge-seeded perceptual cutout with soft border feathering.
    Q_INVOKABLE bool removeBackground(const QUrl &file, int quarterTurns);
    // Tools ▸ Copy Subject: lifts foreground cutout as a transparent PNG to the clipboard without altering the document.
    Q_INVOKABLE bool copySubject(const QUrl &file, int quarterTurns);
    // Tools ▸ Copy Live Text: OCRs text in the picture via local tesseract and copies it to the clipboard.
    Q_INVOKABLE QString copyLiveText(const QUrl &file, int quarterTurns);
    // Tools ▸ Adjust Color…: apply live color/levels/sharpness adjustments to the
    // picture (`commitStep == true` on the first change of a session pushes one Undo step).
    Q_INVOKABLE bool adjustColor(const QUrl &file, int quarterTurns, const QVariantMap &params, bool commitStep);
    // Compute 64-bin normalized R/G/B histograms for the active picture.
    Q_INVOKABLE QVariantMap colorHistogram(const QUrl &file) const;
    // Tools ▸ Assign Profile…: assign a ColorSync / ICC QColorSpace to the picture.
    Q_INVOKABLE bool assignProfile(const QUrl &file, int quarterTurns, const QString &profileName);
    Q_INVOKABLE QString colorProfile(const QUrl &file) const;
    Q_INVOKABLE QString displayProfileName(const QString &profileName) const;
    // Markup's marks drawn into the picture, in order (qml/markup.mjs
    // says what a mark is and how it is drawn; this draws the same). Words
    // are set in `family`.
    Q_INVOKABLE bool draw(const QUrl &file, int quarterTurns, const QVariantList &marks, const QString &family);
    // Whether it has changes that Save would write; what an Image shows
    // it by (read again with `revision`); whether its kind can be changed
    // at all (not a drawing: an SVG stays lines).
    Q_INVOKABLE bool edited(const QUrl &file) const;
    Q_INVOKABLE QUrl shownAs(const QUrl &file) const;
    // Save: the picture as it stands written over its file, in the file's
    // own kind (a JPEG that was only turned is turned as it is, by
    // jpegtran, nothing lost). Says so itself when it can't. Revert: the
    // changes let go.
    Q_INVOKABLE bool save(const QUrl &file, int quarterTurns);
    Q_INVOKABLE bool revert(const QUrl &file, bool forceDrop = false);
    // Undo: the picture as it was before its last change.
    Q_INVOKABLE bool undo(const QUrl &file);
    Q_INVOKABLE bool redo(const QUrl &file);
    // Whether the file is a PDF (by what it holds, not its name).
    Q_INVOKABLE bool isPdf(const QUrl &file) const;
    // Pictures as a PDF to print, a page each, as large as the paper
    // (its size in points) takes whole, a quarter inch in from its edges.
    Q_INVOKABLE bool picturesPdf(const QVariantList &files, const QUrl &target, const QSizeF &paper) const;
    // A picture's size as it shows (turned as its camera says); empty when
    // the file isn't a picture that can be read.
    Q_INVOKABLE QSize imageSize(const QUrl &file) const;
    // Tools ▸ Show Inspector, for a picture (info.h): General Info's rows,
    // [label, value] each with an empty one for a rule, and More Info's
    // groups, [{title, rows}].
    Q_INVOKABLE QVariantList info(const QUrl &file) const;
    Q_INVOKABLE QVariantList moreInfo(const QUrl &file) const;
    // The name a window shows for the file.
    Q_INVOKABLE QString name(const QUrl &file) const;
    // The Open panel (the desktop's, through the portal): openRequested with
    // what was chosen, or chooseCancelled.
    Q_INVOKABLE void chooseFiles();
    QVariantList recents() const;
    Q_INVOKABLE void noteRecent(const QStringList &files);
    Q_INVOKABLE void clearRecents();
    // The documents open when the session ended are open again at the
    // next login (../kit/resume.h): a window closing asks `leaving`, and
    // if the session is (and its windows are wanted back), has its
    // documents kept; `takeKept` at the start
    // is the windows kept, each a list of URLs, and forgets them.
    // The name KWin keeps a document's window's place and size under
    // (../kit/placing.h): the window opens where the document's last did.
    Q_INVOKABLE QString frameFor(const QString &file) const;
    Q_INVOKABLE bool leaving() const;
    Q_INVOKABLE void keep(const QStringList &files) const;
    Q_INVOKABLE QVariantList takeKept() const;
    // The kinds of picture Export can write here, of jpeg, png and tiff
    // (Qt's plugins for them are installed).
    Q_INVOKABLE QStringList exportFormats() const;
    // File > Export: what a window shows written as another kind of file.
    // A picture (turned `quarterTurns`) as a picture or a PDF of one page
    // its size; a PDF copied as it is, or its page `page` (from 0) as a
    // picture, as a Mac's Preview makes one. `options` is what the sheet
    // chose: `quality` (a JPEG's, 0 to 1; 0.85 unsaid), `alpha` (false: a
    // PNG or TIFF with nothing see-through), `compression` ("lzw": a
    // TIFF's) and `resolution` (a PDF's page, pixels to the inch; 150
    // unsaid). Says so itself when it can't, and returns whether it could.
    Q_INVOKABLE bool exportAs(const QUrl &source, int page, int quarterTurns, const QUrl &target, const QString &format, const QVariantMap &options = {});
    // Whether a picture has anything see-through to keep.
    Q_INVOKABLE bool hasAlpha(const QUrl &file) const;
    // How large the file Export would write is: asked with the same words,
    // answered by exportMeasured with the number given back here (only the
    // newest asking is answered; -1 bytes when it can't be written).
    // forgetExport lets go of the picture kept between askings.
    Q_INVOKABLE int measureExport(const QUrl &source, int page, int quarterTurns, const QString &format, const QVariantMap &options);
    Q_INVOKABLE void forgetExport();
    // Moves or renames a file on disk; returns "" on success or an error message.
    Q_INVOKABLE QString relocate(const QUrl &from, const QUrl &to) const;
    // File ▸ Duplicate: copies the file beside itself as "<name> copy.<ext>" and returns its URL.
    Q_INVOKABLE QUrl duplicateFile(const QUrl &source) const;
    // File ▸ Move to Trash: moves the file to the system Trash.
    Q_INVOKABLE bool moveToTrash(const QUrl &file) const;
    // Reveals a document in Files (File ▸ Show in Files).
    Q_INVOKABLE void reveal(const QUrl &file) const;
    // Set Desktop Picture: updates Ambrosia's live wallpaper in settings.json.
    Q_INVOKABLE bool setDesktopPicture(const QUrl &file) const;
    // File ▸ Share: Mail, Messages, Notes, Add to Photos.
    Q_INVOKABLE void share(const QString &target, const QUrl &file) const;
    // File ▸ Take Screenshot: region, window, or screen via Ambrosia shell.
    Q_INVOKABLE void takeScreenshot(const QString &mode) const;
    bool speaking() const { return m_speech.speaking(); }
    Q_INVOKABLE bool speak(const QString &text) { return m_speech.speak(text); }
    Q_INVOKABLE void stopSpeaking() { m_speech.stop(); }

    // A URL for each argument: a path (taken from the folder the app was
    // started in) or a URL already.
    static QStringList urls(const QStringList &arguments);

public Q_SLOTS:
    // A second launch hands its files (and its activation token) over.
    Q_SCRIPTABLE void Open(const QStringList &files, const QString &token);
    // Same as Open, with the Markup toolbar shown immediately (e.g., clicking a screenshot thumbnail).
    Q_SCRIPTABLE void OpenMarkup(const QStringList &files, const QString &token);

Q_SIGNALS:
    void appearanceChanged();
    void openRequested(const QStringList &files);
    void openMarkupRequested(const QStringList &files);
    void chooseCancelled();
    void recentsChanged();
    void recentsCorrupt(const QString &path);
    void exportMeasured(int asked, qint64 bytes);
    void pictureChanged();
    void clipboardChanged();
    void speakingChanged();

private:
    QQmlEngine *m_engine = nullptr;
    // The picture Export's size is worked out from, kept between askings
    // and shared with the thread that writes it; the newest asking.
    struct Measured {
        QMutex lock;
        QString key;
        QImage picture;
    };
    std::shared_ptr<Measured> m_measured = std::make_shared<Measured>();
    std::atomic<int> m_measure = 0;
    static App *s_instance;
    Options m_options;
    bool m_grabbed = false;
    int m_revision = 0;
    // The changed picture in the store, the view told.
    bool change(const QUrl &file, int quarterTurns, const std::function<QImage(const QImage &)> &how);
    bool m_choosing = false;
    bool m_recentsCorruptWarned = false;
    KitSpeech m_speech{this, [this](bool) { Q_EMIT speakingChanged(); }};
};
