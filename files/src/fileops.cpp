#include "fileops.h"
#include "folder_name.h"
#include "app.h"
#include "expand.h"
#include "format.h"
#include "prefs.h"
#include "tags.h"
#include "../../kit/livetext.h"

#include <KIO/AskUserActionInterface>
#include <KConfig>
#include <KConfigGroup>
#include <KDirWatch>
#include <KIO/CopyJob>
#include <KIO/DeleteJob>
#include <KIO/EmptyTrashJob>
#include <KIO/FileUndoManager>
#include <KIO/JobUiDelegateFactory>
#include <KIO/MkdirJob>
#include <KIO/Paste>
#include <KIO/RestoreJob>
#include <KJobUiDelegate>
#include <KZip>

#include <QBuffer>
#include <QClipboard>
#include <QColorSpace>
#include <QDateTime>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFutureWatcher>
#include <QGuiApplication>
#include <QHash>
#include <QSaveFile>
#include <QImage>
#include <QImageReader>
#include <QImageWriter>
#include <QPageSize>
#include <QPainter>
#include <QPdfWriter>
#include <QPointer>
#include <QTransform>
#include <QMimeData>
#include <QProcess>
#include <QPushButton>
#include <QStandardPaths>
#include <QRegularExpression>
#include <QSettings>
#include <QSysInfo>
#include <QtConcurrentRun>
#include <QUuid>

#include <algorithm>
#include <cmath>

#include <cerrno>
#include <cstdio>
#include <cstring>

#include <sys/stat.h>
#include <sys/xattr.h>

using KIO::FileUndoManager;

namespace {

// KIO asks before undoing anything that deletes, and New Folder's undo
// takes away a folder that is empty (or it fails): that one goes without
// asking, as in Finder. Undoing a copy still asks, since it deletes the copy.
class UndoUi : public FileUndoManager::UiInterface
{
public:
    bool ask = true;
    void virtual_hook(int id, void *data) override
    {
        if (id == HookGetAskUserActionInterface && !ask) {
            *static_cast<KIO::AskUserActionInterface **>(data) = nullptr;
            return;
        }
        UiInterface::virtual_hook(id, data);
    }
};
UndoUi *undoUi = nullptr;

QUrl childUrl(const QUrl &dir, const QString &name)
{
    QUrl url = dir;
    const QString path = url.path();
    url.setPath(path + (path.endsWith(QLatin1Char('/')) ? QString() : QStringLiteral("/")) + name);
    return url;
}

QUrl parentUrl(const QUrl &url)
{
    return url.adjusted(QUrl::RemoveFilename | QUrl::StripTrailingSlash);
}

bool sameUrl(const QUrl &a, const QUrl &b)
{
    return a.adjusted(QUrl::StripTrailingSlash | QUrl::NormalizePathSegments) == b.adjusted(QUrl::StripTrailingSlash | QUrl::NormalizePathSegments);
}

bool exists(const QUrl &url)
{
    return url.isLocalFile() && QFileInfo::exists(url.toLocalFile());
}

// Finder's name for a copy beside its original: "notes copy.md", then
// "notes copy 2.md"; a copy of a copy counts on from it.
QString copyName(const QUrl &url)
{
    const QString name = url.fileName();
    QString base = name, ext;
    if (!QFileInfo(url.toLocalFile()).isDir()) {
        const int dot = name.lastIndexOf(QLatin1Char('.'));
        if (dot > 0) {
            base = name.left(dot);
            ext = name.mid(dot);
        }
    }
    static const QRegularExpression copied(QStringLiteral(" copy( \\d+)?$"));
    base.remove(copied);
    const QUrl dir = parentUrl(url);
    for (int n = 1; n < 10000; ++n) {
        const QString candidate = base + (n == 1 ? QStringLiteral(" copy") : QStringLiteral(" copy %1").arg(n)) + ext;
        if (!exists(childUrl(dir, candidate)))
            return candidate;
    }
    return base + QStringLiteral(" copy ") + QUuid::createUuid().toString(QUuid::Id128).left(8) + ext;
}

// "“notes.md”" for one item, "3 Items" for more, as Finder's menus say.
QString itemsText(const QList<QUrl> &urls)
{
    if (urls.size() == 1)
        return QStringLiteral("“%1”").arg(urls.first().fileName());
    return QStringLiteral("%1 Items").arg(urls.size());
}

// The progress window's words for them: "“notes.md”", "3 items".
QString itemsWords(const QList<QUrl> &urls)
{
    if (urls.size() == 1)
        return QStringLiteral("“%1”").arg(urls.first().fileName());
    return QStringLiteral("%1 items").arg(urls.size());
}

// A folder by the name Finder gives it: the computer's for its top.
QString folderWords(const QUrl &dir)
{
    const QString name = dir.adjusted(QUrl::StripTrailingSlash).fileName();
    return QStringLiteral("“%1”").arg(name.isEmpty() ? QSysInfo::machineHostName() : name);
}

// "About 5 seconds", "About a minute", "About 2 hours", as Finder rounds.
QString about(double seconds)
{
    if (!std::isfinite(seconds) || seconds < 0.0 || seconds > 365.0 * 86400.0)
        return QStringLiteral("Estimating time remaining…");
    if (seconds < 57.5) {
        const int s = std::max(5, int(std::ceil(seconds / 5.0)) * 5);
        return QStringLiteral("About %1 seconds").arg(s);
    }
    const qint64 minutes = std::llround(seconds / 60.0);
    if (minutes < 2)
        return QStringLiteral("About a minute");
    if (minutes < 60)
        return QStringLiteral("About %1 minutes").arg(minutes);
    const qint64 hours = std::llround(seconds / 3600.0);
    return hours < 2 ? QStringLiteral("About an hour") : QStringLiteral("About %1 hours").arg(hours);
}

// What KIO calls a command, in Finder's words, when it isn't one of ours.
QString finderWords(QString kioText)
{
    kioText.remove(QLatin1Char('&'));
    const QString what = kioText.section(QStringLiteral(": "), 1);
    static const QHash<QString, QString> words{
        {QStringLiteral("Copy"), QStringLiteral("Copy")},
        {QStringLiteral("Link"), QStringLiteral("Make Alias")},
        {QStringLiteral("Move"), QStringLiteral("Move")},
        {QStringLiteral("Rename"), QStringLiteral("Rename")},
        {QStringLiteral("Trash"), QStringLiteral("Move to Trash")},
        {QStringLiteral("Create Folder"), QStringLiteral("New Folder")},
        {QStringLiteral("Create File"), QStringLiteral("Paste")},
        {QStringLiteral("Batch Rename"), QStringLiteral("Rename")},
    };
    return words.value(what, what);
}

}

namespace {

QString iconKindForName(const QString &name)
{
    const QString lower = name.toLower();
    static const QStringList archiveExts = {
        QStringLiteral(".zip"), QStringLiteral(".bin"), QStringLiteral(".tar"), QStringLiteral(".gz"),
        QStringLiteral(".tgz"), QStringLiteral(".bz2"), QStringLiteral(".xz"), QStringLiteral(".zst"),
        QStringLiteral(".7z"), QStringLiteral(".rar"), QStringLiteral(".cpio"), QStringLiteral(".cpgz"),
        QStringLiteral(".dmg"), QStringLiteral(".iso"), QStringLiteral(".pkg"), QStringLiteral(".cab"),
        QStringLiteral(".lha"), QStringLiteral(".xar")
    };
    for (const QString &ext : archiveExts)
        if (lower.endsWith(ext))
            return QStringLiteral("archive");
    static const QStringList imageExts = {
        QStringLiteral(".png"), QStringLiteral(".jpg"), QStringLiteral(".jpeg"), QStringLiteral(".webp"),
        QStringLiteral(".heic"), QStringLiteral(".heif"), QStringLiteral(".gif"), QStringLiteral(".bmp"),
        QStringLiteral(".tif"), QStringLiteral(".tiff"), QStringLiteral(".svg"), QStringLiteral(".ico")
    };
    for (const QString &ext : imageExts)
        if (lower.endsWith(ext))
            return QStringLiteral("image");
    if (lower.endsWith(QStringLiteral(".pdf")))
        return QStringLiteral("pdf");
    static const QStringList audioExts = {
        QStringLiteral(".mp3"), QStringLiteral(".m4a"), QStringLiteral(".flac"), QStringLiteral(".wav"),
        QStringLiteral(".ogg"), QStringLiteral(".aac"), QStringLiteral(".aiff"), QStringLiteral(".opus")
    };
    for (const QString &ext : audioExts)
        if (lower.endsWith(ext))
            return QStringLiteral("audio");
    static const QStringList videoExts = {
        QStringLiteral(".mp4"), QStringLiteral(".mov"), QStringLiteral(".mkv"), QStringLiteral(".webm"),
        QStringLiteral(".avi"), QStringLiteral(".m4v")
    };
    for (const QString &ext : videoExts)
        if (lower.endsWith(ext))
            return QStringLiteral("video");
    static const QStringList textExts = {
        QStringLiteral(".txt"), QStringLiteral(".md"), QStringLiteral(".rtf"), QStringLiteral(".csv"),
        QStringLiteral(".json"), QStringLiteral(".xml"), QStringLiteral(".html"), QStringLiteral(".htm"),
        QStringLiteral(".qml"), QStringLiteral(".cpp"), QStringLiteral(".cc"), QStringLiteral(".c"),
        QStringLiteral(".h"), QStringLiteral(".hpp"), QStringLiteral(".ts"), QStringLiteral(".js"),
        QStringLiteral(".mjs"), QStringLiteral(".py"), QStringLiteral(".sh"), QStringLiteral(".rs"),
        QStringLiteral(".go"), QStringLiteral(".yaml"), QStringLiteral(".yml"), QStringLiteral(".toml")
    };
    for (const QString &ext : textExts)
        if (lower.endsWith(ext))
            return QStringLiteral("text");
    return QStringLiteral("document");
}

QString iconKindForUrls(const QList<QUrl> &urls)
{
    if (urls.isEmpty())
        return QStringLiteral("document");
    if (urls.size() > 1)
        return QStringLiteral("folder");
    const QUrl &u = urls.first();
    if (u.isLocalFile() && QFileInfo(u.adjusted(QUrl::StripTrailingSlash).toLocalFile()).isDir())
        return QStringLiteral("folder");
    return iconKindForName(u.adjusted(QUrl::StripTrailingSlash).fileName());
}

} // namespace

