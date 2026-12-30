#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QStringList>
#include <QTimer>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

// Where the notes are kept: a directory (~/.local/share/ambrosia/notes, or
// --store) holding one directory for each folder, "Notes" always among
// them, and ".deleted" for what waits to be removed for good; in each, a
// note is a Markdown file named for when it was made. This only reads and
// writes: what a file says and where a note belongs is notes.mjs's. It
// watches the directories and says `changed` a moment after anything in
// them was made, renamed or removed (by Notes or by another program: the
// window compares what `stamps` says with what it lists).
class Store : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString root READ root CONSTANT)
    // Where the notes' pictures are kept: one directory for them all
    // (".attachments", which is no folder), each file named for what is in
    // it, so a note is moved without moving them.
    Q_PROPERTY(QString attachments READ attachments CONSTANT)

public:
    explicit Store(const QString &root);
    static Store *create(QQmlEngine *, QJSEngine *);

    QString root() const { return m_root; }
    QString attachments() const { return m_root + QStringLiteral("/.attachments"); }

    // The folders' names (".deleted" among them when it is there).
    Q_INVOKABLE QStringList folders() const;
    // Every note: { folder, id, text, stamp } (when its file last changed,
    // in milliseconds).
    Q_INVOKABLE QVariantList read() const;
    // Fast-path startup summary list: parses simple plain/heading/checklist notes
    // natively in C++ and sets `fallback: true` + `text` for complex Markdown notes
    // so notes.mjs can parse those with 100% parity.
    Q_INVOKABLE QVariantList readSummaries() const;
    // Ultra-fast startup summary payload as a single compact JSON array string,
    // avoiding 100k+ QVariantMap/QVariant crossings over the QML/V4 bridge.
    Q_INVOKABLE QString readSummariesJson() const;
    // Every note without its text: { folder, id, stamp }.
    Q_INVOKABLE QVariantList stamps() const;
    // When a note's file last changed; 0 when it isn't there.
    Q_INVOKABLE double stampOf(const QString &folder, const QString &id) const;
    // One of them: { text, stamp }, or nothing when it isn't there.
    Q_INVOKABLE QVariantMap one(const QString &folder, const QString &id) const;
    Q_INVOKABLE bool write(const QString &folder, const QString &id, const QString &text);
    Q_INVOKABLE bool move(const QString &id, const QString &from, const QString &to);
    Q_INVOKABLE bool remove(const QString &folder, const QString &id);
    Q_INVOKABLE bool createFolder(const QString &name);
    Q_INVOKABLE bool renameFolder(const QString &from, const QString &to);
    // Only one with no notes left in it.
    Q_INVOKABLE bool removeFolder(const QString &name);
    // The pictures no note shows any more are removed (those put there
    // more than a day ago: an Undo may yet want a newer one back).
    Q_INVOKABLE int prune(const QStringList &used);
    // Persisted Smart Folder definitions (.smart-folders.json).
    Q_INVOKABLE QVariantList smartFolders() const;
    Q_INVOKABLE bool saveSmartFolders(const QVariantList &list);
    // Locked note authenticated encryption (PBKDF2-HMAC-SHA256 + ChaCha20-Poly1305).
    Q_INVOKABLE QString encryptNote(const QString &plaintext, const QString &password) const;
    Q_INVOKABLE QVariantMap decryptNote(const QString &payload, const QString &password) const;
    // File ▸ Export as Markdown… & File ▸ Import to Notes…
    Q_INVOKABLE bool writeExternalFile(const QUrl &target, const QString &text) const;
    Q_INVOKABLE QVariantMap readExternalFile(const QString &path) const;

Q_SIGNALS:
    void changed();

private:
    void watch();
    QString dir(const QString &folder) const;
    QString file(const QString &folder, const QString &id) const;

    static Store *s_instance;
    QString m_root;
    QFileSystemWatcher m_watcher;
    QTimer m_settled;
};
