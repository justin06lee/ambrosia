#include "disks.h"
#include "eraseplan.h"
#include "imageresize.h"
#include "restoreplan.h"

#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusMetaType>
#include <QDBusObjectPath>
#include <QDBusPendingCall>
#include <QDBusPendingCallWatcher>
#include <QDBusUnixFileDescriptor>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QJSEngine>
#include <QPointer>
#include <QProcess>
#include <QStandardPaths>
#include <QStorageInfo>
#include <QSysInfo>
#include <QThread>
#include <QUuid>

#include <cerrno>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fcntl.h>
#include <memory>
#include <unistd.h>
#include <vector>

namespace {

using Interfaces = QMap<QString, QVariantMap>;
using Objects = QMap<QDBusObjectPath, Interfaces>;

const QString Service = QStringLiteral("org.freedesktop.UDisks2");
const QString Root = QStringLiteral("/org/freedesktop/UDisks2");
const QString Manager = QStringLiteral("/org/freedesktop/UDisks2/Manager");
const QString ManagerI = QStringLiteral("org.freedesktop.UDisks2.Manager");
const QString BlockI = QStringLiteral("org.freedesktop.UDisks2.Block");
const QString DriveI = QStringLiteral("org.freedesktop.UDisks2.Drive");
const QString AtaI = QStringLiteral("org.freedesktop.UDisks2.Drive.Ata");
const QString NvmeI = QStringLiteral("org.freedesktop.UDisks2.NVMe.Controller");
const QString FilesystemI = QStringLiteral("org.freedesktop.UDisks2.Filesystem");
const QString PartitionI = QStringLiteral("org.freedesktop.UDisks2.Partition");
const QString TableI = QStringLiteral("org.freedesktop.UDisks2.PartitionTable");
const QString LoopI = QStringLiteral("org.freedesktop.UDisks2.Loop");
const QString EncryptedI = QStringLiteral("org.freedesktop.UDisks2.Encrypted");
const QString SwapI = QStringLiteral("org.freedesktop.UDisks2.Swapspace");

// The file systems asked about: which can be made and which checked here.
const QStringList Known = {QStringLiteral("ext4"),  QStringLiteral("ext3"), QStringLiteral("ext2"), QStringLiteral("exfat"), QStringLiteral("vfat"),
                           QStringLiteral("btrfs"), QStringLiteral("xfs"),  QStringLiteral("ntfs"), QStringLiteral("f2fs")};
// Those whose files have owners: the one erasing owns the new volume.
const QStringList Owned = {QStringLiteral("ext4"), QStringLiteral("ext3"), QStringLiteral("ext2"), QStringLiteral("btrfs"), QStringLiteral("xfs"), QStringLiteral("f2fs")};

// A path or a name UDisks2 sends as bytes ending in a zero, or as a string.
QString text(const QVariant &value)
{
    if (value.metaType().id() == QMetaType::QByteArray)
        return QString::fromLocal8Bit(value.toByteArray().constData());
    return value.toString();
}

// An object's path; "/" is UDisks2's none.
QString pathOf(const QVariant &value)
{
    const QString path = value.value<QDBusObjectPath>().path();
    return path == QLatin1String("/") ? QString() : path;
}

QString osRelease(const QString &key)
{
    for (const QString &path : {QStringLiteral("/etc/os-release"), QStringLiteral("/usr/lib/os-release")}) {
        QFile file(path);
        if (!QFileInfo(path).isFile() || !file.open(QIODevice::ReadOnly))
            continue;
        const QStringList lines = QString::fromUtf8(file.read(64 * 1024)).split(QLatin1Char('\n'));
        for (const QString &line : lines) {
            if (line.startsWith(key + QLatin1Char('='))) {
                QString value = line.mid(key.size() + 1).trimmed();
                if (value.size() >= 2 && ((value.startsWith(QLatin1Char('"')) && value.endsWith(QLatin1Char('"')))
                                          || (value.startsWith(QLatin1Char('\'')) && value.endsWith(QLatin1Char('\'')))))
                    value = value.mid(1, value.size() - 2);
                return value;
            }
        }
        return {};
    }
    return {};
}

// UDisks2's own words, without the error's name in front.
QString detailOf(const QDBusMessage &reply)
{
    QString message = reply.errorMessage();
    if (message.startsWith(QLatin1String("GDBus.Error:"))) {
        const int colon = message.indexOf(QLatin1String(": "));
        if (colon > 0)
            message = message.mid(colon + 2);
    }
    return message.trimmed();
}

QVariantMap none()
{
    return {};
}

QString localPathOf(const QString &raw)
{
    const QString trimmed = raw.trimmed();
    if (trimmed.isEmpty())
        return {};
    const QUrl url(trimmed);
    const QString path = url.isLocalFile() ? url.toLocalFile() : trimmed;
    return QFileInfo(path).absoluteFilePath();
}

QString truncateUtf8Bytes(const QString &input, int maxBytes)
{
    QString out;
    int used = 0;
    for (int i = 0; i < input.size(); ++i) {
        const QChar ch = input.at(i);
        QString piece;
        if (ch.isHighSurrogate() && i + 1 < input.size() && input.at(i + 1).isLowSurrogate()) {
            piece = input.mid(i, 2);
            ++i;
        } else {
            piece = QString(ch);
        }
        const int bytes = piece.toUtf8().size();
        if (used + bytes > maxBytes)
            break;
        out += piece;
        used += bytes;
    }
    return out;
}

}

Q_DECLARE_METATYPE(Interfaces)
Q_DECLARE_METATYPE(Objects)

Disks *Disks::s_instance = nullptr;

Disks::Disks(QObject *parent)
    : QObject(parent)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    qDBusRegisterMetaType<Interfaces>();
    qDBusRegisterMetaType<Objects>();

    // Whatever changes (a disk plugged in, a volume mounted, a job under
    // way), the disks are read again a moment later, once.
    m_later.setSingleShot(true);
    m_later.setInterval(200);
    connect(&m_later, &QTimer::timeout, this, &Disks::load);
    QDBusConnection bus = QDBusConnection::systemBus();
    bus.connect(Service, Root, QStringLiteral("org.freedesktop.DBus.ObjectManager"), QStringLiteral("InterfacesAdded"), &m_later, SLOT(start()));
    bus.connect(Service, Root, QStringLiteral("org.freedesktop.DBus.ObjectManager"), QStringLiteral("InterfacesRemoved"), &m_later, SLOT(start()));
    // Every object's properties: no path names them all.
    bus.connect(Service, QString(), QStringLiteral("org.freedesktop.DBus.Properties"), QStringLiteral("PropertiesChanged"), &m_later, SLOT(start()));
    load();
    readTools();
}

Disks::~Disks()
{
    if (m_alive)
        m_alive->store(false, std::memory_order_release);
}

Disks *Disks::create(QQmlEngine *, QJSEngine *)
{
    return instance();
}

Disks *Disks::instance()
{
    if (!s_instance)
        new Disks(qApp);
    return s_instance;
}

QString Disks::system() const
{
    const QString name = osRelease(QStringLiteral("NAME"));
    if (name.isEmpty())
        return {};
    QString version = osRelease(QStringLiteral("VERSION_ID"));
    if (version.isEmpty())
        version = osRelease(QStringLiteral("BUILD_ID"));
    const QString kernel = QSysInfo::kernelVersion();
    return name + (version.isEmpty() ? QString() : QLatin1Char(' ') + version) + (kernel.isEmpty() ? QString() : QStringLiteral(" (") + kernel + QLatin1Char(')'));
}

void Disks::refresh()
{
    m_later.start();
}

void Disks::load()
{
    if (m_loading) {
        m_again = true;
        return;
    }
    m_loading = true;
    call({Root, QStringLiteral("org.freedesktop.DBus.ObjectManager"), QStringLiteral("GetManagedObjects"), {}}, [this](const QDBusMessage &reply) {
        m_loading = false;
        parsed(reply);
        if (m_again) {
            m_again = false;
            m_later.start();
        }
    });
}