FileJobs::FileJobs(QObject *parent)
    : QAbstractListModel(parent)
{
    m_tick.setInterval(250);
    connect(&m_tick, &QTimer::timeout, this, &FileJobs::tick);
}

int FileJobs::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : int(m_shown.size());
}

QHash<int, QByteArray> FileJobs::roleNames() const
{
    return {{TitleRole, "title"}, {DetailRole, "detail"}, {FractionRole, "fraction"}, {IconKindRole, "iconKind"}};
}

QVariant FileJobs::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= m_shown.size())
        return {};
    const Run &run = m_shown[index.row()];
    switch (role) {
    case TitleRole:
        return run.title;
    case DetailRole:
        return detail(run);
    case FractionRole: {
        const double total = run.job ? double(run.job->totalAmount(KJob::Bytes)) : 0;
        return total > 0 ? std::min(1.0, double(run.job->processedAmount(KJob::Bytes)) / total) : -1.0;
    }
    case IconKindRole:
        return run.iconKind;
    }
    return {};
}

QString FileJobs::title() const
{
    return m_shown.isEmpty() ? QStringLiteral("Copy") : m_shown.first().kind;
}

QString FileJobs::detail(const Run &run) const
{
    const qint64 total = run.job ? qint64(run.job->totalAmount(KJob::Bytes)) : 0;
    if (total <= 0)
        return QStringLiteral("Preparing…");
    const qint64 done = std::min(total, qint64(run.job->processedAmount(KJob::Bytes)));
    const QString amount = QStringLiteral("%1 of %2 — ").arg(Format::size(done), Format::size(total));
    return amount + (run.rate > 0 ? about(double(total - done) / run.rate) : QStringLiteral("Estimating time remaining…"));
}

void FileJobs::add(KJob *job, const QString &kind, const QString &title, const QString &iconKind)
{
    if (!m_clock.isValid())
        m_clock.start();
    const qint64 now = m_clock.elapsed();
    const QString resolvedIcon = !iconKind.isEmpty() ? iconKind
        : (kind == QLatin1String("Archive Utility") ? QStringLiteral("archive") : QStringLiteral("document"));
    m_waiting.append(Run{job, kind, title, resolvedIcon, now, 0, now, 0});
    connect(job, &KJob::finished, this, [this, job] { remove(job); });
    if (!m_tick.isActive())
        m_tick.start();
}

void FileJobs::tick()
{
    const qint64 now = m_clock.elapsed();
    for (int i = 0; i < m_waiting.size();) {
        const Run &run = m_waiting[i];
        const qint64 ran = now - run.started;
        const double total = run.job ? double(run.job->totalAmount(KJob::Bytes)) : 0;
        // Nearly done at one second: its row would only flash by.
        const bool ending = total > 0 && double(run.job->processedAmount(KJob::Bytes)) / total > 0.7;
        if (ran < 1000 || (ending && ran < 2500)) {
            ++i;
            continue;
        }
        beginInsertRows({}, int(m_shown.size()), int(m_shown.size()));
        m_shown.append(m_waiting.takeAt(i));
        endInsertRows();
        Q_EMIT countChanged();
        if (m_shown.size() == 1)
            Q_EMIT wanted();
    }
    // How fast each one goes, read a second apart and smoothed.
    for (Run &run : m_shown) {
        if (!run.job || now - run.at < 1000)
            continue;
        const qint64 done = qint64(run.job->processedAmount(KJob::Bytes));
        const double rate = double(done - run.bytesAt) * 1000.0 / double(now - run.at);
        run.rate = run.rate > 0 ? 0.7 * run.rate + 0.3 * rate : rate;
        run.bytesAt = done;
        run.at = now;
    }
    if (!m_shown.isEmpty())
        Q_EMIT dataChanged(index(0), index(int(m_shown.size()) - 1), {DetailRole, FractionRole});
    publishDockProgress();
}

void FileJobs::publishDockProgress()
{
    const bool visible = !m_shown.isEmpty();
    double progress = 0.0;
    if (visible) {
        qint64 totalBytes = 0;
        qint64 doneBytes = 0;
        double sumPct = 0.0;
        int pctCount = 0;
        for (const Run &run : m_shown) {
            if (!run.job)
                continue;
            const qint64 tot = qint64(run.job->totalAmount(KJob::Bytes));
            if (tot > 0) {
                totalBytes += tot;
                doneBytes += std::min(tot, qint64(run.job->processedAmount(KJob::Bytes)));
            } else {
                sumPct += double(run.job->percent()) / 100.0;
                ++pctCount;
            }
        }
        if (totalBytes > 0)
            progress = std::clamp(double(doneBytes) / double(totalBytes), 0.0, 1.0);
        else if (pctCount > 0)
            progress = std::clamp(sumPct / double(pctCount), 0.0, 1.0);
    }
    if (visible == m_lastDockVisible && (!visible || std::abs(progress - m_lastDockProgress) < 0.01))
        return;
    m_lastDockVisible = visible;
    m_lastDockProgress = progress;
    QDBusMessage signal = QDBusMessage::createSignal(
        QStringLiteral("/org/ambrosia/files/jobs"),
        QStringLiteral("com.canonical.Unity.LauncherEntry"),
        QStringLiteral("Update"));
    const QVariantMap props{
        {QStringLiteral("progress"), progress},
        {QStringLiteral("progress-visible"), visible},
    };
    signal << QStringLiteral("application://org.ambrosia.files.desktop") << props;
    QDBusConnection::sessionBus().send(signal);
}

void FileJobs::remove(KJob *job)
{
    m_waiting.removeIf([job](const Run &run) { return run.job == job; });
    for (int i = 0; i < m_shown.size(); ++i) {
        if (m_shown[i].job != job)
            continue;
        beginRemoveRows({}, i, i);
        m_shown.removeAt(i);
        endRemoveRows();
        Q_EMIT countChanged();
        break;
    }
    if (m_waiting.isEmpty() && m_shown.isEmpty())
        m_tick.stop();
    publishDockProgress();
}

void FileJobs::stop(int row)
{
    if (row >= 0 && row < m_shown.size() && m_shown[row].job)
        m_shown[row].job->kill(KJob::EmitResult);
}

FileOps::FileOps(QObject *parent)
    : QObject(parent)
    , m_jobs(new FileJobs(this))
{
    connect(m_jobs, &FileJobs::wanted, this, [] {
        if (App *app = App::instance())
            app->openProgress();
    });
    // KIO notes whether the Trash is empty in trashrc, whoever fills or
    // empties it.
    auto *watch = new KDirWatch(this);
    QString cfgDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgDir.isEmpty())
        cfgDir = QDir::homePath() + QStringLiteral("/.config");
    watch->addFile(cfgDir + QStringLiteral("/trashrc"));
    connect(watch, &KDirWatch::dirty, this, &FileOps::readTrash);
    connect(watch, &KDirWatch::created, this, &FileOps::readTrash);
    readTrash();
    FileUndoManager *undo = FileUndoManager::self();
    if (!undoUi) {
        undoUi = new UndoUi;
        undo->setUiInterface(undoUi);
    }
    connect(undo, &FileUndoManager::undoAvailable, this, &FileOps::undoChanged);
    connect(undo, &FileUndoManager::undoTextChanged, this, &FileOps::undoChanged);
    // A new command empties KIO's redo stack, and ours with it.
    connect(undo, &FileUndoManager::redoAvailable, this, [this](bool available) {
        if (!available)
            m_redoLabels.clear();
        Q_EMIT undoChanged();
    });
    connect(undo, &FileUndoManager::redoTextChanged, this, &FileOps::undoChanged);
    // A redone command comes back under a new serial number: its label follows.
    connect(undo, &FileUndoManager::undoJobFinished, this, [this, undo] {
        undoUi->ask = true;
        if (!m_redone.isEmpty() && undo->isUndoAvailable())
            m_labels.insert(undo->currentCommandSerialNumber(), m_redone);
        m_redone.clear();
        Q_EMIT undoChanged();
    });
    if (QClipboard *cb = QGuiApplication::clipboard())
        connect(cb, &QClipboard::dataChanged, this, &FileOps::clipboardChanged);
    // A tag edit is a command too: it empties Redo, as a new command does.
    connect(Tags::instance(), &Tags::edited, this, [this](const QList<QUrl> &urls, const QList<QStringList> &before, const QList<QStringList> &after) {
        m_tagUndo.append(TagStep{urls, before, after, kioTop()});
        m_redo.clear();
        Q_EMIT undoChanged();
    });
}

quint64 FileOps::kioTop() const
{
    FileUndoManager *undo = FileUndoManager::self();
    return undo->isUndoAvailable() ? undo->currentCommandSerialNumber() : 0;
}

// Whether Undo would take back a tag edit: one was made after KIO's last
// command still standing.
bool FileOps::tagsNext() const
{
    return !m_tagUndo.isEmpty() && m_tagUndo.last().kioBelow == kioTop();
}

bool FileOps::canUndo() const
{
    return !m_tagUndo.isEmpty() || FileUndoManager::self()->isUndoAvailable();
}

