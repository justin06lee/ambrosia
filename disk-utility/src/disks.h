#pragma once

#include <QDBusMessage>
#include <QElapsedTimer>
#include <QObject>
#include <QSet>
#include <QStringList>
#include <QTimer>
#include <QUrl>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

#include <atomic>
#include <functional>
#include <memory>

class QQmlEngine;
class QJSEngine;

// The computer's disks, read from UDisks2 on the system bus and handed to
// QML as plain maps (qml/disks.mjs makes the sidebar, the pages and the
// rules of them); and what Disk Utility does to them, each through
// UDisks2's own method, so each asks for a password by polkit exactly when
// UDisks2's rules say so. Nothing here runs as root.
class Disks : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    // Every block device: { path, device, drive, size, usage, type,
    // version, label, uuid, readOnly, hintIgnore, backing, filesystem,
    // mounts, total, free, available, mountedReadOnly, partitioned, table,
    // partition, number, partName, partType, partTable, offset, container,
    // loop, backingFile, encrypted, cleartext, swapActive, held }.
    Q_PROPERTY(QVariantList blocks READ blocks NOTIFY changed)
    // Every drive: { path, model, vendor, serial, revision, size, bus,
    // removable, mediaRemovable, ejectable, canPowerOff, optical, rotation,
    // mediaAvailable, smart: verified | failing | unsupported }.
    Q_PROPERTY(QVariantList drives READ drives NOTIFY changed)
    // The file systems UDisks2 can make here, and those it can check (the
    // tools for them are installed).
    Q_PROPERTY(QStringList formats READ formats NOTIFY toolsChanged)
    Q_PROPERTY(QStringList checkable READ checkable NOTIFY toolsChanged)
    // The disks have been read once.
    Q_PROPERTY(bool ready READ ready NOTIFY changed)
    // UDisks2 answered: without it there is nothing to show.
    Q_PROPERTY(bool available READ available NOTIFY changed)
    // The system's own name and version (os-release), said of the volume
    // it runs from.
    Q_PROPERTY(QString system READ system CONSTANT)

public:
    explicit Disks(QObject *parent = nullptr);
    ~Disks() override;
    static Disks *create(QQmlEngine *, QJSEngine *);
    static Disks *instance();

    QVariantList blocks() const { return m_blocks; }
    QVariantList drives() const { return m_drives; }
    QStringList formats() const { return m_formats; }
    QStringList checkable() const { return m_checkable; }
    bool ready() const { return m_ready; }
    bool available() const { return m_available; }
    QString system() const;

    // Read the disks again (the room on each changes without a word from
    // UDisks2).
    Q_INVOKABLE void refresh();
    // Mount these file systems (block paths).
    Q_INVOKABLE void mount(const QStringList &filesystems);
    // Unmount these file systems, then lock these encrypted blocks.
    Q_INVOKABLE void unmount(const QStringList &filesystems, const QStringList &lock);
    // Open an encrypted block with its password and mount what is inside.
    Q_INVOKABLE void unlock(const QString &block, const QString &passphrase);
    // Change the LUKS passphrase on an encrypted block via UDisks2 Encrypted.ChangePassphrase.
    Q_INVOKABLE void changePassphrase(const QString &block, const QString &oldPassphrase, const QString &newPassphrase);
    // Unmount and lock as above, then let the disk go: `how` is "loop" (a
    // disk image: its loop device, `disk`, is taken down), "off" (the
    // drive is powered off) or "eject" (its medium comes out).
    Q_INVOKABLE void eject(const QStringList &filesystems, const QStringList &lock, const QString &disk, const QString &drive, const QString &how);
    // Check a file system and repair it if it needs it; `mounted` ones are
    // unmounted for it and mounted again after.
    Q_INVOKABLE void firstAid(const QString &filesystem, bool mounted);
    // Erase a block: a new file system of `format` named `name` on it, or,
    // with a `scheme` (gpt or dos), a new partition map with one such
    // volume over the whole of it. `securityLevel > 0` requests zero-overwrite;
    // non-empty `passphrase` creates a LUKS2 encrypted container first.
    Q_INVOKABLE void erase(const QString &block, const QStringList &filesystems, const QStringList &lock, const QString &format, const QString &name, const QString &scheme, int securityLevel = 0, const QString &passphrase = QString());
    // Repartition a whole disk via UDisks2: unmounts/locks existing volumes,
    // writes a `gpt`/`dos` table, and sequentially creates & formats `specs`
    // (`[{ name, format, offset, size }]`).
    Q_INVOKABLE void partition(const QString &block, const QStringList &filesystems, const QStringList &lock, const QString &scheme, const QVariantList &specs);
    // Block-level restore to `targetBlock` from a local image file or another
    // UDisks2 block path (polkit-authenticated via OpenForRestore / OpenForBackup).
    Q_INVOKABLE void restore(const QString &targetBlock, const QStringList &filesystems, const QStringList &lock, const QString &sourcePath);
    // Create a raw disk image (.img) from an existing UDisks2 disk or volume
    // via OpenForBackup, streaming asynchronously with live progress.
    Q_INVOKABLE void imageFromDevice(const QString &sourceBlock, const QString &targetPath);
    // Open a disk image file: a loop device over it, its volumes mounted.
    Q_INVOKABLE void attach(const QUrl &file);
    // Give a file system another name. A mounted one is unmounted for it
    // and mounted again after, so it is found under its new name.
    Q_INVOKABLE void rename(const QString &filesystem, bool mounted, const QString &label);
    // Make a disk image: a file of `bytes` at `path` (written over if it is
    // there), opened as attach() opens one and erased as erase() erases.
    // The file is taken away again if it comes to nothing.
    Q_INVOKABLE void newImage(const QString &path, double bytes, const QString &format, const QString &name, const QString &scheme, const QString &passphrase = QString());
    // Create a disk image populated from an existing folder (ISO for read-only/
    // DVD/CD master, SquashFS/zstd for compressed, ext4 image for read/write).
    Q_INVOKABLE void imageFromFolder(const QString &folder, const QString &targetPath, const QString &format);
    // Resize an existing writable disk image file (growing ext2/3/4 when unmounted).
    Q_INVOKABLE void resizeImage(const QString &backingPath, double newBytes);
    // Convert a disk image between compressed (.zst/.gz), read/write (.img),
    // and read-only / DVD/CD master (.iso / read-only .img).
    Q_INVOKABLE void convertImage(const QString &sourcePath, const QString &targetPath, const QString &targetFormat);
    // Verify a disk image's readability, format signature, and SHA-256 checksum
    // asynchronously (Images ▸ Verify… and Images ▸ Scan Image for Restore…).
    Q_INVOKABLE void verifyImage(const QString &sourcePath, bool scanForRestore = false);
    // The room left where a file in this folder would be saved, in bytes;
    // -1 when it can't be told.
    Q_INVOKABLE double roomIn(const QString &folder) const;
    // Lists real Btrfs/ZFS snapshots on a mounted volume (View ▸ Show APFS Snapshots).
    Q_INVOKABLE QVariantList listSnapshots(const QString &mountPoint) const;