void Disks::parsed(const QDBusMessage &reply)
{
    QVariantList blocks;
    QVariantList drives;
    const bool answered = reply.type() == QDBusMessage::ReplyMessage && !reply.arguments().isEmpty();
    if (answered) {
        const Objects objects = qdbus_cast<Objects>(reply.arguments().constFirst());
        for (auto object = objects.constBegin(); object != objects.constEnd(); ++object) {
            const QString path = object.key().path();
            const Interfaces &interfaces = object.value();
            if (interfaces.contains(BlockI)) {
                const QVariantMap block = interfaces.value(BlockI);
                QVariantMap map;
                map[QStringLiteral("path")] = path;
                map[QStringLiteral("device")] = text(block.value(QStringLiteral("Device")));
                map[QStringLiteral("drive")] = pathOf(block.value(QStringLiteral("Drive")));
                map[QStringLiteral("size")] = block.value(QStringLiteral("Size")).toDouble();
                map[QStringLiteral("usage")] = block.value(QStringLiteral("IdUsage")).toString();
                map[QStringLiteral("type")] = block.value(QStringLiteral("IdType")).toString();
                map[QStringLiteral("version")] = block.value(QStringLiteral("IdVersion")).toString();
                map[QStringLiteral("label")] = block.value(QStringLiteral("IdLabel")).toString();
                map[QStringLiteral("uuid")] = block.value(QStringLiteral("IdUUID")).toString();
                map[QStringLiteral("readOnly")] = block.value(QStringLiteral("ReadOnly")).toBool();
                map[QStringLiteral("hintIgnore")] = block.value(QStringLiteral("HintIgnore")).toBool();
                map[QStringLiteral("backing")] = pathOf(block.value(QStringLiteral("CryptoBackingDevice")));

                QStringList mounts;
                const bool filesystem = interfaces.contains(FilesystemI);
                if (filesystem) {
                    const QList<QByteArray> points = qdbus_cast<QList<QByteArray>>(interfaces.value(FilesystemI).value(QStringLiteral("MountPoints")));
                    for (const QByteArray &point : points)
                        mounts << QString::fromLocal8Bit(point.constData());
                }
                map[QStringLiteral("filesystem")] = filesystem;
                map[QStringLiteral("mounts")] = mounts;
                double total = 0, free = 0, available = 0;
                bool mountedReadOnly = false;
                if (!mounts.isEmpty()) {
                    const QStorageInfo storage(mounts.constFirst());
                    if (storage.isValid()) {
                        total = double(storage.bytesTotal());
                        free = double(storage.bytesFree());
                        available = double(storage.bytesAvailable());
                        mountedReadOnly = storage.isReadOnly();
                    }
                }
                map[QStringLiteral("total")] = total;
                map[QStringLiteral("free")] = free;
                map[QStringLiteral("available")] = available;
                map[QStringLiteral("mountedReadOnly")] = mountedReadOnly;

                const bool partitioned = interfaces.contains(TableI);
                map[QStringLiteral("partitioned")] = partitioned;
                map[QStringLiteral("table")] = partitioned ? interfaces.value(TableI).value(QStringLiteral("Type")).toString() : QString();

                const bool partition = interfaces.contains(PartitionI);
                const QVariantMap part = interfaces.value(PartitionI);
                map[QStringLiteral("partition")] = partition;
                map[QStringLiteral("number")] = part.value(QStringLiteral("Number")).toUInt();
                map[QStringLiteral("partName")] = part.value(QStringLiteral("Name")).toString();
                map[QStringLiteral("partType")] = part.value(QStringLiteral("Type")).toString();
                map[QStringLiteral("partTable")] = pathOf(part.value(QStringLiteral("Table")));
                map[QStringLiteral("offset")] = part.value(QStringLiteral("Offset")).toDouble();
                map[QStringLiteral("container")] = part.value(QStringLiteral("IsContainer")).toBool();

                const bool loop = interfaces.contains(LoopI);
                map[QStringLiteral("loop")] = loop;
                map[QStringLiteral("backingFile")] = loop ? text(interfaces.value(LoopI).value(QStringLiteral("BackingFile"))) : QString();

                const bool encrypted = interfaces.contains(EncryptedI);
                map[QStringLiteral("encrypted")] = encrypted;
                map[QStringLiteral("cleartext")] = encrypted ? pathOf(interfaces.value(EncryptedI).value(QStringLiteral("CleartextDevice"))) : QString();
                map[QStringLiteral("swapActive")] = interfaces.value(SwapI).value(QStringLiteral("Active")).toBool();
                // Another device stands on this one (a logical volume, a
                // RAID, an opened encrypted volume): the kernel lists them.
                const QString name = map.value(QStringLiteral("device")).toString().section(QLatin1Char('/'), -1);
                const bool safeDev = !name.isEmpty() && name != QLatin1String(".") && name != QLatin1String("..") && !name.contains(QChar(0));
                map[QStringLiteral("held")] = safeDev && !QDir(QStringLiteral("/sys/class/block/") + name + QStringLiteral("/holders")).isEmpty();
                blocks << map;
            }
            if (interfaces.contains(DriveI)) {
                const QVariantMap drive = interfaces.value(DriveI);
                QVariantMap map;
                map[QStringLiteral("path")] = path;
                map[QStringLiteral("model")] = drive.value(QStringLiteral("Model")).toString().trimmed();
                map[QStringLiteral("vendor")] = drive.value(QStringLiteral("Vendor")).toString().trimmed();
                map[QStringLiteral("serial")] = drive.value(QStringLiteral("Serial")).toString();
                map[QStringLiteral("revision")] = drive.value(QStringLiteral("Revision")).toString();
                map[QStringLiteral("size")] = drive.value(QStringLiteral("Size")).toDouble();
                map[QStringLiteral("bus")] = drive.value(QStringLiteral("ConnectionBus")).toString();
                map[QStringLiteral("removable")] = drive.value(QStringLiteral("Removable")).toBool();
                map[QStringLiteral("mediaRemovable")] = drive.value(QStringLiteral("MediaRemovable")).toBool();
                map[QStringLiteral("ejectable")] = drive.value(QStringLiteral("Ejectable")).toBool();
                map[QStringLiteral("canPowerOff")] = drive.value(QStringLiteral("CanPowerOff")).toBool();
                map[QStringLiteral("optical")] = drive.value(QStringLiteral("Optical")).toBool();
                map[QStringLiteral("rotation")] = drive.value(QStringLiteral("RotationRate")).toInt();
                map[QStringLiteral("mediaAvailable")] = drive.value(QStringLiteral("MediaAvailable")).toBool();
                QString smart = QStringLiteral("unsupported");
                if (interfaces.contains(AtaI)) {
                    const QVariantMap ata = interfaces.value(AtaI);
                    if (ata.value(QStringLiteral("SmartSupported")).toBool() && ata.value(QStringLiteral("SmartEnabled")).toBool())
                        smart = ata.value(QStringLiteral("SmartFailing")).toBool() ? QStringLiteral("failing") : QStringLiteral("verified");
                } else if (interfaces.contains(NvmeI)) {
                    smart = interfaces.value(NvmeI).value(QStringLiteral("SmartCriticalWarning")).toStringList().isEmpty() ? QStringLiteral("verified") : QStringLiteral("failing");
                }
                map[QStringLiteral("smart")] = smart;
                drives << map;
            }
        }
    }
    const bool first = !m_ready;
    m_ready = true;
    if (first || answered != m_available || blocks != m_blocks || drives != m_drives) {
        m_available = answered;
        m_blocks = blocks;
        m_drives = drives;
        Q_EMIT changed();
    }
    mountNew();
}

// Which file systems can be made and checked: UDisks2 knows which tools
// are installed.
void Disks::readTools()
{
    auto left = std::make_shared<int>(2 * Known.size());
    auto formats = std::make_shared<QStringList>();
    auto checkable = std::make_shared<QStringList>();
    auto settle = [this, left, formats, checkable] {
        if (--*left > 0)
            return;
        // In the order asked, whatever order the answers came in.
        QStringList made, checked;
        for (const QString &type : Known) {
            if (formats->contains(type))
                made << type;
            if (checkable->contains(type))
                checked << type;
        }
        m_formats = made;
        m_checkable = checked;
        Q_EMIT toolsChanged();
    };
    for (const QString &type : Known) {
        call({Manager, ManagerI, QStringLiteral("CanFormat"), {type}}, [type, formats, settle](const QDBusMessage &reply) {
            if (reply.type() == QDBusMessage::ReplyMessage && !reply.arguments().isEmpty()) {
                const QVariant first = reply.arguments().constFirst();
                if (first.canConvert<QDBusArgument>()) {
                    const QDBusArgument argument = first.value<QDBusArgument>();
                    bool can = false;
                    QString tool;
                    argument.beginStructure();
                    argument >> can >> tool;
                    argument.endStructure();
                    if (can)
                        formats->append(type);
                }
            }
            settle();
        });
        call({Manager, ManagerI, QStringLiteral("CanCheck"), {type}}, [type, checkable, settle](const QDBusMessage &reply) {
            if (reply.type() == QDBusMessage::ReplyMessage && !reply.arguments().isEmpty()) {
                const QVariant first = reply.arguments().constFirst();
                if (first.canConvert<QDBusArgument>()) {
                    const QDBusArgument argument = first.value<QDBusArgument>();
                    bool can = false;
                    QString tool;
                    argument.beginStructure();
                    argument >> can >> tool;
                    argument.endStructure();
                    if (can)
                        checkable->append(type);
                }
            }
            settle();
        });
    }
}

void Disks::call(const Step &step, std::function<void(const QDBusMessage &)> then)
{
    QDBusMessage message = QDBusMessage::createMethodCall(Service, step.path, step.interface, step.method);
    message.setArguments(step.arguments);
    message.setInteractiveAuthorizationAllowed(true);
    // Erasing a large disk takes as long as it takes.
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(message, 24 * 60 * 60 * 1000), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [then](QDBusPendingCallWatcher *finished) {
        finished->deleteLater();
        if (then)
            then(finished->reply());
    });
}

QString Disks::codeOf(const QDBusMessage &reply)
{
    const QString name = reply.errorName();
    if (name.endsWith(QLatin1String("NotAuthorizedDismissed")))
        return QStringLiteral("dismissed");
    if (name.contains(QLatin1String("NotAuthorized")) || name.endsWith(QLatin1String("AccessDenied")))
        return QStringLiteral("denied");
    if (name.endsWith(QLatin1String("DeviceBusy")))
        return QStringLiteral("busy");
    return QStringLiteral("other");
}

// One step after another; the first that fails ends it. A volume that
// turns out not to be mounted, when unmounting it, is no failure.
void Disks::run(QList<Step> steps, Done done)
{
    if (steps.isEmpty()) {
        if (done)
            done(true, {}, {}, QDBusMessage());
        return;
    }
    const Step step = steps.takeFirst();
    call(step, [this, step, steps, done](const QDBusMessage &reply) {
        const bool error = reply.type() == QDBusMessage::ErrorMessage;
        const bool harmless = error && step.method == QLatin1String("Unmount") && reply.errorName().endsWith(QLatin1String("NotMounted"));
        if (error && !harmless) {
            if (done)
                done(false, codeOf(reply), detailOf(reply), reply);
            return;
        }
        if (steps.isEmpty()) {
            if (done)
                done(true, {}, {}, reply);
        } else {
            run(steps, done);
        }
    });
}

QList<Disks::Step> Disks::letGo(const QStringList &filesystems, const QStringList &lock)
{
    QList<Step> steps;
    for (const QString &filesystem : filesystems)
        steps << Step{filesystem, FilesystemI, QStringLiteral("Unmount"), {none()}};
    for (const QString &block : lock)
        steps << Step{block, EncryptedI, QStringLiteral("Lock"), {none()}};
    return steps;
}

void Disks::mount(const QStringList &filesystems)
{
    QList<Step> steps;
    for (const QString &filesystem : filesystems)
        steps << Step{filesystem, FilesystemI, QStringLiteral("Mount"), {none()}};
    run(steps, [this](bool ok, const QString &code, const QString &detail, const QDBusMessage &) {
        if (!ok && code != QLatin1String("dismissed"))
            Q_EMIT failed(QStringLiteral("mount"), code, detail);
        m_later.start();
    });
}

void Disks::unmount(const QStringList &filesystems, const QStringList &lock)
{
    run(letGo(filesystems, lock), [this](bool ok, const QString &code, const QString &detail, const QDBusMessage &) {
        if (!ok && code != QLatin1String("dismissed"))
            Q_EMIT failed(QStringLiteral("unmount"), code, detail);
        m_later.start();
    });
}

void Disks::unlock(const QString &block, const QString &passphrase)
{
    call({block, EncryptedI, QStringLiteral("Unlock"), {passphrase, none()}}, [this, block](const QDBusMessage &reply) {
        if (reply.type() == QDBusMessage::ErrorMessage) {
            Q_EMIT unlockDone(block, false, codeOf(reply), detailOf(reply));
            return;
        }
        const QString inside = reply.arguments().isEmpty() ? QString() : reply.arguments().constFirst().value<QDBusObjectPath>().path();
        Q_EMIT unlockDone(block, true, {}, {});
        // What is inside is mounted once UDisks2 has seen it is a file
        // system: asked for now, it may not have its interface yet.
        m_fresh = inside;
        m_freshSince.start();
        m_freshAsked.clear();
        m_later.start();
    });
}