QString FileOps::undoText() const
{
    FileUndoManager *undo = FileUndoManager::self();
    if (tagsNext() || (!undo->isUndoAvailable() && !m_tagUndo.isEmpty()))
        return QStringLiteral("Undo ") + tagLabel();
    if (!undo->isUndoAvailable())
        return QStringLiteral("Undo");
    return QStringLiteral("Undo ") + m_labels.value(undo->currentCommandSerialNumber(), finderWords(undo->undoText()));
}

bool FileOps::canRedo() const
{
    return (!m_redo.isEmpty() && m_redo.last().tags) || FileUndoManager::self()->isRedoAvailable();
}

QString FileOps::redoText() const
{
    FileUndoManager *undo = FileUndoManager::self();
    if (!m_redo.isEmpty() && m_redo.last().tags)
        return QStringLiteral("Redo ") + tagLabel();
    if (!undo->isRedoAvailable())
        return QStringLiteral("Redo");
    const QString kio = finderWords(undo->redoText());
    if (!m_redoLabels.isEmpty() && m_redoLabels.last().kio == kio)
        return QStringLiteral("Redo ") + m_redoLabels.last().label;
    return QStringLiteral("Redo ") + kio;
}

int FileOps::clipboardCount() const
{
    const QClipboard *cb = QGuiApplication::clipboard();
    const QMimeData *mime = cb ? cb->mimeData() : nullptr;
    return mime && mime->hasUrls() ? int(mime->urls().size()) : 0;
}

QString FileOps::clipboardPreview() const
{
    const QClipboard *cb = QGuiApplication::clipboard();
    const QMimeData *mime = cb ? cb->mimeData() : nullptr;
    if (!mime)
        return {};
    if (mime->hasUrls() && !mime->urls().isEmpty()) {
        QStringList names;
        for (const QUrl &u : mime->urls()) {
            const QString local = u.isLocalFile() ? u.toLocalFile() : u.toString();
            const QString base = QFileInfo(local).fileName();
            names << (base.isEmpty() ? local : base);
        }
        return names.join(QLatin1Char('\n'));
    }
    if (mime->hasImage())
        return {};
    if (mime->hasText()) {
        const QString text = mime->text();
        constexpr int maxChars = 65536;
        return text.size() > maxChars ? text.left(maxChars) + QStringLiteral("…") : text;
    }
    return {};
}

QString FileOps::clipboardStatus() const
{
    const QClipboard *cb = QGuiApplication::clipboard();
    const QMimeData *mime = cb ? cb->mimeData() : nullptr;
    if (!mime || mime->formats().isEmpty())
        return QStringLiteral("Clipboard is empty");
    if (mime->hasUrls() && !mime->urls().isEmpty()) {
        const int n = int(mime->urls().size());
        return n == 1 ? QStringLiteral("Clipboard contents: 1 file")
                      : QStringLiteral("Clipboard contents: %1 files").arg(n);
    }
    if (mime->hasImage()) {
        const QImage img = qvariant_cast<QImage>(mime->imageData());
        if (!img.isNull())
            return QStringLiteral("Clipboard contents: image (%1 × %2)").arg(img.width()).arg(img.height());
        return QStringLiteral("Clipboard contents: image");
    }
    if (mime->hasHtml())
        return QStringLiteral("Clipboard contents: rich text");
    if (mime->hasText() && !mime->text().isEmpty())
        return QStringLiteral("Clipboard contents: text");
    return QStringLiteral("Clipboard contents: unknown");
}

QString FileOps::clipboardImageData() const
{
    const QClipboard *cb = QGuiApplication::clipboard();
    const QMimeData *mime = cb ? cb->mimeData() : nullptr;
    if (!mime || !mime->hasImage())
        return {};
    QImage img = qvariant_cast<QImage>(mime->imageData());
    if (img.isNull())
        return {};
    if (img.width() > 460 || img.height() > 280)
        img = img.scaled(460, 280, Qt::KeepAspectRatio, Qt::SmoothTransformation);
    QByteArray bytes;
    QBuffer buf(&bytes);
    buf.open(QIODevice::WriteOnly);
    if (!img.save(&buf, "PNG"))
        return {};
    return QStringLiteral("data:image/png;base64,") + QString::fromLatin1(bytes.toBase64());
}

int FileOps::start(KJob *job, const QList<QUrl> &results, const QString &label)
{
    const int id = ++m_next;
    job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
    // After the undo manager's own handler, which has pushed the command by
    // then: its serial number names it.
    connect(job, &KJob::result, this, [this, id, results, label](KJob *job) {
        // A new command: Redo has nothing left of ours either.
        if (!job->error())
            m_redo.clear();
        if (!job->error() && !label.isEmpty()) {
            FileUndoManager *undo = FileUndoManager::self();
            m_labels.insert(undo->currentCommandSerialNumber(), label);
            Q_EMIT undoChanged();
        }
        Q_EMIT finished(id, job->error() ? QList<QUrl>() : results, !job->error());
    });
    job->start();
    return id;
}

void FileOps::alert(const QString &text, const QString &detail)
{
    App::tell({{QStringLiteral("heading"), text}, {QStringLiteral("detail"), detail}});
}

int FileOps::newFolder(const QUrl &dir)
{
    QString name = QStringLiteral("untitled folder");
    for (int n = 2; exists(childUrl(dir, name)) && n < 10000; ++n)
        name = QStringLiteral("untitled folder %1").arg(n);
    if (exists(childUrl(dir, name)))
        return -1;
    const QUrl url = childUrl(dir, name);
    KIO::MkdirJob *job = KIO::mkdir(url);
    FileUndoManager::self()->recordJob(FileUndoManager::Mkdir, {}, url, job);
    return start(job, {url}, QStringLiteral("New Folder"));
}

int FileOps::newFolderNamed(const QUrl &dir, const QString &name)
{
    if (!ambrosia::files::validateFolderName(name).isEmpty())
        return -1;
    if (dir.isLocalFile() && !QFileInfo(dir.toLocalFile()).isWritable())
        return -1;
    const QString clean = name.trimmed();
    const QUrl url = childUrl(dir, clean);
    if (exists(url))
        return -1;
    KIO::MkdirJob *job = KIO::mkdir(url);
    FileUndoManager::self()->recordJob(FileUndoManager::Mkdir, {}, url, job);
    return start(job, {url}, QStringLiteral("New Folder"));
}

int FileOps::newFolderWithSelection(const QUrl &dir, const QList<QUrl> &urls)
{
    if (!dir.isLocalFile() || urls.isEmpty())
        return -1;
    QString name = QStringLiteral("New Folder With Items");
    for (int n = 2; exists(childUrl(dir, name)) && n < 10000; ++n)
        name = QStringLiteral("New Folder With Items %1").arg(n);
    if (exists(childUrl(dir, name)))
        return -1;
    const QUrl dest = childUrl(dir, name);
    if (!QDir().mkpath(dest.toLocalFile())) {
        alert(QStringLiteral("The folder “%1” couldn’t be created.").arg(name),
              QStringLiteral("Check that this folder is writable and has free space."));
        return -1;
    }
    KIO::CopyJob *job = KIO::move(urls, dest, KIO::HideProgressInfo);
    FileUndoManager::self()->recordJob(FileUndoManager::Move, urls, dest, job);
    return start(job, {dest}, QStringLiteral("New Folder with Selection"));
}

int FileOps::rename(const QUrl &url, const QString &name)
{
    if (name.trimmed().isEmpty() || name == url.fileName())
        return -1;
    if (name.contains(QLatin1Char('/')) || name.contains(QChar(0)) || name == QLatin1String(".") || name == QLatin1String("..")) {
        alert(QStringLiteral("The name “%1” can’t be used.").arg(name),
              QStringLiteral("Try using a name with fewer characters, or with no punctuation marks."));
        return -1;
    }
    const QUrl to = childUrl(parentUrl(url), name);
    // A case-only change ("notes" to "Notes") is the same file on some disks.
    if (exists(to) && QFileInfo(to.toLocalFile()) != QFileInfo(url.toLocalFile())) {
        alert(QStringLiteral("The name “%1” is already taken. Please choose a different name.").arg(name));
        return -1;
    }
    KIO::CopyJob *job = KIO::moveAs(url, to, KIO::HideProgressInfo);
    FileUndoManager::self()->recordJob(FileUndoManager::Rename, {url}, to, job);
    return start(job, {to}, QStringLiteral("Rename"));
}

int FileOps::duplicate(const QList<QUrl> &urls)
{
    if (urls.isEmpty())
        return -1;
    // A copy job for each, each with its own name; the last one reports.
    QList<QUrl> made;
    for (int i = 0; i < urls.size(); ++i) {
        const QUrl to = childUrl(parentUrl(urls[i]), copyName(urls[i]));
        made << to;
        KIO::CopyJob *job = KIO::copyAs(urls[i], to, KIO::HideProgressInfo);
        FileUndoManager::self()->recordCopyJob(job);
        m_jobs->add(job, QStringLiteral("Copy"), QStringLiteral("Copying %1 to %2").arg(itemsWords({urls[i]}), folderWords(parentUrl(urls[i]))), iconKindForUrls({urls[i]}));
        if (i + 1 < urls.size()) {
            job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
            job->start();
        } else {
            return start(job, made, QStringLiteral("Duplicate"));
        }
    }
    return -1;
}

