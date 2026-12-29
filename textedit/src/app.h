#pragma once

#include "../../kit/clock.h"
#include "../../kit/speech.h"

#include <QVariantList>
#include <QColor>
#include <QObject>
#include <QProcess>
#include <QQuickImageProvider>
#include <QQuickWindow>
#include <QStringList>
#include <QUrl>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

// What the windows can't do from QML: the system's appearance, each
// window's shadow (KWin draws it), reading and writing files, the fonts
// there are, the Open and Save panels, and files handed over by a second
// launch.
class App : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.TextEdit")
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
    // The files asked for on the command line, as URLs.
    Q_PROPERTY(QStringList files READ files CONSTANT)
    // A new document starts as plain text (--plain).
    Q_PROPERTY(bool plain READ plain CONSTANT)
    // For grabs: open with the Find bar showing this.
    Q_PROPERTY(QString find READ find CONSTANT)
    // For grabs: open the Settings window on "new" or "opensave".
    Q_PROPERTY(QString settings READ settings CONSTANT)
    // The font families installed, for the format bar.
    Q_PROPERTY(QStringList families READ families CONSTANT)
    // File ▸ Open Recent: the documents last opened or saved, newest
    // first, each { url, name } (../kit/recents.h); two of one name say
    // their folders too, as a Mac's menu does.
    Q_PROPERTY(QVariantList recents READ recents NOTIFY recentsChanged)
    // Edit ▸ Speech: whether TextEdit is currently speaking text aloud.
    Q_PROPERTY(bool speaking READ speaking NOTIFY speakingChanged)
    Q_PROPERTY(bool hour24 READ hour24 NOTIFY clockChanged)