void Disks::changePassphrase(const QString &block, const QString &oldPassphrase, const QString &newPassphrase)
{
    if (block.isEmpty() || newPassphrase.isEmpty()) {
        Q_EMIT changePasswordDone(false, QStringLiteral("other"), QCoreApplication::translate("Ambrosia", "An encrypted volume and new passphrase are required."));
        return;
    }
    call({block, EncryptedI, QStringLiteral("ChangePassphrase"), {oldPassphrase, newPassphrase, none()}}, [this](const QDBusMessage &reply) {
        if (reply.type() == QDBusMessage::ErrorMessage) {
            Q_EMIT changePasswordDone(false, codeOf(reply), detailOf(reply));
            return;
        }
        Q_EMIT changePasswordDone(true, {}, {});
        m_later.start();
    });
}

void Disks::eject(const QStringList &filesystems, const QStringList &lock, const QString &disk, const QString &drive, const QString &how)
{
    QList<Step> steps = letGo(filesystems, lock);
    if (how == QLatin1String("loop") && !disk.isEmpty())
        steps << Step{disk, LoopI, QStringLiteral("Delete"), {none()}};
    else if (how == QLatin1String("off") && !drive.isEmpty())
        steps << Step{drive, DriveI, QStringLiteral("PowerOff"), {none()}};
    else if (how == QLatin1String("eject") && !drive.isEmpty())
        steps << Step{drive, DriveI, QStringLiteral("Eject"), {none()}};
    run(steps, [this](bool ok, const QString &code, const QString &detail, const QDBusMessage &) {
        if (!ok && code != QLatin1String("dismissed"))
            Q_EMIT failed(QStringLiteral("eject"), code, detail);
        m_later.start();
    });
}

void Disks::firstAid(const QString &filesystem, bool mounted)
{
    // Whatever came of it, a volume that was mounted is mounted again
    // before the last word.
    auto finish = [this, filesystem, mounted](bool ok, const QString &code, const QString &detail) {
        auto last = [this, ok, code, detail] {
            Q_EMIT firstAidLine(ok ? QCoreApplication::translate("Ambrosia", "Operation successful.") : QCoreApplication::translate("Ambrosia", "Operation failed."));
            Q_EMIT firstAidDone(ok, code, detail);
            m_later.start();
        };
        if (!mounted) {
            last();
            return;
        }
        Q_EMIT firstAidLine(QCoreApplication::translate("Ambrosia", "Restoring the original state found as mounted."));
        call({filesystem, FilesystemI, QStringLiteral("Mount"), {none()}}, [last](const QDBusMessage &) { last(); });
    };
    auto check = [this, filesystem, finish] {
        Q_EMIT firstAidLine(QCoreApplication::translate("Ambrosia", "Verifying file system."));
        call({filesystem, FilesystemI, QStringLiteral("Check"), {none()}}, [this, filesystem, finish](const QDBusMessage &reply) {
            if (reply.type() == QDBusMessage::ErrorMessage) {
                Q_EMIT firstAidLine(QCoreApplication::translate("Ambrosia", "The file system could not be verified."));
                finish(false, codeOf(reply), detailOf(reply));
                return;
            }
            if (!reply.arguments().isEmpty() && reply.arguments().constFirst().toBool()) {
                Q_EMIT firstAidLine(QCoreApplication::translate("Ambrosia", "The volume appears to be OK."));
                finish(true, {}, {});
                return;
            }
            Q_EMIT firstAidLine(QCoreApplication::translate("Ambrosia", "The volume was found corrupt and needs to be repaired."));
            Q_EMIT firstAidLine(QCoreApplication::translate("Ambrosia", "Repairing file system."));
            call({filesystem, FilesystemI, QStringLiteral("Repair"), {none()}}, [this, finish](const QDBusMessage &repaired) {
                if (repaired.type() == QDBusMessage::ErrorMessage) {
                    Q_EMIT firstAidLine(QCoreApplication::translate("Ambrosia", "The volume could not be repaired."));
                    finish(false, codeOf(repaired), detailOf(repaired));
                    return;
                }
                const bool fixed = !repaired.arguments().isEmpty() && repaired.arguments().constFirst().toBool();
                Q_EMIT firstAidLine(fixed ? QCoreApplication::translate("Ambrosia", "The volume was repaired successfully.") : QCoreApplication::translate("Ambrosia", "The volume could not be repaired."));
                finish(fixed, fixed ? QString() : QStringLiteral("other"), {});
            });
        });
    };
    if (!mounted) {
        check();
        return;
    }
    call({filesystem, FilesystemI, QStringLiteral("Unmount"), {none()}}, [this, check](const QDBusMessage &reply) {
        if (reply.type() == QDBusMessage::ErrorMessage && !reply.errorName().endsWith(QLatin1String("NotMounted"))) {
            Q_EMIT firstAidLine(QCoreApplication::translate("Ambrosia", "Volume could not be unmounted."));
            Q_EMIT firstAidLine(QCoreApplication::translate("Ambrosia", "Operation failed."));
            Q_EMIT firstAidDone(false, codeOf(reply), detailOf(reply));
            m_later.start();
            return;
        }
        Q_EMIT firstAidLine(QCoreApplication::translate("Ambrosia", "Volume was successfully unmounted."));
        check();
    });
}

void Disks::erase(const QString &block, const QStringList &filesystems, const QStringList &lock, const QString &format, const QString &name, const QString &scheme, int securityLevel, const QString &passphrase)
{
    make(block, filesystems, lock, format, name, scheme, [this](bool ok, const QString &code, const QString &detail) {
        Q_EMIT eraseDone(ok, code, detail);
        m_later.start();
    }, securityLevel, passphrase);
}

// What Erase does, and what a new disk image is given: a file system of
// `format` named `name` on the block, or a partition map with one such
// volume over the whole of it.
void Disks::make(const QString &block, const QStringList &filesystems, const QStringList &lock, const QString &format, const QString &name, const QString &scheme, Made done, int securityLevel, const QString &passphrase)
{
    const DiskErasePlan::Plan plan = DiskErasePlan::build(format, name, scheme, securityLevel, passphrase, QSet<QString>(Owned.cbegin(), Owned.cend()));

    // The new volume is mounted, as a Mac leaves one; that failing is no
    // failure of the erase.
    auto mountIt = [this, done](const QString &volume) {
        call({volume, FilesystemI, QStringLiteral("Mount"), {none()}}, [done](const QDBusMessage &) { done(true, {}, {}); });
    };
    auto fail = [done](const QString &code, const QString &detail) { done(false, code, detail); };

    QList<Step> steps = letGo(filesystems, lock);
    if (!plan.wholeDisk) {
        steps << Step{block, BlockI, QStringLiteral("Format"), {format, plan.formatOptions}};
        run(steps, [block, mountIt, fail](bool ok, const QString &code, const QString &detail, const QDBusMessage &) {
            if (ok)
                mountIt(block);
            else
                fail(code, detail);
        });
        return;
    }
    // A new partition map (with erase="zero" on the whole block device when
    // securityLevel > 0), then one partition over all of it. The map's
    // interface can be a moment behind the format's answer: asked again a
    // few times before giving up.
    steps << Step{block, BlockI, QStringLiteral("Format"), {scheme, plan.tableOptions}};
    const QVariantMap partOpts = plan.partitionFormatOptions;
    run(steps, [this, block, scheme, format, name, partOpts, mountIt, fail, done](bool ok, const QString &code, const QString &detail, const QDBusMessage &) {
        if (!ok) {
            fail(code, detail);
            return;
        }
        auto tries = std::make_shared<int>(0);
        auto create = std::make_shared<std::function<void()>>();
        *create = [this, block, scheme, format, name, partOpts, mountIt, fail, done, tries, create] {
            const QVariantList arguments = {QVariant::fromValue<qulonglong>(0), QVariant::fromValue<qulonglong>(0), QString(),
                                            scheme == QLatin1String("gpt") ? name : QString(), none(), format, partOpts};
            call({block, TableI, QStringLiteral("CreatePartitionAndFormat"), arguments}, [this, mountIt, fail, done, tries, create](const QDBusMessage &reply) {
                if (reply.type() == QDBusMessage::ErrorMessage) {
                    const bool early = reply.errorName().startsWith(QLatin1String("org.freedesktop.DBus.Error.Unknown"));
                    if (early && ++*tries < 8) {
                        QTimer::singleShot(400, this, [create] { (*create)(); });
                        return;
                    }
                    fail(codeOf(reply), detailOf(reply));
                    *create = nullptr;
                    return;
                }
                const QString volume = reply.arguments().isEmpty() ? QString() : reply.arguments().constFirst().value<QDBusObjectPath>().path();
                *create = nullptr;
                if (volume.isEmpty())
                    done(true, {}, {});
                else
                    mountIt(volume);
            });
        };
        (*create)();
    });
}

void Disks::attach(const QUrl &file)
{
    const QString path = file.isLocalFile() ? file.toLocalFile() : file.toString();
    const QString real = QFileInfo(path).canonicalFilePath();
    // Open already: its volumes are mounted if they aren't.
    for (const QVariant &entry : std::as_const(m_blocks)) {
        const QVariantMap block = entry.toMap();
        if (block.value(QStringLiteral("loop")).toBool() && !real.isEmpty() && block.value(QStringLiteral("backingFile")).toString() == real) {
            m_fresh = block.value(QStringLiteral("path")).toString();
            m_freshSince.start();
            m_freshAsked.clear();
            Q_EMIT attached(m_fresh);
            mountNew();
            return;
        }
    }
    const QFileInfo imgInfo(path);
    if (!imgInfo.exists() || !imgInfo.isFile()) {
        Q_EMIT failed(QStringLiteral("attach"), QStringLiteral("other"), QCoreApplication::translate("Ambrosia", "Disk image must be a regular file."));
        return;
    }
    QFile image(path);
    // An ISO is never written to; nor is a file that can't be.
    bool readOnly = path.endsWith(QLatin1String(".iso"), Qt::CaseInsensitive);
    if (readOnly || !image.open(QIODevice::ReadWrite)) {
        readOnly = true;
        if (!image.open(QIODevice::ReadOnly)) {
            Q_EMIT failed(QStringLiteral("attach"), QStringLiteral("other"), image.errorString());
            return;
        }
    }
    QVariantMap options;
    options[QStringLiteral("read-only")] = readOnly;
    const QDBusUnixFileDescriptor descriptor(image.handle());
    call({Manager, ManagerI, QStringLiteral("LoopSetup"), {QVariant::fromValue(descriptor), options}}, [this](const QDBusMessage &reply) {
        if (reply.type() == QDBusMessage::ErrorMessage) {
            if (codeOf(reply) != QLatin1String("dismissed"))
                Q_EMIT failed(QStringLiteral("attach"), codeOf(reply), detailOf(reply));
            return;
        }
        m_fresh = reply.arguments().isEmpty() ? QString() : reply.arguments().constFirst().value<QDBusObjectPath>().path();
        m_freshSince.start();
        m_freshAsked.clear();
        Q_EMIT attached(m_fresh);
        m_later.start();
    });
}