int FileOps::makeAlias(const QList<QUrl> &urls)
{
    if (urls.isEmpty())
        return -1;
    // A link job for each, each with its own name; the last one reports.
    QList<QUrl> made;
    for (int i = 0; i < urls.size(); ++i) {
        const QUrl dir = parentUrl(urls[i]);
        const QString original = urls[i].adjusted(QUrl::StripTrailingSlash).fileName();
        QString name = original + QStringLiteral(" alias");
        for (int n = 2; (exists(childUrl(dir, name)) || made.contains(childUrl(dir, name))) && n < 10000; ++n)
            name = QStringLiteral("%1 alias %2").arg(original).arg(n);
        if (exists(childUrl(dir, name)) || made.contains(childUrl(dir, name)))
            continue;
        const QUrl to = childUrl(dir, name);
        made << to;
        KIO::CopyJob *job = KIO::linkAs(urls[i], to, KIO::HideProgressInfo);
        FileUndoManager::self()->recordCopyJob(job);
        if (i + 1 < urls.size()) {
            job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
            job->start();
        } else {
            return start(job, made, QStringLiteral("Make Alias"));
        }
    }
    return -1;
}

QUrl FileOps::aliasTarget(const QUrl &url) const
{
    if (!url.isLocalFile())
        return {};
    const QFileInfo info(url.adjusted(QUrl::StripTrailingSlash).toLocalFile());
    if (!info.isSymLink())
        return {};
    const QString target = info.symLinkTarget();
    if (target.isEmpty() || !QFileInfo::exists(target))
        return {};
    return QUrl::fromLocalFile(target);
}

int FileOps::compress(const QList<QUrl> &urls)
{
    return compressWithOptions(urls, QStringLiteral("Zip archive"), {});
}

int FileOps::compressWithOptions(const QList<QUrl> &urls, const QString &format, const QString &password)
{
    QStringList paths;
    for (const QUrl &url : urls)
        if (url.isLocalFile())
            paths << url.adjusted(QUrl::StripTrailingSlash).toLocalFile();
    if (paths.isEmpty() || paths.size() != urls.size())
        return -1;
    QString kind = QStringLiteral("zip");
    QString ext = QStringLiteral(".zip");
    const QString lower = format.trimmed().toLower();
    if (lower.contains(QLatin1String("cpgz"))) {
        kind = QStringLiteral("cpgz");
        ext = QStringLiteral(".cpgz");
    } else if (lower.contains(QLatin1String("cpio"))) {
        kind = QStringLiteral("cpio");
        ext = QStringLiteral(".cpio");
    } else if (lower.contains(QLatin1String("apple")) || lower.contains(QLatin1String("zst"))) {
        kind = QStringLiteral("tar.zst");
        ext = QStringLiteral(".tar.zst");
    }
    const QDir dir(QFileInfo(paths.first()).absolutePath());
    const QString stem = paths.size() == 1 ? QFileInfo(paths.first()).fileName() : QStringLiteral("Archive");
    QString name = stem + ext;
    for (int n = 2; dir.exists(name) && n < 10000; ++n)
        name = QStringLiteral("%1 %2%3").arg(stem).arg(n).arg(ext);
    if (dir.exists(name))
        return -1;
    const QString to = dir.filePath(name);
    const int id = ++m_next;
    auto *job = new CompressJob(paths, to, this, kind, kind == QLatin1String("zip") ? password : QString());
    m_jobs->add(job, QStringLiteral("Archive Utility"),
                paths.size() == 1 ? QStringLiteral("Compressing “%1”").arg(stem) : QStringLiteral("Compressing %1 items").arg(paths.size()),
                QStringLiteral("archive"));
    connect(job, &KJob::result, this, [this, id, to, urls](KJob *done) {
        const bool ok = !done->error();
        if (!ok && done->error() != KJob::KilledJobError)
            alert(QStringLiteral("%1 couldn’t be compressed.").arg(urls.size() == 1 ? itemsText(urls) : QStringLiteral("The items")), done->errorText());
        Q_EMIT finished(id, ok ? QList<QUrl>{QUrl::fromLocalFile(to)} : QList<QUrl>(), ok);
    });
    job->start();
    return id;
}

bool spliceJpegMetadata(const QString &srcPath, const QString &dstPath);

namespace {

// What a picture's file is written as, by its name; empty for a kind the
// quick actions leave alone.
QByteArray pictureFormat(const QString &path)
{
    static const QHash<QString, QByteArray> known = {{QStringLiteral("jpg"), "jpeg"}, {QStringLiteral("jpeg"), "jpeg"},
                                                     {QStringLiteral("png"), "png"},  {QStringLiteral("tif"), "tiff"},
                                                     {QStringLiteral("tiff"), "tiff"}, {QStringLiteral("bmp"), "bmp"},
                                                     {QStringLiteral("webp"), "webp"}};
    static const QList<QByteArray> writable = QImageWriter::supportedImageFormats();
    const QByteArray format = known.value(QFileInfo(path).suffix().toLower());
    return writable.contains(format) ? format : QByteArray();
}

bool runBoundedProcess(const QString &program, const QStringList &args, int timeoutMs = 60000)
{
    QProcess proc;
    proc.start(program, args);
    if (!proc.waitForStarted(5000))
        return false;
    if (!proc.waitForFinished(timeoutMs)) {
        proc.kill();
        proc.waitForFinished(2000);
        return false;
    }
    return proc.exitStatus() == QProcess::NormalExit && proc.exitCode() == 0;
}

// The picture at path a quarter turn to the left, in its place.
bool turnLeft(const QString &path, const QByteArray &format, QString *why)
{
    const QFileInfo info(path);
    const QString made = info.absolutePath() + QStringLiteral("/.") + info.fileName()
        + QStringLiteral(".turning-") + QUuid::createUuid().toString(QUuid::Id128);
    bool ok = false;
    if (format == "jpeg") {
        // The compressed blocks turned as they are, nothing decoded and
        // the camera's notes kept. A picture whose sides aren't whole
        // blocks can't be turned so to its last pixel (jpegtran would
        // trim up to fifteen off an edge): that one is read and written
        // again like the other kinds, whole, at a high quality.
        QFile::remove(made);
        ok = runBoundedProcess(QStringLiteral("jpegtran"), {QStringLiteral("-rotate"), QStringLiteral("270"), QStringLiteral("-copy"), QStringLiteral("all"),
                                                            QStringLiteral("-perfect"), QStringLiteral("-outfile"), made, path}, 30000)
            && QFileInfo(made).size() > 0;
    }
    if (!ok) {
        QImageReader reader(path);
        reader.setAutoTransform(true);
        const QSize imgSize = reader.size();
        if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                                  || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL)) {
            *why = QStringLiteral("Image dimensions are too large to rotate.");
            return false;
        }
        const QImage picture = reader.read();
        if (picture.isNull()) {
            *why = reader.errorString();
            return false;
        }
        QFile::remove(made);
        QImageWriter writer(made, format);
        if (format == "jpeg")
            writer.setQuality(95);
        if (!writer.write(picture.transformed(QTransform().rotate(-90)))) {
            *why = writer.errorString();
            QFile::remove(made);
            return false;
        }
        if (format == "jpeg")
            spliceJpegMetadata(path, made);
    }
    // In the old one's place, with its permissions and its tags.
    const QStringList tags = Tags::read(path);
    QFile::setPermissions(made, info.permissions());
    if (std::rename(QFile::encodeName(made).constData(), QFile::encodeName(path).constData()) != 0) {
        *why = QString::fromLocal8Bit(strerror(errno));
        QFile::remove(made);
        return false;
    }
    if (!tags.isEmpty()) {
        const QByteArray value = tags.join(QLatin1Char(',')).toUtf8();
        setxattr(QFile::encodeName(path).constData(), "user.xdg.tags", value.constData(), value.size(), 0);
    }
    return true;
}

}

bool FileOps::pictures(const QList<QUrl> &urls) const
{
    if (urls.isEmpty())
        return false;
    for (const QUrl &url : urls) {
        if (!url.isLocalFile())
            return false;
        const QFileInfo info(url.toLocalFile());
        if (!info.isFile() || !info.isWritable() || pictureFormat(info.filePath()).isEmpty())
            return false;
    }
    return true;
}

int FileOps::rotateLeft(const QList<QUrl> &urls)
{
    if (!pictures(urls))
        return -1;
    const int id = ++m_next;
    QPointer<FileOps> self(this);
    (void)QtConcurrent::run([self, id, urls] {
        QList<QUrl> done;
        QString failed, why;
        for (const QUrl &url : urls) {
            const QString path = url.toLocalFile();
            if (turnLeft(path, pictureFormat(path), &why))
                done << url;
            else if (failed.isEmpty())
                failed = QFileInfo(path).fileName();
        }
        if (self) {
            QMetaObject::invokeMethod(self.data(), [self, id, done, failed, why] {
                if (!self)
                    return;
                if (!failed.isEmpty())
                    self->alert(QStringLiteral("“%1” couldn’t be rotated.").arg(failed), why);
                Q_EMIT self->finished(id, done, failed.isEmpty());
            }, Qt::QueuedConnection);
        }
    });
    return id;
}

// Parse a JPEG byte stream and collect metadata segments (APP1 EXIF/XMP,
// APP2 ICC_PROFILE, APP13 IPTC, COM). For any Exif\0\0 APP1 segment, normalize
// IFD0 Orientation (tag 0x0112) to 1 because QImageReader::setAutoTransform
// already baked camera orientation into the decoded pixels.
void resetExifOrientation(QByteArray &payload)
{
    if (payload.size() < 14 || !payload.startsWith(QByteArray("Exif\0\0", 6)))
        return;
    const int tiff = 6;
    const auto u8 = [&](int o) -> quint8 { return static_cast<quint8>(payload.at(o)); };
    const bool le = (payload.at(tiff) == 'I' && payload.at(tiff + 1) == 'I');
    const bool be = (payload.at(tiff) == 'M' && payload.at(tiff + 1) == 'M');
    if (!le && !be)
        return;
    const auto u16 = [&](int o) -> quint16 {
        return le ? static_cast<quint16>(u8(o) | (u8(o + 1) << 8))
                  : static_cast<quint16>((u8(o) << 8) | u8(o + 1));
    };
    const auto u32 = [&](int o) -> quint32 {
        return le ? (quint32(u8(o)) | (quint32(u8(o + 1)) << 8) | (quint32(u8(o + 2)) << 16) | (quint32(u8(o + 3)) << 24))
                  : ((quint32(u8(o)) << 24) | (quint32(u8(o + 1)) << 16) | (quint32(u8(o + 2)) << 8) | quint32(u8(o + 3)));
    };
    if (u16(tiff + 2) != 0x002A)
        return;
    const quint32 ifdOff = u32(tiff + 4);
    if (ifdOff > static_cast<quint32>(payload.size() - tiff - 2))
        return;
    const int ifd = tiff + static_cast<int>(ifdOff);
    const int count = u16(ifd);
    for (int i = 0; i < count; ++i) {
        const int entry = ifd + 2 + i * 12;
        if (entry + 12 > payload.size())
            break;
        if (u16(entry) == 0x0112 && u16(entry + 2) == 3 && u32(entry + 4) == 1) {
            payload[entry + 8] = le ? char(1) : char(0);
            payload[entry + 9] = le ? char(0) : char(1);
            break;
        }
    }
}