public:
    struct Options {
        QStringList files;
        QString appearance; // "light" or "dark" forces it
        QString grab;       // save the first window to this PNG once shown, then quit
        QString find;
        QString settings;
        bool active = false;
        bool plain = false;
    };

    explicit App(const Options &options);
    ~App() override;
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
    bool plain() const { return m_options.plain; }
    QStringList files() const { return m_options.files; }
    QString find() const { return m_options.find; }
    QString settings() const { return m_options.settings; }
    QStringList families() const;
    QVariantList recents() const;
    bool speaking() const { return m_speech.speaking(); }
    bool hour24() const { return kitClock24(); }
    Q_INVOKABLE bool speak(const QString &text) { return m_speech.speak(text); }
    Q_INVOKABLE void stopSpeaking() { m_speech.stop(); }
    Q_INVOKABLE void noteRecent(const QUrl &file);
    Q_INVOKABLE void clearRecents();
    // A web page's pictures, fetched for a document to hold: each address
    // (a file's, or a data: one; none is fetched from the network) is put
    // in a folder under a name of its own. { folder, names }: the folder
    // as a URL, and each address's name there, empty for what is no
    // picture or isn't there.
    Q_INVOKABLE QVariantMap pictures(const QStringList &sources) const;

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    Q_INVOKABLE void shown(QQuickWindow *window);
    Q_INVOKABLE void activate(QQuickWindow *window);
    // The name a window shows for the file, and its kind's icon.
    Q_INVOKABLE QString name(const QUrl &file) const;
    Q_INVOKABLE QString iconName(const QUrl &file) const;
    Q_INVOKABLE QString canonicalUrl(const QUrl &file) const;
    // Content/mtime fingerprint of `file` on disk ("missing" if absent) so
    // EditorWindow detects external edits or deletions before overwriting.
    Q_INVOKABLE QString fileStamp(const QUrl &file) const;
    // A file's contents: { ok, rtf, text, error, package }. An RTF file's
    // text is its bytes, one to a character (rtf.mjs reads them); any
    // other file is read as UTF-8 (or UTF-16 by its mark), as Latin-1 when
    // it isn't. A folder (an .rtfd, rich text with the files it holds
    // beside it) is read from its TXT.rtf, and `package` says so. A Word
    // document (.docx, a zip) comes as { ok, docx, parts, media }: its
    // XML parts for docx.mjs, and the folder its pictures were put in;
    // an OpenDocument text (.odt) the same way, `odt` in `docx`'s place.
    Q_INVOKABLE QVariantMap read(const QUrl &file, const QString &encoding = QString()) const;
    // Writes it whole or not at all; what went wrong, or nothing.
    // `bytes`: a character to a byte (RTF); otherwise as UTF-8.
    Q_INVOKABLE QString write(const QUrl &file, const QString &text, bool bytes, const QString &encoding = QString()) const;
    // Bytes (a character each) of a Windows code page as text; empty when
    // the page isn't known.
    Q_INVOKABLE QString decode(int codepage, const QString &bytes) const;
    // The installed family a document's font name means: itself, or the
    // one that is the same but for spaces and case ("JetBrainsMono").
    Q_INVOKABLE QString family(const QString &asked) const;
    // A family's styles ("Regular", "Bold Italic"…), and what one is:
    // { weight, italic }.
    Q_INVOKABLE QStringList styles(const QString &family) const;
    Q_INVOKABLE QVariantMap style(const QString &family, const QString &style) const;
    // The Open panel (the desktop's, through the portal): openRequested
    // with what was chosen.
    Q_INVOKABLE void chooseFiles();
    // Edit ▸ Attach Files…: the Open panel for any files;
    // `attachmentsChosen` with them and the window that asked.
    Q_INVOKABLE void chooseAttachments(QQuickWindow *asker);
    // Whether a document's place is an .rtfd's, and that place for a
    // document that is to become one: beside it, under a name not taken.
    Q_INVOKABLE bool isPackage(const QUrl &file) const;
    Q_INVOKABLE QUrl packageFor(const QUrl &file) const;
    // A link's address opened by whatever the system has for it, and
    // text put on the clipboard (Copy Link).
    Q_INVOKABLE void openLink(const QString &link) const;
    Q_INVOKABLE void copyText(const QString &text) const;
    Q_INVOKABLE void copyLink(const QString &url, const QString &label = QString()) const;
    // A document's old file put out of the way once it is saved as an
    // .rtfd in its stead (to the Trash, where it can be had back). Returns
    // false and leaves the file untouched if moving to Trash fails.
    Q_INVOKABLE bool discard(const QUrl &file) const;
    // Moves or renames a saved document (or .rtfd package); returns "" on success or an error message.
    Q_INVOKABLE QString relocate(const QUrl &from, const QUrl &to) const;
    // File ▸ Move to Trash: moves a saved document (or .rtfd bundle) to the system Trash.
    Q_INVOKABLE bool moveToTrash(const QUrl &file) const;
    // Reveals a saved document in Files (File ▸ Show in Files).
    Q_INVOKABLE void reveal(const QUrl &file) const;
    // File ▸ Share: Mail, Messages, Notes.
    Q_INVOKABLE void shareFile(const QString &target, const QUrl &file) const;
    Q_INVOKABLE void shareText(const QString &target, const QString &title, const QString &body) const;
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

    // A URL for each argument: a path (taken from the folder the app was
    // started in) or a URL already.
    static QStringList urls(const QStringList &arguments);

public Q_SLOTS:
    // A second launch hands its files (and its activation token) over.
    Q_SCRIPTABLE void Open(const QStringList &files, const QString &token);
    Q_SCRIPTABLE void OpenNew(const QString &token);

Q_SIGNALS:
    void clockChanged();
    void appearanceChanged();
    void openRequested(const QStringList &files);
    void newDocumentRequested();
    void attachmentsChosen(const QStringList &files, QQuickWindow *asker);
    // A second launch with nothing to open: come to the front.
    void raiseRequested();
    void recentsChanged();
    void recentsCorrupt(const QString &path);
    void speakingChanged();

private:
    static App *s_instance;
    Options m_options;
    bool m_grabbed = false;
    bool m_choosing = false;
    bool m_recentsCorruptWarned = false;
    KitSpeech m_speech{this, [this](bool) { Q_EMIT speakingChanged(); }};
    mutable QStringList m_families;
};

// image://icon/NAME: an icon of the icon theme, for the document's icon in
// the title bar.
class Icons : public QQuickImageProvider
{
public:
    Icons();
    QPixmap requestPixmap(const QString &id, QSize *size, const QSize &requestedSize) override;
};