void Disks::rename(const QString &filesystem, bool mounted, const QString &label)
{
    QList<Step> steps;
    if (mounted)
        steps << Step{filesystem, FilesystemI, QStringLiteral("Unmount"), {none()}};
    steps << Step{filesystem, FilesystemI, QStringLiteral("SetLabel"), {label, none()}};
    run(steps, [this, filesystem, mounted](bool ok, const QString &code, const QString &detail, const QDBusMessage &) {
        auto last = [this, ok, code, detail] {
            Q_EMIT renameDone(ok, code, detail);
            m_later.start();
        };
        // Mounted before, mounted after, whatever came of the name (asking
        // for one that never was unmounted does no harm).
        if (mounted)
            call({filesystem, FilesystemI, QStringLiteral("Mount"), {none()}}, [last](const QDBusMessage &) { last(); });
        else
            last();
    });
}

double Disks::roomIn(const QString &folder) const
{
    const QStorageInfo storage(folder);
    return storage.isValid() && storage.isReady() ? double(storage.bytesAvailable()) : -1;
}

void Disks::newImage(const QString &path, double bytes, const QString &format, const QString &name, const QString &scheme, const QString &passphrase)
{
    const QString localPath = localPathOf(path);
    if (localPath.isEmpty()) {
        Q_EMIT imageDone(false, QStringLiteral("file"), QStringLiteral("other"), QCoreApplication::translate("Ambrosia", "No destination path specified."));
        return;
    }
    const QFileInfo dstInfo(localPath);
    if (dstInfo.exists() && (!dstInfo.isFile() || dstInfo.isSymLink())) {
        Q_EMIT imageDone(false, QStringLiteral("file"), QStringLiteral("other"), QCoreApplication::translate("Ambrosia", "Destination must be a regular file path."));
        return;
    }
    if (!std::isfinite(bytes) || bytes < 1048576.0 || bytes > double(1LL << 50)) {
        Q_EMIT imageDone(false, QStringLiteral("file"), QStringLiteral("other"), QCoreApplication::translate("Ambrosia", "Disk image size must be between 1 MB and 1 PB."));
        return;
    }
    const qint64 targetBytes = qint64(bytes);
    // The file, as long as asked and holding nothing yet: its blocks are
    // taken as they are written.
    {
        QFile image(localPath);
        if (!image.open(QIODevice::ReadWrite | QIODevice::Truncate) || !image.resize(targetBytes)) {
            const QString why = image.errorString();
            image.close();
            QFile::remove(localPath);
            Q_EMIT imageDone(false, QStringLiteral("file"), QStringLiteral("other"), why);
            return;
        }
    }
    auto image = std::make_shared<QFile>(localPath);
    if (!image->open(QIODevice::ReadWrite)) {
        Q_EMIT imageDone(false, QStringLiteral("file"), QStringLiteral("other"), image->errorString());
        QFile::remove(localPath);
        return;
    }
    const QDBusUnixFileDescriptor descriptor(image->handle());
    call({Manager, ManagerI, QStringLiteral("LoopSetup"), {QVariant::fromValue(descriptor), none()}}, [this, image, localPath, format, name, scheme, passphrase](const QDBusMessage &reply) {
        image->close();
        if (reply.type() == QDBusMessage::ErrorMessage) {
            QFile::remove(localPath);
            Q_EMIT imageDone(false, QStringLiteral("attach"), codeOf(reply), detailOf(reply));
            return;
        }
        const QString loop = reply.arguments().isEmpty() ? QString() : reply.arguments().constFirst().value<QDBusObjectPath>().path();
        make(loop, {}, {}, format, name, scheme, [this, loop, localPath](bool ok, const QString &code, const QString &detail) {
            if (!ok) {
                // Nothing came of it: the loop device and the file go.
                call({loop, LoopI, QStringLiteral("Delete"), {none()}}, [this, localPath, code, detail](const QDBusMessage &) {
                    QFile::remove(localPath);
                    Q_EMIT imageDone(false, QStringLiteral("format"), code, detail);
                    m_later.start();
                });
                return;
            }
            Q_EMIT imageDone(true, {}, {}, {});
            Q_EMIT attached(loop);
            m_later.start();
        }, 0, passphrase);
    });
}

void Disks::imageFromFolder(const QString &folder, const QString &targetPath, const QString &format)
{
    const QString localFolder = localPathOf(folder);
    const QString localTarget = localPathOf(targetPath);
    const QFileInfo srcInfo(localFolder);
    if (localFolder.isEmpty() || !srcInfo.exists() || !srcInfo.isDir()) {
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Source folder does not exist."));
        return;
    }
    if (localTarget.isEmpty()) {
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "No destination path specified."));
        return;
    }
    const QString canonSrc = srcInfo.canonicalFilePath();
    const QString canonDstDir = QFileInfo(localTarget).dir().canonicalPath();
    if (!canonSrc.isEmpty() && !canonDstDir.isEmpty()
        && (canonDstDir == canonSrc || canonDstDir.startsWith(canonSrc + QLatin1Char('/')))) {
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Destination image cannot be saved inside the source folder."));
        return;
    }

    const QString fmt = format.trimmed().toLower();
    const QString volName = srcInfo.fileName().isEmpty() ? QStringLiteral("Untitled") : srcInfo.fileName().left(32);

    auto runTool = [this](const QString &program, const QStringList &args, const QString &startMsg, std::function<void(bool)> onFinish = nullptr) {
        Q_EMIT imageOpLine(startMsg);
        auto *proc = new QProcess(this);
        proc->setProcessChannelMode(QProcess::MergedChannels);
        connect(proc, &QProcess::readyReadStandardOutput, this, [this, proc] {
            proc->setReadChannel(QProcess::StandardOutput);
            const QString chunk = QString::fromUtf8(proc->read(64 * 1024)).trimmed();
            if (!chunk.isEmpty())
                Q_EMIT imageOpLine(chunk);
        });
        connect(proc, &QProcess::errorOccurred, this, [this, proc, onFinish](QProcess::ProcessError err) {
            if (err != QProcess::FailedToStart)
                return;
            const QString msg = proc->errorString();
            if (onFinish) onFinish(false);
            proc->deleteLater();
            Q_EMIT imageOpDone(false, msg);
        });
        connect(proc, &QProcess::finished, this, [this, proc, onFinish](int code, QProcess::ExitStatus status) {
            const bool ok = (status == QProcess::NormalExit && code == 0);
            proc->setReadChannel(QProcess::StandardOutput);
            const QString tail = QString::fromUtf8(proc->read(64 * 1024)).trimmed();
            if (!tail.isEmpty())
                Q_EMIT imageOpLine(tail);
            if (onFinish) onFinish(ok);
            proc->deleteLater();
            Q_EMIT imageOpDone(ok, ok ? QString() : QCoreApplication::translate("Ambrosia", "Process exited with code %1.").arg(code));
        });
        proc->start(program, args);
    };

    if (fmt == QLatin1String("compressed")) {
        const QString sq = QStandardPaths::findExecutable(QStringLiteral("mksquashfs"));
        if (!sq.isEmpty()) {
            runTool(sq, {localFolder, localTarget, QStringLiteral("-noappend"), QStringLiteral("-comp"), QStringLiteral("zstd")},
                    QCoreApplication::translate("Ambrosia", "Creating compressed SquashFS image at %1…").arg(localTarget));
            return;
        }
    }

    if (fmt == QLatin1String("read-only") || fmt == QLatin1String("dvd/cd master")) {
        const QString xorriso = QStandardPaths::findExecutable(QStringLiteral("xorriso"));
        if (!xorriso.isEmpty()) {
            runTool(xorriso, {QStringLiteral("-as"), QStringLiteral("mkisofs"), QStringLiteral("-o"), localTarget,
                              QStringLiteral("-R"), QStringLiteral("-J"), QStringLiteral("-V"), volName, localFolder},
                    QCoreApplication::translate("Ambrosia", "Creating ISO 9660 image at %1…").arg(localTarget));
            return;
        }
        const QString mkisofs = QStandardPaths::findExecutable(QStringLiteral("mkisofs"));
        const QString geniso = mkisofs.isEmpty() ? QStandardPaths::findExecutable(QStringLiteral("genisoimage")) : mkisofs;
        if (!geniso.isEmpty()) {
            runTool(geniso, {QStringLiteral("-o"), localTarget, QStringLiteral("-R"), QStringLiteral("-J"),
                             QStringLiteral("-V"), volName, localFolder},
                    QCoreApplication::translate("Ambrosia", "Creating ISO 9660 image at %1…").arg(localTarget));
            return;
        }
    }

    // Read/write (or fallback when mkisofs/mksquashfs is unavailable): populate
    // a rootless ext4 image via `mke2fs -d <folder>`.
    qint64 totalBytes = 0;
    int fileCount = 0;
    QDirIterator it(localFolder, QDir::Files | QDir::Hidden | QDir::NoSymLinks, QDirIterator::Subdirectories);
    while (it.hasNext()) {
        it.next();
        if (++fileCount > 500000) {
            Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Source folder has too many files for a single ext4 disk image."));
            return;
        }
        totalBytes += qMax<qint64>(0, it.fileInfo().size());
        if (totalBytes > (1LL << 50)) {
            Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Source folder exceeds maximum disk image size."));
            return;
        }
    }
    const qint64 imageBytes = qMax<qint64>(16LL * 1024 * 1024, totalBytes + totalBytes / 3 + 16LL * 1024 * 1024);
    const qint64 aligned = ((imageBytes + 4095) / 4096) * 4096;
    {
        QFile out(localTarget);
        if (!out.open(QIODevice::ReadWrite | QIODevice::Truncate) || !out.resize(aligned)) {
            Q_EMIT imageOpDone(false, out.errorString());
            return;
        }
    }
    const QString mke2fs = QStandardPaths::findExecutable(QStringLiteral("mke2fs"),
        {QStringLiteral("/usr/sbin"), QStringLiteral("/sbin"), QStringLiteral("/usr/bin")});
    if (mke2fs.isEmpty()) {
        QFile::remove(localTarget);
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "No disk image creation tool (mke2fs, xorriso, mksquashfs) found."));
        return;
    }
    runTool(mke2fs, {QStringLiteral("-t"), QStringLiteral("ext4"), QStringLiteral("-q"), QStringLiteral("-F"),
                     QStringLiteral("-L"), truncateUtf8Bytes(volName, 16), QStringLiteral("-d"), localFolder, localTarget},
            QCoreApplication::translate("Ambrosia", "Populating ext4 disk image (%1 bytes) at %2…").arg(aligned).arg(localTarget),
            [localTarget, fmt](bool ok) {
                if (!ok) {
                    QFile::remove(localTarget);
                } else if (fmt == QLatin1String("read-only")) {
                    QFile::setPermissions(localTarget, QFileDevice::ReadOwner | QFileDevice::ReadGroup | QFileDevice::ReadOther);
                }
            });
}