bool spliceJpegMetadata(const QString &srcPath, const QString &dstPath)
{
    constexpr qint64 maxJpegBytes = 128ll << 20;
    if (!QFileInfo(srcPath).isFile())
        return false;
    QFile sf(srcPath);
    if (!sf.open(QIODevice::ReadOnly) || sf.size() <= 0 || sf.size() > maxJpegBytes)
        return false;
    const QByteArray src = sf.read(maxJpegBytes + 1);
    if (src.size() > maxJpegBytes || src.size() < 4 || static_cast<quint8>(src[0]) != 0xFF || static_cast<quint8>(src[1]) != 0xD8)
        return false;

    QByteArray preserved;
    bool hasIcc = false;
    int pos = 2;
    while (pos + 4 <= src.size()) {
        if (static_cast<quint8>(src[pos]) != 0xFF)
            break;
        while (pos < src.size() && static_cast<quint8>(src[pos]) == 0xFF)
            ++pos;
        if (pos >= src.size())
            break;
        const quint8 marker = static_cast<quint8>(src[pos++]);
        if (marker == 0xDA || marker == 0xD9) // SOS or EOI
            break;
        if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7))
            continue;
        if (pos + 2 > src.size())
            break;
        const int segLen = (static_cast<quint8>(src[pos]) << 8) | static_cast<quint8>(src[pos + 1]);
        if (segLen < 2 || pos + segLen > src.size())
            break;
        if (marker == 0xE1 || marker == 0xE2 || marker == 0xED || marker == 0xFE) {
            QByteArray payload = src.mid(pos + 2, segLen - 2);
            if (marker == 0xE1)
                resetExifOrientation(payload);
            if (marker == 0xE2 && payload.startsWith("ICC_PROFILE"))
                hasIcc = true;
            preserved.append(char(0xFF));
            preserved.append(static_cast<char>(marker));
            preserved.append(static_cast<char>((segLen >> 8) & 0xFF));
            preserved.append(static_cast<char>(segLen & 0xFF));
            preserved.append(payload);
        }
        pos += segLen;
    }
    if (preserved.isEmpty())
        return true;

    if (!QFileInfo(dstPath).isFile())
        return false;
    QFile df(dstPath);
    if (!df.open(QIODevice::ReadOnly) || df.size() <= 0 || df.size() > maxJpegBytes)
        return false;
    const QByteArray dst = df.read(maxJpegBytes + 1);
    df.close();
    if (dst.size() > maxJpegBytes || dst.size() < 4 || static_cast<quint8>(dst[0]) != 0xFF || static_cast<quint8>(dst[1]) != 0xD8)
        return false;

    QByteArray out;
    out.reserve(dst.size() + preserved.size());
    out.append(dst.left(2)); // SOI
    int dpos = 2;
    // Keep any leading APP0 (JFIF) before inserting preserved metadata.
    if (dpos + 4 <= dst.size() && static_cast<quint8>(dst[dpos]) == 0xFF && static_cast<quint8>(dst[dpos + 1]) == 0xE0) {
        const int len = (static_cast<quint8>(dst[dpos + 2]) << 8) | static_cast<quint8>(dst[dpos + 3]);
        if (len >= 2 && dpos + 2 + len <= dst.size()) {
            out.append(dst.mid(dpos, 2 + len));
            dpos += 2 + len;
        }
    }
    out.append(preserved);
    // Avoid duplicating ICC_PROFILE if Qt's writer already emitted APP2 ICC_PROFILE.
    while (hasIcc && dpos + 4 <= dst.size() && static_cast<quint8>(dst[dpos]) == 0xFF && static_cast<quint8>(dst[dpos + 1]) == 0xE2) {
        const int len = (static_cast<quint8>(dst[dpos + 2]) << 8) | static_cast<quint8>(dst[dpos + 3]);
        if (len >= 2 && dpos + 2 + len <= dst.size() && dst.mid(dpos + 4, qMin(11, len - 2)) == "ICC_PROFILE") {
            dpos += 2 + len;
        } else {
            break;
        }
    }
    out.append(dst.mid(dpos));

    QSaveFile outFile(dstPath);
    if (!outFile.open(QIODevice::WriteOnly))
        return false;
    if (outFile.write(out) != out.size()) {
        outFile.cancelWriting();
        return false;
    }
    return outFile.commit();
}

int FileOps::convertImages(const QList<QUrl> &urls, const QString &format, int longest, bool preserveMetadata)
{
    if (!pictures(urls)
        || (format != QLatin1String("jpeg") && format != QLatin1String("png") && format != QLatin1String("heif")))
        return -1;
    const int id = ++m_next;
    QPointer<FileOps> self(this);
    (void)QtConcurrent::run([self, id, urls, format, longest, preserveMetadata] {
        QList<QUrl> made;
        QString why;
        const QList<QByteArray> writable = QImageWriter::supportedImageFormats();
        const QString ext = (format == QLatin1String("heif")) ? QStringLiteral("heic") : format;
        for (const QUrl &url : urls) {
            const QFileInfo from(url.toLocalFile());
            if (!from.isFile()) {
                why = QStringLiteral("“%1” is not a regular file.").arg(from.fileName());
                break;
            }
            QImageReader reader(from.filePath());
            reader.setAutoTransform(true);
            const QSize imgSize = reader.size();
            if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                                      || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL)) {
                why = QStringLiteral("“%1” is too large to convert.").arg(from.fileName());
                break;
            }
            QImage picture = reader.read();
            if (picture.isNull()) {
                why = QStringLiteral("“%1”: %2").arg(from.fileName(), reader.errorString());
                break;
            }
            const QColorSpace origSpace = picture.colorSpace();
            QList<QPair<QString, QString>> textMeta;
            if (preserveMetadata) {
                for (const QString &key : reader.textKeys())
                    textMeta.append({key, reader.text(key)});
            } else {
                picture.setColorSpace(QColorSpace());
            }
            if (longest > 0 && qMax(picture.width(), picture.height()) > longest)
                picture = picture.scaled(longest, longest, Qt::KeepAspectRatio, Qt::SmoothTransformation);
            // A JPEG has nothing to see through: what was clear is white.
            if (format == QLatin1String("jpeg") && picture.hasAlphaChannel()) {
                QImage flat(picture.size(), QImage::Format_RGB32);
                flat.setDotsPerMeterX(picture.dotsPerMeterX());
                flat.setDotsPerMeterY(picture.dotsPerMeterY());
                if (preserveMetadata && origSpace.isValid())
                    flat.setColorSpace(origSpace);
                flat.fill(Qt::white);
                QPainter painter(&flat);
                painter.drawImage(0, 0, picture);
                painter.end();
                picture = flat;
            }
            const QDir dir(from.absolutePath());
            const QString stem = from.completeBaseName();
            QString name = stem + u'.' + ext;
            for (int n = 2; dir.exists(name) && n < 10000; ++n)
                name = QStringLiteral("%1 %2.%3").arg(stem).arg(n).arg(ext);
            if (dir.exists(name)) {
                why = QStringLiteral("“%1”: couldn’t pick a free filename").arg(from.fileName());
                break;
            }
            const QString to = dir.filePath(name);
            // Under a hidden name until it is whole.
            const QString making = dir.filePath(u'.' + name + QStringLiteral(".making-") + QUuid::createUuid().toString(QUuid::Id128));
            bool wrote = false;
            QString writeErr;
            if (format == QLatin1String("heif")) {
                const QByteArray qtFmt = writable.contains("heic") ? QByteArray("heic")
                                                                   : (writable.contains("heif") ? QByteArray("heif") : QByteArray());
                if (!qtFmt.isEmpty()) {
                    QImageWriter writer(making, qtFmt);
                    writer.setQuality(85);
                    for (const auto &[k, v] : textMeta)
                        writer.setText(k, v);
                    wrote = writer.write(picture);
                    if (!wrote)
                        writeErr = writer.errorString();
                } else {
                    const QString heifEnc = QStandardPaths::findExecutable(QStringLiteral("heif-enc"));
                    if (!heifEnc.isEmpty()) {
                        const QString tmpPng = making + QStringLiteral(".png");
                        QImageWriter pngWriter(tmpPng, "png");
                        if (pngWriter.write(picture)) {
                            QStringList args{QStringLiteral("-q"), QStringLiteral("85")};
                            if (!preserveMetadata)
                                args << QStringLiteral("--no-exif");
                            args << QStringLiteral("-o") << making << tmpPng;
                            wrote = (runBoundedProcess(heifEnc, args, 60000) && QFileInfo(making).size() > 0);
                            if (!wrote)
                                writeErr = QStringLiteral("heif-enc failed to encode HEIF image.");
                        } else {
                            writeErr = pngWriter.errorString();
                        }
                        QFile::remove(tmpPng);
                    } else {
                        writeErr = QStringLiteral("HEIF encoding requires libheif (kimageformats HEIF plugin or heif-enc).");
                    }
                }
            } else {
                QImageWriter writer(making, format.toLatin1());
                if (format == QLatin1String("jpeg"))
                    writer.setQuality(85);
                for (const auto &[k, v] : textMeta)
                    writer.setText(k, v);
                wrote = writer.write(picture);
                if (!wrote)
                    writeErr = writer.errorString();
                if (wrote && preserveMetadata && format == QLatin1String("jpeg"))
                    spliceJpegMetadata(from.filePath(), making);
            }
            if (!wrote || std::rename(QFile::encodeName(making).constData(), QFile::encodeName(to).constData()) != 0) {
                why = QStringLiteral("“%1”: %2").arg(name, writeErr.isEmpty() ? QStringLiteral("couldn’t save file") : writeErr);
                QFile::remove(making);
                break;
            }
            made.append(QUrl::fromLocalFile(to));
        }
        const bool ok = why.isEmpty();
        if (self) {
            QMetaObject::invokeMethod(self.data(), [self, id, made, ok, why] {
                if (!self)
                    return;
                if (!ok)
                    self->alert(made.isEmpty() ? QStringLiteral("The picture couldn’t be converted.") : QStringLiteral("Some pictures couldn’t be converted."), why);
                Q_EMIT self->finished(id, made, ok);
            }, Qt::QueuedConnection);
        }
    });
    return id;
}