Q_SIGNALS:
    void changed();
    void toolsChanged();
    // Mounting, unmounting, ejecting or attaching didn't work: `what` is
    // the verb, `code` busy, denied or other (a password prompt dismissed
    // says nothing), `detail` UDisks2's own words.
    void failed(const QString &what, const QString &code, const QString &detail);
    void unlockDone(const QString &block, bool ok, const QString &code, const QString &detail);
    void changePasswordDone(bool ok, const QString &code, const QString &detail);
    void firstAidLine(const QString &line);
    void firstAidDone(bool ok, const QString &code, const QString &detail);
    void eraseDone(bool ok, const QString &code, const QString &detail);
    void renameDone(bool ok, const QString &code, const QString &detail);
    // `step` says how far it got when it failed: file, attach or format.
    void imageDone(bool ok, const QString &step, const QString &code, const QString &detail);
    void imageOpLine(const QString &line);
    void imageOpDone(bool ok, const QString &detail);
    void attached(const QString &block);

private:
    struct Step {
        QString path;
        QString interface;
        QString method;
        QVariantList arguments;
    };
    using Done = std::function<void(bool ok, const QString &code, const QString &detail, const QDBusMessage &last)>;
    using Made = std::function<void(bool ok, const QString &code, const QString &detail)>;

    void load();
    void parsed(const QDBusMessage &reply);
    void readTools();
    void call(const Step &step, std::function<void(const QDBusMessage &)> then);
    void run(QList<Step> steps, Done done);
    void mountNew();
    void make(const QString &block, const QStringList &filesystems, const QStringList &lock, const QString &format, const QString &name, const QString &scheme, Made made, int securityLevel = 0, const QString &passphrase = QString());
    void streamFds(int srcFd, int dstFd, qint64 totalBytes, const QString &cleanupPathOnFail, const QString &renameToOnSuccess = QString());
    static QList<Step> letGo(const QStringList &filesystems, const QStringList &lock);
    static QString codeOf(const QDBusMessage &reply);

    static Disks *s_instance;
    QVariantList m_blocks;
    QVariantList m_drives;
    QStringList m_formats;
    QStringList m_checkable;
    QTimer m_later;
    bool m_ready = false;
    bool m_available = false;
    bool m_loading = false;
    bool m_again = false;
    // A disk image just attached: its volumes are mounted as they appear,
    // for a few seconds.
    QString m_fresh;
    QElapsedTimer m_freshSince;
    QSet<QString> m_freshAsked;
    std::shared_ptr<std::atomic_bool> m_alive = std::make_shared<std::atomic_bool>(true);
};