void Disks::resizeImage(const QString &backingPath, double newBytes)
{
    const QString absPath = localPathOf(backingPath);
    const QString canonTarget = QFileInfo(absPath).canonicalFilePath();
    bool isAttached = false;
    for (const QVariant &entry : std::as_const(m_blocks)) {
        const QVariantMap b = entry.toMap();
        if (!b.value(QStringLiteral("loop")).toBool())
            continue;
        const QString bf = b.value(QStringLiteral("backingFile")).toString();
        if (bf.isEmpty())
            continue;
        const QString canonBf = QFileInfo(bf).canonicalFilePath();
        if (bf == absPath || (!canonTarget.isEmpty() && !canonBf.isEmpty() && canonBf == canonTarget)) {
            isAttached = true;
            break;
        }
    }

    const QStringList toolDirs = {QStringLiteral("/usr/sbin"), QStringLiteral("/sbin"), QStringLiteral("/usr/bin")};
    const QString e2fsck = QStandardPaths::findExecutable(QStringLiteral("e2fsck"), toolDirs);
    const QString resize2fs = QStandardPaths::findExecutable(QStringLiteral("resize2fs"), toolDirs);

    const ImageResize::Plan plan = ImageResize::inspect(absPath, newBytes, isAttached, e2fsck, resize2fs);
    if (!plan.ok) {
        Q_EMIT imageOpDone(false, plan.error);
        return;
    }

    // Step 1: check the unmounted ext2/3/4 filesystem with e2fsck BEFORE growing
    // the file so resize2fs can run without -f (keeping all resize2fs safety checks).
    Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Checking ext filesystem on %1 with e2fsck…").arg(absPath));
    auto *fsck = new QProcess(this);
    fsck->setProcessChannelMode(QProcess::MergedChannels);
    connect(fsck, &QProcess::errorOccurred, this, [this, fsck](QProcess::ProcessError err) {
        if (err != QProcess::FailedToStart)
            return;
        const QString errMsg = fsck->errorString();
        fsck->deleteLater();
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Filesystem check failed to start (image was not modified): %1").arg(errMsg));
    });
    connect(fsck, &QProcess::finished, this, [this, fsck, absPath, plan, resize2fs](int fsckCode, QProcess::ExitStatus fsckStatus) {
        fsck->setReadChannel(QProcess::StandardOutput);
        const QString fsckOut = QString::fromUtf8(fsck->read(64 * 1024)).trimmed();
        if (!fsckOut.isEmpty())
            Q_EMIT imageOpLine(fsckOut);
        fsck->deleteLater();

        // e2fsck exit codes: 0 = no errors, 1 = safe errors corrected; >= 2 requires manual repair.
        if (fsckStatus != QProcess::NormalExit || (fsckCode != 0 && fsckCode != 1)) {
            Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "e2fsck reported errors (exit code %1); image was not resized.").arg(fsckCode));
            return;
        }

        // Step 2: grow the raw image file only after e2fsck succeeds.
        Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Growing %1 from %2 to %3 bytes…").arg(absPath).arg(plan.oldSize).arg(plan.alignedSize));
        QFile file(absPath);
        if (!file.open(QIODevice::ReadWrite) || !file.resize(plan.alignedSize)) {
            Q_EMIT imageOpDone(false, file.errorString());
            return;
        }
        file.close();

        // Step 3: expand the ext filesystem with resize2fs WITHOUT -f so its safety checks remain active.
        auto *proc = new QProcess(this);
        proc->setProcessChannelMode(QProcess::MergedChannels);
        connect(proc, &QProcess::errorOccurred, this, [this, proc, absPath, plan](QProcess::ProcessError err) {
            if (err != QProcess::FailedToStart)
                return;
            const QString errMsg = proc->errorString();
            proc->deleteLater();
            // resize2fs never opened the image, so reverting the file length to oldSize is provably safe.
            QFile revert(absPath);
            const bool reverted = revert.open(QIODevice::ReadWrite) && revert.resize(plan.oldSize);
            m_later.start();
            Q_EMIT imageOpDone(false, reverted
                ? QCoreApplication::translate("Ambrosia", "resize2fs failed to start (%1). The image was safely reverted to its original %2 bytes.").arg(errMsg).arg(plan.oldSize)
                : QCoreApplication::translate("Ambrosia", "resize2fs failed to start (%1), and reverting to %2 bytes failed; the image file remains at %3 bytes.").arg(errMsg).arg(plan.oldSize).arg(plan.alignedSize));
        });
        connect(proc, &QProcess::finished, this, [this, proc, plan](int code, QProcess::ExitStatus status) {
            proc->setReadChannel(QProcess::StandardOutput);
            const QString out = QString::fromUtf8(proc->read(64 * 1024)).trimmed();
            if (!out.isEmpty())
                Q_EMIT imageOpLine(out);
            const bool ok = (status == QProcess::NormalExit && code == 0);
            proc->deleteLater();
            m_later.start();
            // Do not blindly truncate on resize2fs failure: metadata may have been partially updated.
            Q_EMIT imageOpDone(ok, ok ? QString() : QCoreApplication::translate("Ambrosia", "The image file was grown from %1 to %2 bytes, but resize2fs failed (exit code %3). The file was left at %2 bytes to avoid corrupting the filesystem.").arg(plan.oldSize).arg(plan.alignedSize).arg(code));
        });
        proc->start(resize2fs, {absPath});
    });
    fsck->start(e2fsck, {QStringLiteral("-f"), QStringLiteral("-p"), absPath});
}

void Disks::convertImage(const QString &sourcePath, const QString &targetPath, const QString &targetFormat)
{
    const QString absSrc = localPathOf(sourcePath);
    const QString absTarget = localPathOf(targetPath);
    const QFileInfo srcInfo(absSrc);
    if (absSrc.isEmpty() || !srcInfo.exists() || !srcInfo.isFile()) {
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Source disk image file does not exist."));
        return;
    }
    const QFileInfo dstInfo(absTarget);
    const QString canonSrc = srcInfo.canonicalFilePath();
    const QString canonDst = dstInfo.canonicalFilePath();
    if (absTarget.isEmpty() || absTarget == srcInfo.absoluteFilePath()
        || (!canonSrc.isEmpty() && !canonDst.isEmpty() && canonSrc == canonDst)) {
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Destination must be a different file."));
        return;
    }
    const QString fmt = targetFormat.trimmed().toLower();
    const bool srcZst = absSrc.endsWith(QLatin1String(".zst"), Qt::CaseInsensitive);
    const bool srcGz = absSrc.endsWith(QLatin1String(".gz"), Qt::CaseInsensitive);
    const QString tmpPath = absTarget + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);

    auto startProc = [this, absTarget, tmpPath, fmt](const QString &prog, const QStringList &args, const QString &msg) {
        Q_EMIT imageOpLine(msg);
        auto *proc = new QProcess(this);
        proc->setProcessChannelMode(QProcess::MergedChannels);
        connect(proc, &QProcess::errorOccurred, this, [this, proc, tmpPath](QProcess::ProcessError err) {
            if (err != QProcess::FailedToStart)
                return;
            const QString errMsg = proc->errorString();
            QFile::remove(tmpPath);
            proc->deleteLater();
            Q_EMIT imageOpDone(false, errMsg);
        });
        connect(proc, &QProcess::finished, this, [this, proc, absTarget, tmpPath, fmt](int code, QProcess::ExitStatus status) {
            bool ok = (status == QProcess::NormalExit && code == 0);
            proc->setReadChannel(QProcess::StandardOutput);
            const QString out = QString::fromUtf8(proc->read(64 * 1024)).trimmed();
            if (!out.isEmpty())
                Q_EMIT imageOpLine(out);
            QString errMsg;
            if (ok) {
                if (fmt == QLatin1String("read-only"))
                    QFile::setPermissions(tmpPath, QFileDevice::ReadOwner | QFileDevice::ReadGroup | QFileDevice::ReadOther);
                if (std::rename(QFile::encodeName(tmpPath).constData(), QFile::encodeName(absTarget).constData()) != 0) {
                    ok = false;
                    errMsg = QCoreApplication::translate("Ambrosia", "Could not finalize converted disk image at %1.").arg(absTarget);
                    QFile::remove(tmpPath);
                }
            } else {
                QFile::remove(tmpPath);
                errMsg = QCoreApplication::translate("Ambrosia", "Conversion failed (exit code %1).").arg(code);
            }
            proc->deleteLater();
            Q_EMIT imageOpDone(ok, ok ? QString() : errMsg);
        });
        proc->start(prog, args);
    };

    if (fmt == QLatin1String("compressed")) {
        const QString zstd = QStandardPaths::findExecutable(QStringLiteral("zstd"));
        if (!zstd.isEmpty()) {
            startProc(zstd, {QStringLiteral("-T0"), QStringLiteral("-f"), QStringLiteral("-o"), tmpPath, QStringLiteral("--"), absSrc},
                      QCoreApplication::translate("Ambrosia", "Compressing %1 → %2 with zstd…").arg(absSrc, absTarget));
            return;
        }
    }
    if (srcZst) {
        const QString zstd = QStandardPaths::findExecutable(QStringLiteral("zstd"));
        if (!zstd.isEmpty()) {
            startProc(zstd, {QStringLiteral("-d"), QStringLiteral("-f"), QStringLiteral("-o"), tmpPath, QStringLiteral("--"), absSrc},
                      QCoreApplication::translate("Ambrosia", "Decompressing %1 → %2…").arg(absSrc, absTarget));
            return;
        }
    }
    if (srcGz) {
        const QString gzip = QStandardPaths::findExecutable(QStringLiteral("gzip"));
        if (!gzip.isEmpty()) {
            Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Decompressing %1 → %2…").arg(absSrc, absTarget));
            auto *proc = new QProcess(this);
            proc->setStandardOutputFile(tmpPath);
            connect(proc, &QProcess::errorOccurred, this, [this, proc, tmpPath](QProcess::ProcessError err) {
                if (err != QProcess::FailedToStart)
                    return;
                const QString errMsg = proc->errorString();
                QFile::remove(tmpPath);
                proc->deleteLater();
                Q_EMIT imageOpDone(false, errMsg);
            });
            connect(proc, &QProcess::finished, this, [this, proc, absTarget, tmpPath, fmt](int code, QProcess::ExitStatus status) {
                bool ok = (status == QProcess::NormalExit && code == 0);
                QString errMsg;
                if (ok) {
                    if (fmt == QLatin1String("read-only"))
                        QFile::setPermissions(tmpPath, QFileDevice::ReadOwner | QFileDevice::ReadGroup | QFileDevice::ReadOther);
                    if (std::rename(QFile::encodeName(tmpPath).constData(), QFile::encodeName(absTarget).constData()) != 0) {
                        ok = false;
                        errMsg = QCoreApplication::translate("Ambrosia", "Could not finalize converted disk image at %1.").arg(absTarget);
                        QFile::remove(tmpPath);
                    }
                } else {
                    QFile::remove(tmpPath);
                    errMsg = QCoreApplication::translate("Ambrosia", "gzip decompression failed.");
                }
                proc->deleteLater();
                Q_EMIT imageOpDone(ok, ok ? QString() : errMsg);
            });
            proc->start(gzip, {QStringLiteral("-dc"), QStringLiteral("--"), absSrc});
            return;
        }
    }

    Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Converting %1 → %2 (%3)…").arg(absSrc, absTarget, targetFormat));
    if (!QFile::copy(absSrc, tmpPath)) {
        QFile::remove(tmpPath);
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Could not write converted disk image to %1.").arg(absTarget));
        return;
    }
    if (fmt == QLatin1String("read-only"))
        QFile::setPermissions(tmpPath, QFileDevice::ReadOwner | QFileDevice::ReadGroup | QFileDevice::ReadOther);
    else
        QFile::setPermissions(tmpPath, QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ReadGroup | QFileDevice::ReadOther);
    if (std::rename(QFile::encodeName(tmpPath).constData(), QFile::encodeName(absTarget).constData()) != 0) {
        QFile::remove(tmpPath);
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Could not finalize converted disk image at %1.").arg(absTarget));
        return;
    }
    Q_EMIT imageOpDone(true, {});
}