namespace {
QImage removeImageBackground(const QImage &src)
{
    QImage img = src.convertToFormat(QImage::Format_ARGB32);
    img.setDotsPerMeterX(src.dotsPerMeterX());
    img.setDotsPerMeterY(src.dotsPerMeterY());
    if (src.colorSpace().isValid())
        img.setColorSpace(src.colorSpace());
    const int w = img.width(), h = img.height();
    if (w < 2 || h < 2 || qint64(w) * qint64(h) > 64LL * 1024 * 1024)
        return img;

    // Estimate dominant border background color from perimeter samples.
    double sumR = 0, sumG = 0, sumB = 0;
    int borderCount = 0;
    auto samplePixel = [&](int x, int y) {
        const QRgb px = reinterpret_cast<const QRgb *>(img.constScanLine(y))[x];
        if (qAlpha(px) < 16)
            return;
        sumR += qRed(px);
        sumG += qGreen(px);
        sumB += qBlue(px);
        ++borderCount;
    };
    const int stepX = qMax(1, w / 64), stepY = qMax(1, h / 64);
    for (int x = 0; x < w; x += stepX) {
        samplePixel(x, 0);
        samplePixel(x, h - 1);
    }
    for (int y = 0; y < h; y += stepY) {
        samplePixel(0, y);
        samplePixel(w - 1, y);
    }
    if (borderCount == 0)
        return img;
    const double bgR = sumR / borderCount, bgG = sumG / borderCount, bgB = sumB / borderCount;

    auto colorDistSq = [](int r1, int g1, int b1, double r2, double g2, double b2) {
        const double dr = r1 - r2, dg = g1 - g2, db = b1 - b2;
        return 0.299 * dr * dr + 0.587 * dg * dg + 0.114 * db * db;
    };

    const double hardThreshSq = 38.0 * 38.0;
    const double stepThreshSq = 20.0 * 20.0;
    QVector<quint8> bg(w * h, 0);
    QVector<int> queue;
    queue.reserve(w * 4 + h * 4);

    auto trySeed = [&](int x, int y) {
        const int idx = y * w + x;
        if (bg[idx])
            return;
        const QRgb px = reinterpret_cast<const QRgb *>(img.constScanLine(y))[x];
        if (qAlpha(px) < 16 || colorDistSq(qRed(px), qGreen(px), qBlue(px), bgR, bgG, bgB) <= hardThreshSq) {
            bg[idx] = 1;
            queue.append(idx);
        }
    };
    for (int x = 0; x < w; ++x) {
        trySeed(x, 0);
        trySeed(x, h - 1);
    }
    for (int y = 1; y < h - 1; ++y) {
        trySeed(0, y);
        trySeed(w - 1, y);
    }

    // 4-connected edge-seeded flood fill.
    const int dx[4] = {-1, 1, 0, 0};
    const int dy[4] = {0, 0, -1, 1};
    for (int head = 0; head < queue.size(); ++head) {
        const int cur = queue[head];
        const int cx = cur % w, cy = cur / w;
        const QRgb cpx = reinterpret_cast<const QRgb *>(img.constScanLine(cy))[cx];
        const int cr = qRed(cpx), cg = qGreen(cpx), cb = qBlue(cpx);
        for (int k = 0; k < 4; ++k) {
            const int nx = cx + dx[k], ny = cy + dy[k];
            if (nx < 0 || nx >= w || ny < 0 || ny >= h)
                continue;
            const int nidx = ny * w + nx;
            if (bg[nidx])
                continue;
            const QRgb npx = reinterpret_cast<const QRgb *>(img.constScanLine(ny))[nx];
            if (qAlpha(npx) < 16
                || (colorDistSq(qRed(npx), qGreen(npx), qBlue(npx), bgR, bgG, bgB) <= hardThreshSq
                    && colorDistSq(qRed(npx), qGreen(npx), qBlue(npx), cr, cg, cb) <= stepThreshSq)) {
                bg[nidx] = 1;
                queue.append(nidx);
            }
        }
    }

    // Clear background pixels and softly feather 1-pixel border fringe.
    const double softMaxSq = 58.0 * 58.0;
    for (int y = 0; y < h; ++y) {
        QRgb *line = reinterpret_cast<QRgb *>(img.scanLine(y));
        for (int x = 0; x < w; ++x) {
            const int idx = y * w + x;
            if (bg[idx]) {
                line[x] = qRgba(0, 0, 0, 0);
                continue;
            }
            bool touchesBg = false;
            for (int k = 0; k < 4; ++k) {
                const int nx = x + dx[k], ny = y + dy[k];
                if (nx >= 0 && nx < w && ny >= 0 && ny < h && bg[ny * w + nx]) {
                    touchesBg = true;
                    break;
                }
            }
            if (touchesBg) {
                const QRgb px = line[x];
                const double d2 = colorDistSq(qRed(px), qGreen(px), qBlue(px), bgR, bgG, bgB);
                if (d2 < softMaxSq) {
                    const double frac = qBound(0.0, (d2 - hardThreshSq) / (softMaxSq - hardThreshSq), 1.0);
                    line[x] = qRgba(qRed(px), qGreen(px), qBlue(px), int(qAlpha(px) * frac));
                }
            }
        }
    }
    return img;
}
} // namespace

QString FileOps::copyLiveText(const QUrl &url) const
{
    if (!url.isLocalFile())
        return {};
    const QFileInfo fi(url.toLocalFile());
    if (!fi.isFile())
        return {};
    QImageReader reader(fi.filePath());
    reader.setAutoTransform(true);
    const QSize imgSize = reader.size();
    if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                              || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL))
        return {};
    const QImage src = reader.read();
    if (src.isNull())
        return {};
    const QString text = kitExtractLiveText(src);
    if (!text.isEmpty()) {
        if (QClipboard *cb = QGuiApplication::clipboard())
            cb->setText(text);
        QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("complete")});
    }
    return text;
}

bool FileOps::copySubject(const QUrl &url) const
{
    if (!url.isLocalFile())
        return false;
    const QFileInfo fi(url.toLocalFile());
    if (!fi.isFile())
        return false;
    QImageReader reader(fi.filePath());
    reader.setAutoTransform(true);
    const QSize imgSize = reader.size();
    if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                              || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL))
        return false;
    const QImage src = reader.read();
    if (src.isNull())
        return false;
    QImage cutout = removeImageBackground(src);
    if (cutout.isNull())
        return false;
    const int w = cutout.width(), h = cutout.height();
    int minX = w, minY = h, maxX = -1, maxY = -1;
    for (int y = 0; y < h; ++y) {
        const QRgb *line = reinterpret_cast<const QRgb *>(cutout.constScanLine(y));
        for (int x = 0; x < w; ++x) {
            if (qAlpha(line[x]) > 8) {
                if (x < minX) minX = x;
                if (x > maxX) maxX = x;
                if (y < minY) minY = y;
                if (y > maxY) maxY = y;
            }
        }
    }
    if (maxX >= minX && maxY >= minY)
        cutout = cutout.copy(minX, minY, maxX - minX + 1, maxY - minY + 1);
    auto *mime = new QMimeData;
    mime->setImageData(cutout);
    QByteArray png;
    QBuffer buf(&png);
    if (buf.open(QIODevice::WriteOnly) && cutout.save(&buf, "PNG"))
        mime->setData(QStringLiteral("image/png"), png);
    if (QClipboard *cb = QGuiApplication::clipboard()) {
        cb->setMimeData(mime);
        QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("complete")});
        return true;
    }
    delete mime;
    return false;
}