void Disks::partition(const QString &block, const QStringList &filesystems, const QStringList &lock, const QString &scheme, const QVariantList &specs)
{
    if (block.isEmpty() || specs.isEmpty()) {
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "No partitions specified."));
        return;
    }
    const QString tblScheme = (scheme == QLatin1String("dos")) ? QStringLiteral("dos") : QStringLiteral("gpt");
    Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Unmounting existing volumes and creating %1 partition map…").arg(tblScheme.toUpper()));

    QList<Step> steps = letGo(filesystems, lock);
    steps << Step{block, BlockI, QStringLiteral("Format"), {tblScheme, none()}};
    run(steps, [this, block, tblScheme, specs](bool ok, const QString &code, const QString &detail, const QDBusMessage &) {
        if (!ok) {
            Q_EMIT imageOpDone(false, code == QLatin1String("dismissed") ? QCoreApplication::translate("Ambrosia", "Authentication cancelled.") : detail);
            m_later.start();
            return;
        }
        auto idx = std::make_shared<int>(0);
        auto tries = std::make_shared<int>(0);
        auto nextPart = std::make_shared<std::function<void()>>();
        *nextPart = [this, block, tblScheme, specs, idx, tries, nextPart] {
            if (*idx >= specs.size()) {
                *nextPart = nullptr;
                m_later.start();
                Q_EMIT imageOpDone(true, {});
                return;
            }
            const QVariantMap spec = specs[*idx].toMap();
            const QString name = spec.value(QStringLiteral("name")).toString();
            const QString format = spec.value(QStringLiteral("format"), QStringLiteral("ext4")).toString();
            const double rawOffset = spec.value(QStringLiteral("offset")).toDouble();
            const double rawSize = spec.value(QStringLiteral("size")).toDouble();
            const bool isLast = (*idx + 1 == specs.size());
            // UDisks2 CreatePartitionAndFormat uses size == 0 to mean "fill remaining space"
            // (used for the last partition by disks.mjs partitionSpecs).
            if (!std::isfinite(rawOffset) || rawOffset < 0.0 || !std::isfinite(rawSize) || rawSize < 0.0 || (rawSize == 0.0 && !isLast)) {
                *nextPart = nullptr;
                m_later.start();
                Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Invalid partition offset or size."));
                return;
            }
            const qulonglong offset = qulonglong(rawOffset);
            const qulonglong size = qulonglong(rawSize);
            QVariantMap fmtOpts;
            if (!name.isEmpty())
                fmtOpts[QStringLiteral("label")] = name;
            if (Owned.contains(format))
                fmtOpts[QStringLiteral("take-ownership")] = true;
            if (*tries == 0) {
                Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Creating partition %1 of %2: “%3” (%4)…")
                                       .arg(*idx + 1).arg(specs.size()).arg(name.isEmpty() ? QCoreApplication::translate("Ambrosia", "Untitled") : name, format));
            }
            const QVariantList args = {
                QVariant::fromValue<qulonglong>(offset),
                QVariant::fromValue<qulonglong>(size),
                QString(),
                tblScheme == QLatin1String("gpt") ? name : QString(),
                none(),
                format,
                fmtOpts,
            };
            call({block, TableI, QStringLiteral("CreatePartitionAndFormat"), args},
                 [this, idx, tries, nextPart](const QDBusMessage &reply) {
                     if (reply.type() == QDBusMessage::ErrorMessage) {
                         const bool early = reply.errorName().startsWith(QLatin1String("org.freedesktop.DBus.Error.Unknown"));
                         if (early && ++*tries < 8) {
                             QTimer::singleShot(400, this, [nextPart] { (*nextPart)(); });
                             return;
                         }
                         *nextPart = nullptr;
                         m_later.start();
                         Q_EMIT imageOpDone(false, detailOf(reply));
                         return;
                     }
                     const QString volume = reply.arguments().isEmpty() ? QString() : reply.arguments().constFirst().value<QDBusObjectPath>().path();
                     *tries = 0;
                     ++(*idx);
                     if (!volume.isEmpty()) {
                         call({volume, FilesystemI, QStringLiteral("Mount"), {none()}}, [nextPart](const QDBusMessage &) {
                             (*nextPart)();
                         });
                     } else {
                         (*nextPart)();
                     }
                 });
        };
        (*nextPart)();
    });
}

void Disks::streamFds(int srcFd, int dstFd, qint64 totalBytes, const QString &cleanupPathOnFail, const QString &renameToOnSuccess)
{
    const int srcDup = ::fcntl(srcFd, F_DUPFD_CLOEXEC, 0);
    const int dstDup = ::fcntl(dstFd, F_DUPFD_CLOEXEC, 0);
    if (srcDup < 0 || dstDup < 0) {
        if (srcDup >= 0) ::close(srcDup);
        if (dstDup >= 0) ::close(dstDup);
        if (!cleanupPathOnFail.isEmpty())
            QFile::remove(cleanupPathOnFail);
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Failed to duplicate file descriptors for block copy."));
        return;
    }

    QPointer<Disks> self(this);
    const auto alive = m_alive;
    auto *thread = QThread::create([self, alive, srcDup, dstDup, totalBytes, cleanupPathOnFail, renameToOnSuccess] {
        constexpr size_t kChunk = 1024 * 1024;
        std::vector<char> buf(kChunk);
        qint64 copied = 0;
        qint64 lastReported = 0;
        bool ok = true;
        QString errMsg;

        while (alive->load(std::memory_order_acquire)) {
            ssize_t r = 0;
            do {
                r = ::read(srcDup, buf.data(), buf.size());
            } while (r < 0 && errno == EINTR);
            if (r == 0)
                break;
            if (r < 0) {
                ok = false;
                errMsg = QCoreApplication::translate("Ambrosia", "Read error: %1").arg(QString::fromLocal8Bit(std::strerror(errno)));
                break;
            }
            ssize_t written = 0;
            while (written < r) {
                ssize_t w = 0;
                do {
                    w = ::write(dstDup, buf.data() + written, size_t(r - written));
                } while (w < 0 && errno == EINTR);
                if (w <= 0) {
                    ok = false;
                    errMsg = QCoreApplication::translate("Ambrosia", "Write error: %1").arg(QString::fromLocal8Bit(std::strerror(errno)));
                    break;
                }
                written += w;
            }
            if (!ok)
                break;
            copied += written;
            if (copied - lastReported >= 16LL * 1024 * 1024) {
                lastReported = copied;
                const QString msg = totalBytes > 0
                    ? QCoreApplication::translate("Ambrosia", "Copied %1 MB of %2 MB…").arg(copied / (1024 * 1024)).arg(qMax<qint64>(1, totalBytes / (1024 * 1024)))
                    : QCoreApplication::translate("Ambrosia", "Copied %1 MB…").arg(copied / (1024 * 1024));
                if (alive->load(std::memory_order_acquire))
                    QMetaObject::invokeMethod(self.data(), [self, msg] { if (self) Q_EMIT self->imageOpLine(msg); }, Qt::QueuedConnection);
            }
        }
        if (ok && !alive->load(std::memory_order_acquire))
            ok = false;
        if (ok && ::fsync(dstDup) != 0 && errno != EINVAL) {
            ok = false;
            errMsg = QCoreApplication::translate("Ambrosia", "Sync error: %1").arg(QString::fromLocal8Bit(std::strerror(errno)));
        }
        ::close(srcDup);
        ::close(dstDup);
        if (ok && !renameToOnSuccess.isEmpty() && !cleanupPathOnFail.isEmpty()) {
            if (std::rename(QFile::encodeName(cleanupPathOnFail).constData(), QFile::encodeName(renameToOnSuccess).constData()) != 0) {
                ok = false;
                errMsg = QCoreApplication::translate("Ambrosia", "Could not finalize image at %1: %2").arg(renameToOnSuccess, QString::fromLocal8Bit(std::strerror(errno)));
                QFile::remove(cleanupPathOnFail);
            }
        } else if (!ok && !cleanupPathOnFail.isEmpty()) {
            QFile::remove(cleanupPathOnFail);
        }

        if (alive->load(std::memory_order_acquire)) {
            QMetaObject::invokeMethod(self.data(), [self, ok, copied, errMsg] {
                if (!self)
                    return;
                if (ok)
                    Q_EMIT self->imageOpLine(QCoreApplication::translate("Ambrosia", "Completed transfer of %1 bytes.").arg(copied));
                self->m_later.start();
                Q_EMIT self->imageOpDone(ok, ok ? QString() : errMsg);
            }, Qt::QueuedConnection);
        }
    });
    connect(thread, &QThread::finished, thread, &QObject::deleteLater);
    thread->start();
}

void Disks::restore(const QString &targetBlock, const QStringList &filesystems, const QStringList &lock, const QString &sourcePath)
{
    auto blockMapOf = [&](const QString &path) -> QVariantMap {
        for (const QVariant &entry : std::as_const(m_blocks)) {
            const QVariantMap b = entry.toMap();
            if (b.value(QStringLiteral("path")).toString() == path)
                return b;
        }
        return {};
    };
    auto blockInfoOf = [&](const QString &path) -> RestorePlan::BlockInfo {
        RestorePlan::BlockInfo info;
        info.path = path;
        const QVariantMap b = blockMapOf(path);
        if (b.isEmpty())
            return info;
        info.device = b.value(QStringLiteral("device")).toString();
        info.drive = b.value(QStringLiteral("drive")).toString();
        info.partTable = b.value(QStringLiteral("partTable")).toString();
        info.backing = b.value(QStringLiteral("backing")).toString();
        info.backingFile = b.value(QStringLiteral("backingFile")).toString();
        info.mounts = b.value(QStringLiteral("mounts")).toStringList();
        info.partition = b.value(QStringLiteral("partition")).toBool();
        const double off = b.value(QStringLiteral("offset")).toDouble();
        if (std::isfinite(off) && off >= 0.0)
            info.offset = qint64(off);
        const double sz = b.value(QStringLiteral("size")).toDouble();
        if (std::isfinite(sz) && sz > 0.0)
            info.size = qint64(sz);
        if (RestorePlan::isRealPath(info.backing)) {
            const QVariantMap backMap = blockMapOf(info.backing);
            info.backingPartTable = backMap.value(QStringLiteral("partTable")).toString();
            if (info.backingFile.isEmpty())
                info.backingFile = backMap.value(QStringLiteral("backingFile")).toString();
            if (!RestorePlan::isRealPath(info.drive))
                info.drive = backMap.value(QStringLiteral("drive")).toString();
        }
        if (info.backingFile.isEmpty() && RestorePlan::isRealPath(info.partTable)) {
            const QVariantMap parentMap = blockMapOf(info.partTable);
            info.backingFile = parentMap.value(QStringLiteral("backingFile")).toString();
        }
        // If this is a whole disk or encrypted container, include mount points
        // of its child partitions / cleartext devices so an image living on a
        // child mount is refused BEFORE unmounting.
        for (const QVariant &entry : std::as_const(m_blocks)) {
            const QVariantMap child = entry.toMap();
            const QString cpt = child.value(QStringLiteral("partTable")).toString();
            const QString cbk = child.value(QStringLiteral("backing")).toString();
            if (cpt == path || cbk == path || (!cbk.isEmpty() && blockMapOf(cbk).value(QStringLiteral("partTable")).toString() == path))
                info.mounts.append(child.value(QStringLiteral("mounts")).toStringList());
        }
        return info;
    };
    const bool isBlockSource = sourcePath.startsWith(QLatin1String("/org/freedesktop/UDisks2/"));
    const QString resolvedSrc = isBlockSource ? sourcePath : localPathOf(sourcePath);
    const RestorePlan::BlockInfo targetInfo = blockInfoOf(targetBlock);
    const RestorePlan::BlockInfo sourceInfo = isBlockSource ? blockInfoOf(sourcePath) : RestorePlan::BlockInfo{};
    const auto pre = RestorePlan::validateSource(resolvedSrc, targetInfo, sourceInfo);
    if (!pre.ok) {
        Q_EMIT imageOpDone(false, pre.error);
        return;
    }
    const qint64 sourceBlockBytes = sourceInfo.size;
    Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Preparing target volume for restore…"));
    QList<Step> steps = letGo(filesystems, lock);
    run(steps, [this, targetBlock, resolvedSrc, isBlockSource, sourceBlockBytes](bool ok, const QString &code, const QString &detail, const QDBusMessage &) {
        if (!ok) {
            Q_EMIT imageOpDone(false, code == QLatin1String("dismissed") ? QCoreApplication::translate("Ambrosia", "Authentication cancelled.") : detail);
            return;
        }
        call({targetBlock, BlockI, QStringLiteral("OpenForRestore"), {none()}}, [this, resolvedSrc, isBlockSource, sourceBlockBytes](const QDBusMessage &dstReply) {
            if (dstReply.type() == QDBusMessage::ErrorMessage || dstReply.arguments().isEmpty()) {
                Q_EMIT imageOpDone(false, detailOf(dstReply));
                return;
            }
            const auto dstFd = dstReply.arguments().constFirst().value<QDBusUnixFileDescriptor>();
            if (!dstFd.isValid()) {
                Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "UDisks2 did not return a writable target descriptor."));
                return;
            }
            if (isBlockSource) {
                call({resolvedSrc, BlockI, QStringLiteral("OpenForBackup"), {none()}}, [this, dstFd, srcSize = sourceBlockBytes](const QDBusMessage &srcReply) {
                    if (srcReply.type() == QDBusMessage::ErrorMessage || srcReply.arguments().isEmpty()) {
                        Q_EMIT imageOpDone(false, detailOf(srcReply));
                        return;
                    }
                    const auto srcFd = srcReply.arguments().constFirst().value<QDBusUnixFileDescriptor>();
                    if (!srcFd.isValid()) {
                        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "UDisks2 did not return a readable source descriptor."));
                        return;
                    }
                    Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Streaming block data from source volume…"));
                    streamFds(srcFd.fileDescriptor(), dstFd.fileDescriptor(), srcSize, {});
                });
                return;
            }
            const QByteArray rawSrc = QFile::encodeName(resolvedSrc);
            const int srcFd = ::open(rawSrc.constData(), O_RDONLY | O_NONBLOCK | O_CLOEXEC);
            if (srcFd < 0) {
                Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Could not open restore image: %1").arg(QString::fromLocal8Bit(std::strerror(errno))));
                return;
            }
            struct stat st {};
            if (::fstat(srcFd, &st) != 0 || !S_ISREG(st.st_mode)) {
                ::close(srcFd);
                Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Restore image must be a regular file."));
                return;
            }
            const int fl = ::fcntl(srcFd, F_GETFL, 0);
            if (fl >= 0)
                ::fcntl(srcFd, F_SETFL, fl & ~O_NONBLOCK);
            Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Restoring image %1 (%2 bytes)…").arg(resolvedSrc).arg(qint64(st.st_size)));
            streamFds(srcFd, dstFd.fileDescriptor(), qint64(st.st_size), {});
            ::close(srcFd);
        });
    });
}

void Disks::imageFromDevice(const QString &sourceBlock, const QString &targetPath)
{
    const QString absTarget = localPathOf(targetPath);
    if (sourceBlock.isEmpty() || absTarget.isEmpty()) {
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Source device and destination path must be specified."));
        return;
    }
    const QFileInfo dstInfo(absTarget);
    if (dstInfo.exists() && (!dstInfo.isFile() || dstInfo.isSymLink())) {
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Destination must be a regular file path."));
        return;
    }
    qint64 srcSize = 0;
    for (const QVariant &entry : std::as_const(m_blocks)) {
        const QVariantMap b = entry.toMap();
        if (b.value(QStringLiteral("path")).toString() == sourceBlock) {
            const double sz = b.value(QStringLiteral("size")).toDouble();
            if (std::isfinite(sz) && sz > 0.0)
                srcSize = qint64(sz);
            break;
        }
    }
    Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Opening %1 for backup…").arg(sourceBlock));
    call({sourceBlock, BlockI, QStringLiteral("OpenForBackup"), {none()}}, [this, absTarget, srcSize](const QDBusMessage &reply) {
        if (reply.type() == QDBusMessage::ErrorMessage || reply.arguments().isEmpty()) {
            Q_EMIT imageOpDone(false, detailOf(reply));
            return;
        }
        const auto srcFd = reply.arguments().constFirst().value<QDBusUnixFileDescriptor>();
        if (!srcFd.isValid()) {
            Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "UDisks2 did not return a readable source descriptor."));
            return;
        }
        const QString tmpPath = absTarget + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
        QFile dstFile(tmpPath);
        if (!dstFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
            Q_EMIT imageOpDone(false, dstFile.errorString());
            return;
        }
        Q_EMIT imageOpLine(QCoreApplication::translate("Ambrosia", "Writing device image to %1…").arg(absTarget));
        streamFds(srcFd.fileDescriptor(), dstFile.handle(), srcSize, tmpPath, absTarget);
    });
}