int FileOps::removeBackground(const QList<QUrl> &urls)
{
    if (!pictures(urls))
        return -1;
    const int id = ++m_next;
    QPointer<FileOps> self(this);
    (void)QtConcurrent::run([self, id, urls] {
        QList<QUrl> made;
        QString why;
        for (const QUrl &url : urls) {
            const QFileInfo from(url.toLocalFile());
            if (!from.isFile()) {
                why = QStringLiteral("“%1” is not a regular file.").arg(from.fileName());
                break;
            }
            QImageReader reader(from.filePath());
            reader.setAutoTransform(true);
            const QSize imgSize = reader.size();
            if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                                      || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL)) {
                why = QStringLiteral("“%1” is too large to process.").arg(from.fileName());
                break;
            }
            const QImage picture = reader.read();
            if (picture.isNull()) {
                why = QStringLiteral("“%1”: %2").arg(from.fileName(), reader.errorString());
                break;
            }
            const QImage cutout = removeImageBackground(picture);
            const QDir dir(from.absolutePath());
            const QString stem = from.completeBaseName() + QStringLiteral(" Background Removed");
            QString name = stem + QStringLiteral(".png");
            for (int n = 2; dir.exists(name) && n < 10000; ++n)
                name = QStringLiteral("%1 %2.png").arg(stem).arg(n);
            if (dir.exists(name)) {
                why = QStringLiteral("“%1”: couldn’t pick a free filename").arg(from.fileName());
                break;
            }
            const QString to = dir.filePath(name);
            const QString making = dir.filePath(u'.' + name + QStringLiteral(".making-") + QUuid::createUuid().toString(QUuid::Id128));
            QImageWriter writer(making, "png");
            if (!writer.write(cutout) || std::rename(QFile::encodeName(making).constData(), QFile::encodeName(to).constData()) != 0) {
                why = QStringLiteral("“%1”: %2").arg(name, writer.errorString());
                QFile::remove(making);
                break;
            }
            made.append(QUrl::fromLocalFile(to));
        }
        const bool ok = why.isEmpty();
        if (self) {
            QMetaObject::invokeMethod(self.data(), [self, id, made, ok, why] {
                if (!self)
                    return;
                if (!ok)
                    self->alert(made.isEmpty() ? QStringLiteral("The background couldn’t be removed.") : QStringLiteral("Some backgrounds couldn’t be removed."), why);
                Q_EMIT self->finished(id, made, ok);
            }, Qt::QueuedConnection);
        }
    });
    return id;
}

int FileOps::createPdf(const QList<QUrl> &urls)
{
    if (!pictures(urls))
        return -1;
    const QFileInfo first(urls.first().toLocalFile());
    const QDir dir(first.absolutePath());
    const QString stem = first.completeBaseName();
    QString name = stem + QStringLiteral(".pdf");
    for (int n = 2; dir.exists(name) && n < 10000; ++n)
        name = QStringLiteral("%1 %2.pdf").arg(stem).arg(n);
    if (dir.exists(name))
        return -1;
    const QString to = dir.filePath(name);
    const int id = ++m_next;
    QPointer<FileOps> self(this);
    (void)QtConcurrent::run([self, id, urls, to] {
        // Under a hidden name until it is whole.
        const QString made = QFileInfo(to).absolutePath() + QStringLiteral("/.") + QFileInfo(to).fileName()
            + QStringLiteral(".making-") + QUuid::createUuid().toString(QUuid::Id128);
        QString why;
        {
            QPdfWriter writer(made);
            writer.setCreator(QStringLiteral("Files"));
            writer.setResolution(72);
            writer.setPageMargins(QMarginsF(0, 0, 0, 0));
            QPainter painter;
            bool begun = false;
            for (const QUrl &url : urls) {
                const QFileInfo imgInfo(url.toLocalFile());
                if (!imgInfo.isFile()) {
                    why = QStringLiteral("“%1” is not a regular file.").arg(imgInfo.fileName());
                    break;
                }
                QImageReader reader(imgInfo.filePath());
                reader.setAutoTransform(true);
                const QSize imgSize = reader.size();
                if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                                          || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL)) {
                    why = QStringLiteral("“%1” is too large to include.").arg(imgInfo.fileName());
                    break;
                }
                const QImage picture = reader.read();
                if (picture.isNull()) {
                    why = QStringLiteral("“%1”: %2").arg(QFileInfo(url.toLocalFile()).fileName(), reader.errorString());
                    break;
                }
                // A page the picture's own size: its pixels by the
                // resolution it names, a point a pixel when it names none.
                const qreal perInch = picture.dotsPerMeterX() * 0.0254;
                const qreal scale = perInch >= 71 && perInch <= 1200 ? 72.0 / perInch : 1.0;
                writer.setPageSize(QPageSize(QSizeF(picture.width() * scale, picture.height() * scale), QPageSize::Point));
                writer.setPageMargins(QMarginsF(0, 0, 0, 0));
                if (!begun) {
                    if (!painter.begin(&writer)) {
                        why = QStringLiteral("The PDF couldn’t be written.");
                        break;
                    }
                    begun = true;
                } else {
                    writer.newPage();
                }
                painter.drawImage(QRectF(0, 0, writer.width(), writer.height()), picture);
            }
            if (begun)
                painter.end();
            else if (why.isEmpty())
                why = QStringLiteral("The PDF couldn’t be written.");
        }
        const bool ok = why.isEmpty() && std::rename(QFile::encodeName(made).constData(), QFile::encodeName(to).constData()) == 0;
        if (!ok)
            QFile::remove(made);
        if (self) {
            QMetaObject::invokeMethod(self.data(), [self, id, to, ok, why] {
                if (!self)
                    return;
                if (!ok)
                    self->alert(QStringLiteral("The PDF couldn’t be created."), why);
                Q_EMIT self->finished(id, ok ? QList<QUrl>{QUrl::fromLocalFile(to)} : QList<QUrl>(), ok);
            }, Qt::QueuedConnection);
        }
    });
    return id;
}

int FileOps::expand(const QList<QUrl> &urls)
{
    int last = -1;
    for (const QUrl &url : urls) {
        if (!url.isLocalFile())
            continue;
        last = ++m_next;
        expandOne(last, url, {});
    }
    return last;
}

// One archive, with the password typed for it if one was. Closed with a
// password it wasn't given, or not the right one: asked for, and tried
// again; Cancel there ends it with nothing said.
void FileOps::expandOne(int id, const QUrl &url, const QString &password)
{
    const QString destDir = Prefs::instance()->archiveDestinationDir(url.toLocalFile());
    auto *job = new ExpandJob(url.toLocalFile(), password, destDir, this);
    m_jobs->add(job, QStringLiteral("Archive Utility"), QStringLiteral("Expanding “%1”").arg(url.fileName()), QStringLiteral("archive"));
    connect(job, &KJob::result, this, [this, id, url, password](KJob *done) {
        const bool ok = !done->error();
        auto *expanded = static_cast<ExpandJob *>(done);
        if (!ok && expanded->locked()) {
            const QVariantList buttons = {QVariantMap{{QStringLiteral("text"), QStringLiteral("Cancel")}, {QStringLiteral("role"), QStringLiteral("cancel")}, {QStringLiteral("cancel"), true}},
                                          QVariantMap{{QStringLiteral("text"), QStringLiteral("OK")}, {QStringLiteral("role"), QStringLiteral("ok")}, {QStringLiteral("primary"), true}}};
            App::tell({{QStringLiteral("icon"), QStringLiteral("org.ambrosia.archive")},
                       {QStringLiteral("heading"), password.isEmpty() ? QStringLiteral("Enter the password for “%1”.").arg(url.fileName())
                                                                      : QStringLiteral("That password didn’t open “%1”. Try again.").arg(url.fileName())},
                       {QStringLiteral("secret"), true},
                       {QStringLiteral("buttons"), buttons}},
                      [this, id, url](const QString &role, const QString &typed) {
                          if (role == QLatin1String("ok") && !typed.isEmpty())
                              expandOne(id, url, typed);
                          else
                              Q_EMIT finished(id, {}, false);
                      });
            return;
        }
        if (ok) {
            const QString after = Prefs::instance()->archiveAfterExpand();
            if (after == QLatin1String("trash")) {
                KIO::trash(url, KIO::HideProgressInfo);
            } else if (after == QLatin1String("delete")) {
                QFile::remove(url.toLocalFile());
            }
        } else if (done->error() != KJob::KilledJobError) {
            alert(QStringLiteral("“%1” couldn’t be expanded.").arg(url.fileName()), done->errorText());
        }
        const QList<QUrl> select = (ok && Prefs::instance()->archiveRevealExpanded())
            ? QList<QUrl>{QUrl::fromLocalFile(expanded->made())}
            : QList<QUrl>();
        Q_EMIT finished(id, select, ok);
    });
    job->start();
}

int FileOps::copy(const QList<QUrl> &urls, const QUrl &dir)
{
    if (urls.isEmpty())
        return -1;
    // Into the folder they're in: copies beside them, as Duplicate makes.
    if (std::all_of(urls.begin(), urls.end(), [&](const QUrl &url) { return sameUrl(parentUrl(url), dir); }))
        return duplicate(urls);
    QList<QUrl> made;
    for (const QUrl &url : urls)
        made << childUrl(dir, url.fileName());
    KIO::CopyJob *job = KIO::copy(urls, dir, KIO::HideProgressInfo);
    FileUndoManager::self()->recordCopyJob(job);
    connect(job, &KJob::result, this, [](KJob *done) {
        if (!done->error())
            QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("complete")});
    });
    m_jobs->add(job, QStringLiteral("Copy"), QStringLiteral("Copying %1 to %2").arg(itemsWords(urls), folderWords(dir)), iconKindForUrls(urls));
    return start(job, made, QStringLiteral("Copy of ") + itemsText(urls));
}

int FileOps::move(const QList<QUrl> &urls, const QUrl &dir)
{
    // Not where they already are, nor into themselves.
    QList<QUrl> moving;
    for (const QUrl &url : urls)
        if (!sameUrl(parentUrl(url), dir) && !sameUrl(url, dir) && !url.isParentOf(dir))
            moving << url;
    if (moving.isEmpty())
        return -1;
    QList<QUrl> made;
    for (const QUrl &url : moving)
        made << childUrl(dir, url.fileName());
    KIO::CopyJob *job = KIO::move(moving, dir, KIO::HideProgressInfo);
    FileUndoManager::self()->recordCopyJob(job);
    m_jobs->add(job, QStringLiteral("Move"), QStringLiteral("Moving %1 to %2").arg(itemsWords(moving), folderWords(dir)), iconKindForUrls(moving));
    return start(job, made, QStringLiteral("Move of ") + itemsText(moving));
}