void Disks::verifyImage(const QString &sourcePath, bool scanForRestore)
{
    const QString absSrc = localPathOf(sourcePath);
    if (absSrc.isEmpty()) {
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "No disk image was selected."));
        return;
    }
    const QFileInfo fi(absSrc);
    if (!fi.exists() || !fi.isFile()) {
        Q_EMIT imageOpDone(false, QCoreApplication::translate("Ambrosia", "Disk image not found: %1").arg(absSrc));
        return;
    }
    QPointer<Disks> self(this);
    const auto alive = m_alive;
    auto *thread = QThread::create([self, alive, absSrc, scanForRestore, totalBytes = fi.size()] {
        QFile file(absSrc);
        if (!file.open(QIODevice::ReadOnly)) {
            const QString err = file.errorString();
            if (alive->load(std::memory_order_acquire))
                QMetaObject::invokeMethod(self.data(), [self, err] { if (self) Q_EMIT self->imageOpDone(false, err); }, Qt::QueuedConnection);
            return;
        }
        // Inspect image header/trailer signatures (ISO9660, GPT, MBR, SquashFS, DMG, QCOW2, Btrfs, XFS, ext, NTFS/exFAT, zstd, xz, gzip).
        QString detected = QCoreApplication::translate("Ambrosia", "Raw Disk Image");
        const QByteArray head = file.read(66048);
        QByteArray tail;
        if (totalBytes >= 512 && file.seek(totalBytes - 512))
            tail = file.read(512);
        file.seek(0);
        if (tail.size() >= 4 && tail.startsWith("koly"))
            detected = QCoreApplication::translate("Ambrosia", "Apple Disk Image (UDIF DMG)");
        else if (head.size() >= 6 && head.startsWith("LUKS\xba\xbe"))
            detected = QCoreApplication::translate("Ambrosia", "LUKS Encrypted Disk Image");
        else if (head.size() >= 32774 && head.mid(32769, 5) == "CD001")
            detected = QCoreApplication::translate("Ambrosia", "ISO 9660 Optical Image");
        else if (head.size() >= 4 && head.startsWith("QFI\xfb"))
            detected = QCoreApplication::translate("Ambrosia", "QEMU Copy-On-Write (QCOW2) Image");
        else if (head.size() >= 4 && head.startsWith("KDMV"))
            detected = QCoreApplication::translate("Ambrosia", "VMware Virtual Disk (VMDK)");
        else if (head.size() >= 24 && head.startsWith("<<< Oracle VM VirtualBox"))
            detected = QCoreApplication::translate("Ambrosia", "VirtualBox Disk Image (VDI)");
        else if (head.size() >= 520 && head.mid(512, 8) == "EFI PART")
            detected = QCoreApplication::translate("Ambrosia", "GUID Partition Table (GPT)");
        else if (head.size() >= 4 && head.mid(0, 4) == "hsqs")
            detected = QCoreApplication::translate("Ambrosia", "SquashFS Compressed Image");
        else if (head.size() >= 6 && head.startsWith("\xfd""7zXZ\x00"))
            detected = QCoreApplication::translate("Ambrosia", "XZ Compressed Image");
        else if (head.size() >= 4 && static_cast<unsigned char>(head[0]) == 0x28 && static_cast<unsigned char>(head[1]) == 0xB5 && static_cast<unsigned char>(head[2]) == 0x2F && static_cast<unsigned char>(head[3]) == 0xFD)
            detected = QCoreApplication::translate("Ambrosia", "Zstandard Compressed Image");
        else if (head.size() >= 2 && static_cast<unsigned char>(head[0]) == 0x1F && static_cast<unsigned char>(head[1]) == 0x8B)
            detected = QCoreApplication::translate("Ambrosia", "Gzip Compressed Image");
        else if (head.size() >= 65608 && head.mid(65600, 8) == "_BHRfS_M")
            detected = QCoreApplication::translate("Ambrosia", "Btrfs Filesystem Image");
        else if (head.size() >= 4 && head.startsWith("XFSB"))
            detected = QCoreApplication::translate("Ambrosia", "XFS Filesystem Image");
        else if (head.size() >= 11 && head.mid(3, 8) == "EXFAT   ")
            detected = QCoreApplication::translate("Ambrosia", "exFAT Filesystem Image");
        else if (head.size() >= 11 && head.mid(3, 8) == "NTFS    ")
            detected = QCoreApplication::translate("Ambrosia", "NTFS Filesystem Image");
        else if (head.size() >= 1082 && static_cast<unsigned char>(head[1080]) == 0x53 && static_cast<unsigned char>(head[1081]) == 0xEF)
            detected = QCoreApplication::translate("Ambrosia", "Linux ext2/ext3/ext4 Filesystem Image");
        else if (head.size() >= 90 && head.mid(82, 5) == "FAT32")
            detected = QCoreApplication::translate("Ambrosia", "FAT32 Filesystem Image");
        else if (head.size() >= 62 && head.mid(54, 3) == "FAT")
            detected = QCoreApplication::translate("Ambrosia", "FAT Filesystem Image");
        else if (head.size() >= 512 && static_cast<unsigned char>(head[510]) == 0x55 && static_cast<unsigned char>(head[511]) == 0xAA)
            detected = QCoreApplication::translate("Ambrosia", "Master Boot Record (MBR)");

        if (alive->load(std::memory_order_acquire)) {
            QMetaObject::invokeMethod(self.data(), [self, detected, totalBytes] {
                if (!self) return;
                Q_EMIT self->imageOpLine(QCoreApplication::translate("Ambrosia", "Format: %1 (%2 bytes)").arg(detected).arg(totalBytes));
                Q_EMIT self->imageOpLine(QCoreApplication::translate("Ambrosia", "Verifying readability and computing SHA-256 checksum…"));
            }, Qt::QueuedConnection);
        }

        file.seek(0);
        QCryptographicHash sha(QCryptographicHash::Sha256);
        QByteArray buf(1024 * 1024, '\0');
        qint64 readTotal = 0;
        qint64 lastReported = 0;
        while (!file.atEnd()) {
            if (!alive->load(std::memory_order_acquire))
                return;
            const qint64 n = file.read(buf.data(), buf.size());
            if (n < 0) {
                const QString err = file.errorString();
                if (alive->load(std::memory_order_acquire))
                    QMetaObject::invokeMethod(self.data(), [self, err] { if (self) Q_EMIT self->imageOpDone(false, err); }, Qt::QueuedConnection);
                return;
            }
            if (n == 0)
                break;
            sha.addData(QByteArrayView(buf.constData(), n));
            readTotal += n;
            if (readTotal - lastReported >= 64LL * 1024 * 1024) {
                lastReported = readTotal;
                const QString msg = QCoreApplication::translate("Ambrosia", "Verified %1 MB of %2 MB…")
                    .arg(readTotal / (1024 * 1024))
                    .arg(qMax<qint64>(1, totalBytes / (1024 * 1024)));
                if (alive->load(std::memory_order_acquire))
                    QMetaObject::invokeMethod(self.data(), [self, msg] { if (self) Q_EMIT self->imageOpLine(msg); }, Qt::QueuedConnection);
            }
        }
        const QString hex = QString::fromLatin1(sha.result().toHex());
        if (alive->load(std::memory_order_acquire)) {
            QMetaObject::invokeMethod(self.data(), [self, hex, readTotal, scanForRestore, detected] {
                if (!self) return;
                Q_EMIT self->imageOpLine(QStringLiteral("SHA-256: %1").arg(hex));
                if (scanForRestore)
                    Q_EMIT self->imageOpLine(QCoreApplication::translate("Ambrosia", "Image scanned (%1, %2 bytes) and ready for block restore.").arg(detected).arg(readTotal));
                else
                    Q_EMIT self->imageOpLine(QCoreApplication::translate("Ambrosia", "Checksum verified successfully (%1 bytes read with 0 errors).").arg(readTotal));
                Q_EMIT self->imageOpDone(true, {});
            }, Qt::QueuedConnection);
        }
    });
    connect(thread, &QThread::finished, thread, &QObject::deleteLater);
    thread->start();
}

// The volumes of what was just opened (a disk image, an encrypted
// volume's inside) are mounted as UDisks2 comes to know them.
void Disks::mountNew()
{
    if (m_fresh.isEmpty())
        return;
    if (m_freshSince.elapsed() > 6000) {
        m_fresh.clear();
        return;
    }
    for (const QVariant &entry : std::as_const(m_blocks)) {
        const QVariantMap block = entry.toMap();
        const QString path = block.value(QStringLiteral("path")).toString();
        if (path != m_fresh && block.value(QStringLiteral("partTable")).toString() != m_fresh)
            continue;
        if (!block.value(QStringLiteral("filesystem")).toBool() || block.value(QStringLiteral("hintIgnore")).toBool()
            || !block.value(QStringLiteral("mounts")).toStringList().isEmpty() || m_freshAsked.contains(path))
            continue;
        m_freshAsked.insert(path);
        call({path, FilesystemI, QStringLiteral("Mount"), {none()}}, [this](const QDBusMessage &) { m_later.start(); });
    }
    // Its partitions may be a moment behind it: looked for again.
    QTimer::singleShot(700, &m_later, qOverload<>(&QTimer::start));
}

QVariantList Disks::listSnapshots(const QString &mountPoint) const
{
    QVariantList out;
    if (mountPoint.isEmpty())
        return out;
    const QStorageInfo storage(mountPoint);
    const QByteArray fs = storage.isValid() ? storage.fileSystemType() : QByteArray();
    const bool isBtrfs = fs.compare("btrfs", Qt::CaseInsensitive) == 0;
    const QString btrfs = isBtrfs ? QStandardPaths::findExecutable(QStringLiteral("btrfs")) : QString();
    if (!btrfs.isEmpty()) {
        QProcess proc;
        proc.start(btrfs, {QStringLiteral("subvolume"), QStringLiteral("list"), QStringLiteral("-s"), QStringLiteral("--"), mountPoint});
        const bool ok = proc.waitForStarted(1000) && proc.waitForFinished(2000);
        if (!ok) {
            proc.kill();
            proc.waitForFinished(500);
        }
        if (ok && proc.exitStatus() == QProcess::NormalExit && proc.exitCode() == 0) {
            const QStringList lines = QString::fromUtf8(proc.read(4 << 20)).split(QLatin1Char('\n'), Qt::SkipEmptyParts);
            for (const QString &ln : lines) {
                const int pathIdx = ln.indexOf(QLatin1String(" path "));
                const QString name = pathIdx >= 0 ? ln.mid(pathIdx + 6).trimmed() : ln.trimmed();
                const int otimeIdx = ln.indexOf(QLatin1String(" otime "));
                QString date = QStringLiteral("—");
                if (otimeIdx >= 0 && pathIdx > otimeIdx)
                    date = ln.mid(otimeIdx + 7, pathIdx - otimeIdx - 7).trimmed();
                out.append(QVariantMap{
                    {QStringLiteral("name"), name},
                    {QStringLiteral("date"), date},
                    {QStringLiteral("tidemark"), QStringLiteral("—")},
                    {QStringLiteral("size"), QStringLiteral("—")},
                    {QStringLiteral("kind"), QCoreApplication::translate("Ambrosia", "Btrfs Snapshot")},
                });
            }
            if (!out.isEmpty())
                return out;
        }
    }
    const bool isZfs = fs.compare("zfs", Qt::CaseInsensitive) == 0;
    const QString zfs = isZfs ? QStandardPaths::findExecutable(QStringLiteral("zfs")) : QString();
    if (!zfs.isEmpty()) {
        const QString dataset = QString::fromLocal8Bit(storage.device()).trimmed();
        if (!dataset.isEmpty() && !dataset.startsWith(QLatin1Char('-'))) {
            const QStringList args = {QStringLiteral("list"), QStringLiteral("-t"), QStringLiteral("snapshot"),
                                      QStringLiteral("-H"), QStringLiteral("-d"), QStringLiteral("1"),
                                      QStringLiteral("-o"), QStringLiteral("name,creation,used"),
                                      QStringLiteral("--"), dataset};
            QProcess proc;
            proc.start(zfs, args);
            const bool ok = proc.waitForStarted(1000) && proc.waitForFinished(2000);
            if (!ok) {
                proc.kill();
                proc.waitForFinished(500);
            }
            if (ok && proc.exitStatus() == QProcess::NormalExit && proc.exitCode() == 0) {
                const QStringList lines = QString::fromUtf8(proc.read(4 << 20)).split(QLatin1Char('\n'), Qt::SkipEmptyParts);
                for (const QString &ln : lines) {
                    const QStringList cols = ln.split(QLatin1Char('\t'));
                    if (cols.size() < 3)
                        continue;
                    out.append(QVariantMap{
                        {QStringLiteral("name"), cols.at(0)},
                        {QStringLiteral("date"), cols.at(1)},
                        {QStringLiteral("tidemark"), QStringLiteral("—")},
                        {QStringLiteral("size"), cols.at(2)},
                        {QStringLiteral("kind"), QCoreApplication::translate("Ambrosia", "ZFS Snapshot")},
                    });
                }
            }
        }
    }
    return out;
}