void FileOps::readTrash()
{
    const KConfig config(QStringLiteral("trashrc"), KConfig::SimpleConfig);
    const bool empty = config.group(QStringLiteral("Status")).readEntry("Empty", true);
    if (empty == m_trashEmpty)
        return;
    m_trashEmpty = empty;
    Q_EMIT trashChanged();
}

// Empties it, with the crumple of it going once it has (the sound theme's
// trash-empty), as the Dock's Empty Trash plays it.
static void emptyTrashNow()
{
    KIO::Job *job = KIO::emptyTrash();
    QObject::connect(job, &KJob::result, job, [](KJob *done) {
        if (!done->error())
            QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("trash-empty")});
    });
}

void FileOps::emptyTrash()
{
    // Files' Settings: Show warning before emptying the Trash.
    if (!Prefs::instance()->warnEmptyTrash()) {
        emptyTrashNow();
        return;
    }
    const QVariantList buttons = {QVariantMap{{QStringLiteral("text"), QStringLiteral("Cancel")}, {QStringLiteral("role"), QStringLiteral("cancel")}, {QStringLiteral("cancel"), true}},
                                  QVariantMap{{QStringLiteral("text"), QStringLiteral("Empty Trash")}, {QStringLiteral("role"), QStringLiteral("empty")}, {QStringLiteral("primary"), true}}};
    App::tell({{QStringLiteral("heading"), QStringLiteral("Are you sure you want to permanently erase the items in the Trash?")},
               {QStringLiteral("detail"), QStringLiteral("You can’t undo this action.")},
               {QStringLiteral("buttons"), buttons}},
              [](const QString &role, const QString &) {
                  if (role == QLatin1String("empty"))
                      emptyTrashNow();
              });
}

// Files' Settings: Remove items from the Trash after 30 days. KDE's trash
// does that itself, but only as something new is trashed (ktrashrc, which
// Prefs writes): this looks at what the home Trash holds now, by the day
// each item's record says it went in.
void FileOps::sweepTrash()
{
    if (!Prefs::instance()->trashExpires())
        return;
    QString dataDir = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (dataDir.isEmpty())
        dataDir = QDir::homePath() + QStringLiteral("/.local/share");
    const QString info = dataDir + QStringLiteral("/Trash/info");
    const QDateTime now = QDateTime::currentDateTime();
    QList<QUrl> old;
    const QStringList records = QDir(info).entryList({QStringLiteral("*.trashinfo")}, QDir::Files);
    for (const QString &record : records) {
        const QSettings file(info + QLatin1Char('/') + record, QSettings::IniFormat);
        const QDateTime went = QDateTime::fromString(file.value(QStringLiteral("Trash Info/DeletionDate")).toString(), Qt::ISODate);
        if (!went.isValid() || went.daysTo(now) <= Prefs::trashDays)
            continue;
        QUrl url;
        url.setScheme(QStringLiteral("trash"));
        url.setPath(QStringLiteral("/0-") + record.chopped(10));
        old << url;
    }
    if (!old.isEmpty())
        KIO::del(old, KIO::HideProgressInfo);
}

int FileOps::trash(const QList<QUrl> &urls)
{
    if (urls.isEmpty())
        return -1;
    KIO::CopyJob *job = KIO::trash(urls, KIO::HideProgressInfo);
    FileUndoManager::self()->recordJob(FileUndoManager::Trash, urls, QUrl(QStringLiteral("trash:/")), job);
    m_jobs->add(job, QStringLiteral("Move"), QStringLiteral("Moving %1 to the Trash").arg(itemsWords(urls)), iconKindForUrls(urls));
    // The thump of something landing in the Trash, once it has (the sound
    // theme's trash-fill, played by the theme package's helper).
    connect(job, &KJob::result, this, [](KJob *job) {
        if (!job->error())
            QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("trash-fill")});
    });
    // Finder calls it a move, since that is what it is.
    return start(job, {}, QStringLiteral("Move of ") + itemsText(urls));
}

void FileOps::deleteImmediately(const QList<QUrl> &urls)
{
    if (urls.isEmpty())
        return;
    const QString heading = urls.size() == 1
        ? QStringLiteral("Are you sure you want to delete %1?").arg(itemsText(urls))
        : QStringLiteral("Are you sure you want to delete %1 items?").arg(urls.size());
    const QString detail = urls.size() == 1
        ? QStringLiteral("This item will be deleted immediately. You can’t undo this action.")
        : QStringLiteral("These items will be deleted immediately. You can’t undo this action.");
    const QVariantList buttons = {
        QVariantMap{{QStringLiteral("text"), QStringLiteral("Cancel")}, {QStringLiteral("role"), QStringLiteral("cancel")}, {QStringLiteral("cancel"), true}},
        QVariantMap{{QStringLiteral("text"), QStringLiteral("Delete")}, {QStringLiteral("role"), QStringLiteral("delete")}, {QStringLiteral("primary"), true}},
    };
    App::tell({{QStringLiteral("heading"), heading},
               {QStringLiteral("detail"), detail},
               {QStringLiteral("buttons"), buttons}},
              [this, urls](const QString &role, const QString &) {
                  if (role != QLatin1String("delete"))
                      return;
                  KIO::DeleteJob *job = KIO::del(urls, KIO::HideProgressInfo);
                  m_jobs->add(job, QStringLiteral("Delete"), QStringLiteral("Deleting %1").arg(itemsWords(urls)), iconKindForUrls(urls));
                  connect(job, &KJob::result, this, [](KJob *done) {
                      if (!done->error())
                          QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("trash-empty")});
                  });
                  start(job, {}, QString());
              });
}

int FileOps::putBack(const QList<QUrl> &urls)
{
    if (urls.isEmpty())
        return -1;
    return start(KIO::restoreFromTrash(urls, KIO::HideProgressInfo), {}, QString());
}

void FileOps::copyToClipboard(const QList<QUrl> &urls)
{
    if (urls.isEmpty())
        return;
    auto *mime = new QMimeData;
    mime->setUrls(urls);
    KIO::setClipboardDataCut(mime, false);
    QStringList names;
    for (const QUrl &url : urls)
        names << (url.isLocalFile() ? url.toLocalFile() : url.toDisplayString());
    mime->setText(names.join(QLatin1Char('\n')));
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setMimeData(mime);
    else
        delete mime;
}

void FileOps::copyPathnames(const QList<QUrl> &urls)
{
    if (urls.isEmpty())
        return;
    QStringList paths;
    for (const QUrl &url : urls)
        paths << (url.isLocalFile() ? url.toLocalFile() : url.toDisplayString());
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(paths.join(QLatin1Char('\n')));
}

void FileOps::copyText(const QString &text) const
{
    if (!text.isEmpty()) {
        if (QClipboard *cb = QGuiApplication::clipboard())
            cb->setText(text);
    }
}

int FileOps::paste(const QUrl &dir, bool moving)
{
    QClipboard *cb = QGuiApplication::clipboard();
    const QMimeData *mime = cb ? cb->mimeData() : nullptr;
    if (!mime || !mime->hasUrls())
        return -1;
    const QList<QUrl> urls = mime->urls();
    if (moving || KIO::isClipboardDataCut(mime)) {
        const int id = move(urls, dir);
        if (!moving && id >= 0)
            cb->clear(); // what was cut is pasted once
        return id;
    }
    return copy(urls, dir);
}

bool FileOps::dropMoves(const QList<QUrl> &urls, const QUrl &dir) const
{
    if (dir.scheme() == QLatin1String("trash"))
        return true;
    if (!dir.isLocalFile()) {
        return std::all_of(urls.begin(), urls.end(), [&](const QUrl &url) { return url.scheme() == dir.scheme() && url.host() == dir.host(); });
    }
    struct stat to;
    if (::stat(QFile::encodeName(dir.toLocalFile()).constData(), &to) != 0)
        return false;
    return std::all_of(urls.begin(), urls.end(), [&](const QUrl &url) {
        struct stat from;
        return url.isLocalFile() && ::stat(QFile::encodeName(url.toLocalFile()).constData(), &from) == 0 && from.st_dev == to.st_dev;
    });
}

void FileOps::undo()
{
    FileUndoManager *undo = FileUndoManager::self();
    if (tagsNext() || (!undo->isUndoAvailable() && !m_tagUndo.isEmpty())) {
        const TagStep step = m_tagUndo.takeLast();
        Tags::instance()->restore(step.urls, step.before);
        m_redo.append(RedoStep{true, step});
        Q_EMIT undoChanged();
        return;
    }
    if (!undo->isUndoAvailable())
        return;
    m_redo.append(RedoStep{false, TagStep{}});
    const QString kio = finderWords(undo->undoText());
    const QString label = m_labels.value(undo->currentCommandSerialNumber(), kio);
    undoUi->ask = label != QLatin1String("New Folder");
    m_redoLabels.append({kio, label});
    undo->undo();
}

void FileOps::redo()
{
    FileUndoManager *undo = FileUndoManager::self();
    if (!m_redo.isEmpty() && m_redo.last().tags) {
        TagStep step = m_redo.takeLast().step;
        Tags::instance()->restore(step.urls, step.after);
        step.kioBelow = kioTop();
        m_tagUndo.append(step);
        Q_EMIT undoChanged();
        return;
    }
    if (!undo->isRedoAvailable())
        return;
    if (!m_redo.isEmpty())
        m_redo.removeLast();
    if (!m_redoLabels.isEmpty() && m_redoLabels.last().kio == finderWords(undo->redoText()))
        m_redone = m_redoLabels.takeLast().label;
    undo->redo();
}
