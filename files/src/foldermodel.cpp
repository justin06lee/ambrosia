#include "foldermodel.h"
#include "thumbnailer.h"

#include "contents.h"
#include "format.h"
#include "index.h"
#include "metadata.h"
#include "prefs.h"
#include "sortkey.h"
#include "tags.h"

#include <KApplicationTrader>
#include <KIO/ListJob>
#include <KIO/UDSEntry>
#include <KService>
#include <kdirnotify.h>

#include <QCollator>
#include <QCoreApplication>
#include <QDate>
#include <QDateTime>
#include <QDBusConnection>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QImageReader>
#include <QMimeDatabase>
#include <QPointer>
#include <QRegularExpression>
#include <QStandardPaths>
#include <QThreadPool>
#include <QTimer>
#include <QUrlQuery>

#include <QElapsedTimer>

#include <algorithm>
#include <atomic>
#include <cstddef>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <malloc.h>
#include <numeric>
#include <functional>
#include <optional>
#include <string_view>
#include <thread>
#include <unordered_set>
#include <utility>

#include <dirent.h>
#include <fcntl.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <unistd.h>

namespace {

struct Dirent64 {
    quint64 ino;
    qint64 off;
    unsigned short reclen;
    unsigned char type;
    char name[];
};

using Listing = FolderModel::Listing;

// The listings models show now, by folder and order: a model opening a folder
// another one has open (the Columns view's next column, as the window moves
// into it) shows it at once. Listings never change once made.
using OpenListings = QHash<QString, std::weak_ptr<const Listing>>;
OpenListings &openListings()
{
    static OpenListings listings;
    return listings;
}
QString listingKey(const QUrl &url, const QString &column, bool ascending, bool hidden, const QString &groupBy = QStringLiteral("none"))
{
    return url.toString() + QLatin1Char('\n') + column + QLatin1Char(ascending ? '+' : '-')
        + QLatin1Char(hidden ? 'h' : ' ') + QLatin1Char('/') + groupBy;
}

// FILES_TRACE=1 prints how long each stage of a listing takes.
const bool trace = std::getenv("FILES_TRACE") != nullptr;
void stage(QElapsedTimer &clock, const char *what)
{
    if (trace)
        std::fprintf(stderr, "files: %-8s %7.2f ms\n", what, clock.nsecsElapsed() / 1e6);
    clock.restart();
}
using Entry = FolderModel::Entry;

quint32 addString(Listing &l, const char *s, size_t len)
{
    const auto offset = quint32(l.strings.size());
    l.strings.append(s, len);
    l.strings.push_back('\0');
    return offset;
}

QString errorText(int error)
{
    switch (error) {
    case EACCES:
    case EPERM:
        return QStringLiteral("You don't have permission to see its contents.");
    case ENOENT:
        return QStringLiteral("The folder can't be found.");
    case ENOTDIR:
        return QStringLiteral("It isn't a folder.");
    default:
        return QString::fromLocal8Bit(strerror(error));
    }
}

// A package's size: what the files in it come to (it has no folders of its
// own to go into); -1 when it can't be read.
qint64 packageSize(int dirfd, const char *name)
{
    const int fd = openat(dirfd, name, O_RDONLY | O_DIRECTORY | O_CLOEXEC);
    if (fd < 0)
        return -1;
    DIR *d = fdopendir(fd);
    if (!d) {
        ::close(fd);
        return -1;
    }
    qint64 size = 0;
    while (const dirent *e = readdir(d)) {
        struct stat st;
        if (e->d_name[0] != '.' && fstatat(fd, e->d_name, &st, AT_SYMLINK_NOFOLLOW) == 0 && S_ISREG(st.st_mode))
            size += st.st_size;
    }
    closedir(d);
    return size;
}

// Fills in type, size and modification time for entries [begin, end).
void statRange(int dirfd, Listing &l, size_t begin, size_t end)
{
    struct statx sx;
    const unsigned mask = STATX_TYPE | STATX_MODE | STATX_SIZE | STATX_MTIME | STATX_ATIME;
    for (size_t i = begin; i < end; ++i) {
        Entry &e = l.entries[i];
        const char *name = l.strings.data() + e.name;
        if (statx(dirfd, name, AT_SYMLINK_NOFOLLOW | AT_STATX_DONT_SYNC, mask, &sx) != 0)
            continue;
        e.flags &= ~FolderModel::Missing;
        if (S_ISLNK(sx.stx_mode)) {
            // A link shows as what it points to, as Finder shows aliases.
            e.flags |= FolderModel::Symlink;
            if (statx(dirfd, name, AT_STATX_DONT_SYNC, mask, &sx) != 0)
                continue;
        }
        // (A package, a folder that is one document, is listed as a file.)
        if (S_ISDIR(sx.stx_mode) && !Format::isPackage(name, strlen(name)))
            e.flags |= FolderModel::Dir;
        else
            e.flags &= ~FolderModel::Dir;
        e.size = S_ISDIR(sx.stx_mode) ? ((e.flags & FolderModel::Dir) ? -1 : packageSize(dirfd, name)) : qint64(sx.stx_size);
        e.mtime = sx.stx_mtime.tv_sec;
        e.atime = sx.stx_atime.tv_sec;
    }
}

enum class Column { Name, Date, Size, Kind, Opened };

Column columnOf(const QString &name)
{
    if (name == QLatin1String("date"))
        return Column::Date;
    if (name == QLatin1String("size"))
        return Column::Size;
    if (name == QLatin1String("kind"))
        return Column::Kind;
    if (name == QLatin1String("opened"))
        return Column::Opened;
    return Column::Name;
}

// Reads a folder's names with getdents64 into l and returns the folder, open
// for statAll, or -1 (with l.error set).
int readNames(const QString &path, bool showHidden, Listing &l)
{
    const int fd = ::open(QFile::encodeName(path).constData(), O_RDONLY | O_DIRECTORY | O_CLOEXEC);
    if (fd < 0) {
        l.error = errorText(errno);
        return -1;
    }
    // The first read is small so a huge folder's first names come at once;
    // after that 1 MiB reads keep the number of calls down.
    std::vector<char> buffer(32 * 1024);
    for (;;) {
        const long n = syscall(SYS_getdents64, fd, buffer.data(), buffer.size());
        if (n < 0) {
            if (errno == EINTR)
                continue;
            l.error = errorText(errno);
            break;
        }
        if (n == 0)
            break;
        for (long offset = 0; offset + long(offsetof(Dirent64, name)) <= n;) {
            const auto *d = reinterpret_cast<const Dirent64 *>(buffer.data() + offset);
            if (d->reclen < offsetof(Dirent64, name) || offset + d->reclen > n)
                break;
            offset += d->reclen;
            const size_t len = strnlen(d->name, d->reclen - offsetof(Dirent64, name));
            if (d->name[0] == '.' && (len == 1 || (len == 2 && d->name[1] == '.')))
                continue;
            const bool hidden = d->name[0] == '.';
            if (hidden && !showHidden)
                continue;
            Entry e;
            e.name = e.display = addString(l, d->name, len);
            e.flags = (d->type == DT_DIR && !Format::isPackage(d->name, len) ? FolderModel::Dir : 0) | (hidden ? FolderModel::Hidden : 0);
            l.entries.push_back(e);
        }
        if (buffer.size() < (1u << 20))
            buffer.resize(1u << 20);
    }
    return fd;
}

// statx costs about half a microsecond an entry: big folders split it
// across threads.
void statAll(int fd, Listing &l)
{
    const size_t count = l.entries.size();
    const size_t threads = count < 4096 ? 1 : std::clamp<size_t>(std::thread::hardware_concurrency() / 2, 1, 8);
    if (threads == 1) {
        statRange(fd, l, 0, count);
        return;
    }
    std::vector<std::thread> pool;
    const size_t chunk = (count + threads - 1) / threads;
    for (size_t t = 0; t < threads; ++t) {
        const size_t begin = t * chunk, end = std::min(count, begin + chunk);
        if (begin < end)
            pool.emplace_back(statRange, fd, std::ref(l), begin, end);
    }
    for (auto &thread : pool)
        thread.join();
}

// Name-order keys for a listing: byte keys when every name is ASCII (with
// each key's first 8 bytes as an integer, so most comparisons never touch
// the strings), ICU keys otherwise.
struct Keys {
    bool ascii = true;
    std::string bytes;
    std::vector<quint32> at;
    std::vector<quint64> prefix;
    std::vector<QCollatorSortKey> icu;

    int compare(const Listing &l, quint32 a, quint32 b) const
    {
        if (ascii) {
            if (prefix[a] != prefix[b])
                return prefix[a] < prefix[b] ? -1 : 1;
            return std::string_view(bytes.data() + at[a], at[a + 1] - at[a])
                .compare(std::string_view(bytes.data() + at[b], at[b + 1] - at[b]));
        }
        const int c = icu[a].compare(icu[b]);
        return c != 0 ? c : std::strcmp(l.strings.data() + l.entries[a].display, l.strings.data() + l.entries[b].display);
    }
};

Keys makeKeys(const Listing &l)
{
    Keys k;
    const size_t n = l.entries.size();
    k.at.resize(n + 1);
    k.bytes.reserve(n * 24);
    for (size_t i = 0; i < n && k.ascii; ++i) {
        k.at[i] = quint32(k.bytes.size());
        k.ascii = SortKey::append(l.strings.data() + l.entries[i].display, k.bytes);
    }
    if (k.ascii) {
        k.at[n] = quint32(k.bytes.size());
        k.prefix.resize(n);
        for (size_t i = 0; i < n; ++i) {
            quint64 p = 0;
            const size_t len = k.at[i + 1] - k.at[i];
            for (size_t j = 0; j < 8; ++j)
                p = p << 8 | (j < len ? quint8(k.bytes[k.at[i] + j]) : 0);
            k.prefix[i] = p;
        }
        return k;
    }
    k.bytes.clear();
    QCollator collator;
    collator.setNumericMode(true);
    collator.setCaseSensitivity(Qt::CaseInsensitive);
    k.icu.reserve(n);
    for (size_t i = 0; i < n; ++i)
        k.icu.push_back(collator.sortKey(QString::fromUtf8(l.strings.data() + l.entries[i].display)));
    return k;
}

// Files' Settings: folders before everything else when the order is by
// name, whichever way it runs (Prefs::foldersFirst, kept here for the
// sorting threads).
std::atomic<bool> foldersOnTop{false};

// The listing's order by a column, or only its first `limit` rows. Big
// folders sort in parallel: chunks on threads, then merged pairwise.
enum class GroupMode { None, Name, Kind, Date, Size };

GroupMode groupModeOf(const QString &g)
{
    if (g == QLatin1String("name")) return GroupMode::Name;
    if (g == QLatin1String("kind")) return GroupMode::Kind;
    if (g == QLatin1String("date")) return GroupMode::Date;
    if (g == QLatin1String("size")) return GroupMode::Size;
    return GroupMode::None;
}

std::pair<int, QString> groupInfoOf(const Entry &e, const QString &displayName, const QString &kindText, GroupMode mode, const QDate &today)
{
    switch (mode) {
    case GroupMode::None:
        return {0, QString()};
    case GroupMode::Name: {
        const QChar ch = displayName.isEmpty() ? QChar() : displayName.at(0).toUpper();
        if (ch.isLetter())
            return {int(ch.unicode()), QString(ch)};
        return {0, QStringLiteral("#")};
    }
    case GroupMode::Kind: {
        if (e.flags & FolderModel::App) return {1, QStringLiteral("Applications")};
        if (e.flags & FolderModel::Dir) return {0, QStringLiteral("Folders")};
        if (e.flags & FolderModel::Symlink) return {9, QStringLiteral("Aliases")};
        const QString k = kindText.toLower();
        if (k.contains(QLatin1String("image")) || k.contains(QLatin1String("picture")) || k.contains(QLatin1String("jpeg"))
            || k.contains(QLatin1String("png")) || k.contains(QLatin1String("gif")) || k.contains(QLatin1String("webp"))
            || k.contains(QLatin1String("svg")) || k.contains(QLatin1String("tiff")) || k.contains(QLatin1String("heic"))
            || k.contains(QLatin1String("bitmap")) || k.contains(QLatin1String("icon")))
            return {2, QStringLiteral("Images")};
        if (k.contains(QLatin1String("pdf")))
            return {3, QStringLiteral("PDF Documents")};
        if (k.contains(QLatin1String("audio")) || k.contains(QLatin1String("music")) || k.contains(QLatin1String("mp3"))
            || k.contains(QLatin1String("flac")) || k.contains(QLatin1String("wav")) || k.contains(QLatin1String("aac"))
            || k.contains(QLatin1String("playlist")))
            return {4, QStringLiteral("Music")};
        if (k.contains(QLatin1String("video")) || k.contains(QLatin1String("movie")) || k.contains(QLatin1String("quicktime"))
            || k.contains(QLatin1String("mpeg-4")) || k.contains(QLatin1String("matroska")))
            return {5, QStringLiteral("Movies")};
        if (k.contains(QLatin1String("archive")) || k.contains(QLatin1String("zip")) || k.contains(QLatin1String("tar"))
            || k.contains(QLatin1String("compressed")) || k.contains(QLatin1String("disk image")))
            return {6, QStringLiteral("Archives")};
        if (k.contains(QLatin1String("source")) || k.contains(QLatin1String("script")) || k.contains(QLatin1String("json"))
            || k.contains(QLatin1String("xml")) || k.contains(QLatin1String("yaml")) || k.contains(QLatin1String("html"))
            || k.contains(QLatin1String("css")) || k.contains(QLatin1String("qml")) || k.contains(QLatin1String("code"))
            || k.contains(QLatin1String("python")) || k.contains(QLatin1String("javascript")) || k.contains(QLatin1String("c++")))
            return {7, QStringLiteral("Developer")};
        if (k.contains(QLatin1String("document")) || k.contains(QLatin1String("text")) || k.contains(QLatin1String("spreadsheet"))
            || k.contains(QLatin1String("presentation")) || k.contains(QLatin1String("markdown")) || k.contains(QLatin1String("word")))
            return {8, QStringLiteral("Documents")};
        return {10, QStringLiteral("Other")};
    }
    case GroupMode::Date: {
        if (e.mtime <= 0)
            return {99999, QStringLiteral("Earlier")};
        const QDate d = QDateTime::fromSecsSinceEpoch(e.mtime).date();
        const qint64 days = d.daysTo(today);
        if (days <= 0) return {0, QStringLiteral("Today")};
        if (days == 1) return {1, QStringLiteral("Yesterday")};
        if (days <= 7) return {2, QStringLiteral("Previous 7 Days")};
        if (days <= 30) return {3, QStringLiteral("Previous 30 Days")};
        if (d.year() == today.year()) return {4, QStringLiteral("Earlier This Year")};
        return {10000 - d.year(), QString::number(d.year())};
    }
    case GroupMode::Size: {
        if (e.flags & FolderModel::Dir) return {0, QStringLiteral("Folders")};
        if (e.size <= 0) return {6, QStringLiteral("Zero Bytes")};
        if (e.size < 100LL * 1024) return {5, QStringLiteral("Under 100 KB")};
        if (e.size < 1024LL * 1024) return {4, QStringLiteral("100 KB to 1 MB")};
        if (e.size < 100LL * 1024 * 1024) return {3, QStringLiteral("1 MB to 100 MB")};
        if (e.size < 1024LL * 1024 * 1024) return {2, QStringLiteral("100 MB to 1 GB")};
        return {1, QStringLiteral("1 GB and Larger")};
    }
    }
    return {0, QString()};
}

std::vector<quint32> sortedOrder(const Listing &l, const Keys &keys, Column column, bool ascending, size_t limit = SIZE_MAX, GroupMode groupMode = GroupMode::None)
{
    const size_t n = l.entries.size();
    std::vector<QString> kinds;
    if (column == Column::Kind || groupMode == GroupMode::Kind) {
        QHash<QString, QString> cache;
        kinds.reserve(n);
        for (size_t i = 0; i < n; ++i) {
            if (l.entries[i].flags & FolderModel::Symlink) {
                kinds.push_back(QStringLiteral("Alias"));
                continue;
            }
            const QString name = QString::fromUtf8(l.strings.data() + l.entries[i].display);
            const bool dir = l.entries[i].flags & FolderModel::Dir;
            const QString ext = dir ? QString() : name.section(QLatin1Char('.'), -1).toLower();
            auto it = cache.find(ext);
            if (it == cache.end())
                it = cache.insert(ext, Format::kind(name, dir));
            kinds.push_back(*it);
        }
    }
    std::vector<int> groupRanks;
    if (groupMode != GroupMode::None) {
        groupRanks.reserve(n);
        const QDate today = QDate::currentDate();
        for (size_t i = 0; i < n; ++i) {
            const QString display = groupMode == GroupMode::Name ? QString::fromUtf8(l.strings.data() + l.entries[i].display) : QString();
            const QString &kind = groupMode == GroupMode::Kind ? kinds[i] : QString();
            groupRanks.push_back(groupInfoOf(l.entries[i], display, kind, groupMode, today).first);
        }
    }
    const bool foldersFirst = groupMode == GroupMode::None && column == Column::Name && foldersOnTop.load();
    auto less = [&](quint32 a, quint32 b) {
        if (groupMode != GroupMode::None && groupRanks[a] != groupRanks[b])
            return groupRanks[a] < groupRanks[b];
        const Entry &x = l.entries[a], &y = l.entries[b];
        if (foldersFirst && ((x.flags ^ y.flags) & FolderModel::Dir))
            return bool(x.flags & FolderModel::Dir);
        int c = 0;
        switch (column) {
        case Column::Date:
            c = x.mtime < y.mtime ? -1 : x.mtime > y.mtime ? 1 : 0;
            break;
        case Column::Size:
            c = x.size < y.size ? -1 : x.size > y.size ? 1 : 0;
            break;
        case Column::Opened:
            c = x.atime < y.atime ? -1 : x.atime > y.atime ? 1 : 0;
            break;
        case Column::Kind:
            c = kinds[a].compare(kinds[b], Qt::CaseInsensitive);
            break;
        case Column::Name:
            break;
        }
        if (c == 0)
            c = keys.compare(l, a, b);
        return ascending ? c < 0 : c > 0;
    };
    std::vector<quint32> order(n);
    std::iota(order.begin(), order.end(), 0);
    if (limit < n) {
        std::partial_sort(order.begin(), order.begin() + limit, order.end(), less);
        order.resize(limit);
        return order;
    }
    const size_t threads = n < 50000 ? 1 : std::clamp<size_t>(std::thread::hardware_concurrency() / 2, 2, 8);
    if (threads == 1) {
        std::sort(order.begin(), order.end(), less);
        return order;
    }
    std::vector<size_t> bounds;
    for (size_t t = 0; t <= threads; ++t)
        bounds.push_back(n * t / threads);
    std::vector<std::thread> pool;
    for (size_t t = 0; t < threads; ++t)
        pool.emplace_back([&, t] { std::sort(order.begin() + bounds[t], order.begin() + bounds[t + 1], less); });
    for (auto &thread : pool)
        thread.join();
    while (bounds.size() > 2) {
        std::vector<size_t> merged;
        pool.clear();
        for (size_t i = 0; i + 2 < bounds.size(); i += 2) {
            const size_t a = bounds[i], m = bounds[i + 1], b = bounds[i + 2];
            pool.emplace_back([&, a, m, b] { std::inplace_merge(order.begin() + a, order.begin() + m, order.begin() + b, less); });
            merged.push_back(a);
        }
        if ((bounds.size() - 1) % 2 == 1)
            merged.push_back(bounds[bounds.size() - 2]);
        merged.push_back(n);
        for (auto &thread : pool)
            thread.join();
        bounds.swap(merged);
    }
    return order;
}

void permute(Listing &l, const std::vector<quint32> &order)
{
    std::vector<Entry> sorted;
    sorted.reserve(order.size());
    for (quint32 i : order)
        sorted.push_back(l.entries[i]);
    l.entries.swap(sorted);
    if (!l.urls.empty()) {
        std::vector<QUrl> urls;
        urls.reserve(order.size());
        for (quint32 i : order)
            urls.push_back(l.urls[i]);
        l.urls.swap(urls);
    }
}

void sortListing(Listing &l, const QString &column, bool ascending, const QString &groupBy = QStringLiteral("none"))
{
    QElapsedTimer clock;
    clock.start();
    const Keys keys = makeKeys(l);
    stage(clock, "keys");
    const auto order = sortedOrder(l, keys, columnOf(column), ascending, SIZE_MAX, groupModeOf(groupBy));
    stage(clock, "sort");
    permute(l, order);
}

// How a reread of a folder lines up with the listing before it: for each new
// entry, the old entry it continues, or -1 when it's new or the sort moved
// it. What stays is the longest run of entries in the same order in both
// (patience sorting), so a view takes out and puts in only the rest.
std::vector<qint32> matchListings(const Listing &before, const Listing &after)
{
    std::unordered_map<std::string_view, quint32> old;
    old.reserve(before.entries.size());
    for (quint32 i = 0; i < before.entries.size(); ++i)
        old.emplace(before.strings.data() + before.entries[i].name, i);
    std::vector<qint32> from(after.entries.size(), -1);
    for (quint32 i = 0; i < after.entries.size(); ++i) {
        const Entry &e = after.entries[i];
        const auto it = old.find(after.strings.data() + e.name);
        if (it != old.end() && (before.entries[it->second].flags & FolderModel::Dir) == (e.flags & FolderModel::Dir))
            from[i] = qint32(it->second);
    }
    std::vector<quint32> tails; // the new entry ending the best run of each length
    std::vector<qint32> prev(from.size(), -1);
    for (quint32 i = 0; i < from.size(); ++i) {
        if (from[i] < 0)
            continue;
        const auto at = std::lower_bound(tails.begin(), tails.end(), from[i], [&](quint32 t, qint32 v) { return from[t] < v; });
        if (at != tails.begin())
            prev[i] = qint32(*(at - 1));
        if (at == tails.end())
            tails.push_back(i);
        else
            *at = i;
    }
    std::vector<qint32> kept(from.size(), -1);
    for (qint32 i = tails.empty() ? -1 : qint32(tails.back()); i >= 0; i = prev[i])
        kept[i] = from[i];
    return kept;
}

// A local folder, sorted. A big one sorted by name shows its first
// screenful (`first`) before every entry is stat'ed and sorted.
std::shared_ptr<Listing> listLocal(const QString &path, bool showHidden, const QString &column, bool ascending,
                                   const std::function<void(std::shared_ptr<Listing>)> &first,
                                   const QString &groupBy = QStringLiteral("none"))
{
    QElapsedTimer clock;
    clock.start();
    auto l = std::make_shared<Listing>();
    const int fd = readNames(path, showHidden, *l);
    stage(clock, "names");
    if (fd < 0)
        return l;
    const Keys keys = makeKeys(*l);
    stage(clock, "keys");
    const Column by = columnOf(column);
    const GroupMode gm = groupModeOf(groupBy);
    if (l->entries.size() > 20000 && by == Column::Name && gm == GroupMode::None) {
        auto top = std::make_shared<Listing>();
        for (quint32 i : sortedOrder(*l, keys, by, ascending, 256, GroupMode::None)) {
            Entry e = l->entries[i];
            e.name = e.display = addString(*top, l->strings.data() + e.name, strlen(l->strings.data() + e.name));
            top->entries.push_back(e);
        }
        statAll(fd, *top);
        first(top);
        stage(clock, "first");
    }
    statAll(fd, *l);
    ::close(fd);
    stage(clock, "stat");
    const auto order = sortedOrder(*l, keys, by, ascending, SIZE_MAX, gm);
    stage(clock, "sort");
    permute(*l, order);
    return l;
}

// Lists a folder through KIO; `done` gets it, unsorted, on the GUI thread.
KJob *listWithKio(QObject *context, const QUrl &base, bool showHidden, const std::function<void(std::shared_ptr<Listing>)> &done)
{
    auto listing = std::make_shared<Listing>();
    auto *job = KIO::listDir(base, KIO::HideProgressInfo);
    QObject::connect(job, &KIO::ListJob::entries, context, [listing, base, showHidden](KIO::Job *, const KIO::UDSEntryList &list) {
        for (const KIO::UDSEntry &u : list) {
            const QString name = u.stringValue(KIO::UDSEntry::UDS_NAME);
            if (name.isEmpty() || name == QLatin1String(".") || name == QLatin1String(".."))
                continue;
            QString display = u.stringValue(KIO::UDSEntry::UDS_DISPLAY_NAME);
            if (display.isEmpty())
                display = name;
            const bool hidden = display.startsWith(QLatin1Char('.'));
            if (hidden && !showHidden)
                continue;
            const QByteArray n = name.toUtf8(), d = display.toUtf8();
            Entry e;
            e.name = addString(*listing, n.constData(), n.size());
            e.display = addString(*listing, d.constData(), d.size());
            e.flags = (u.isDir() && !Format::isPackage(name) ? FolderModel::Dir : 0) | (hidden ? FolderModel::Hidden : 0);
            e.size = u.isDir() ? -1 : u.numberValue(KIO::UDSEntry::UDS_SIZE, -1);
            e.mtime = u.numberValue(KIO::UDSEntry::UDS_MODIFICATION_TIME, 0);
            e.atime = u.numberValue(KIO::UDSEntry::UDS_ACCESS_TIME, e.mtime);
            const QString target = u.stringValue(KIO::UDSEntry::UDS_URL);
            QUrl url = target.isEmpty() ? base : QUrl(target);
            if (target.isEmpty())
                url.setPath(base.path() + (base.path().endsWith(QLatin1Char('/')) ? QString() : QStringLiteral("/")) + name);
            listing->entries.push_back(e);
            listing->urls.push_back(url);
        }
    });
    QObject::connect(job, &KJob::result, context, [job, listing, done] {
        if (job->error() && job->error() != KJob::KilledJobError)
            listing->error = job->errorString();
        done(listing);
    });
    return job;
}

// What a search: URL asks for.
struct Search {
    Index::Query query;
    QString text, mode, kind, title;
};

Search parseSearch(const QUrl &url)
{
    const QUrlQuery items(url);
    Search s;
    s.text = items.queryItemValue(QStringLiteral("q"), QUrl::FullyDecoded).trimmed();
    static const QRegularExpression space(QStringLiteral("\\s+"));
    s.query.words = s.text.split(space, Qt::SkipEmptyParts);
    s.query.tag = items.queryItemValue(QStringLiteral("tag"), QUrl::FullyDecoded);
    const QUrl in(items.queryItemValue(QStringLiteral("in"), QUrl::FullyDecoded));
    if (in.isLocalFile())
        s.query.scope = in.toLocalFile();
    s.mode = items.queryItemValue(QStringLiteral("mode"));
    s.kind = items.queryItemValue(QStringLiteral("kind"));
    s.title = items.queryItemValue(QStringLiteral("title"), QUrl::FullyDecoded).trimmed();
    if (s.query.words.isEmpty() && s.query.tag.isEmpty() && !s.kind.isEmpty() && s.kind != QLatin1String("any"))
        s.query.all = true;
    return s;
}

// Finder's Kind criterion, judged from the name as Finder's kinds are.
bool ofKind(const QString &kind, const QString &name, bool dir)
{
    if (kind.isEmpty() || kind == QLatin1String("any"))
        return true;
    if (kind == QLatin1String("folder"))
        return dir;
    if (dir)
        return false;
    static const QMimeDatabase mimes;
    const QMimeType type = mimes.mimeTypeForFile(name, QMimeDatabase::MatchExtension);
    const QString mime = type.name();
    static const QStringList archives = {
        QStringLiteral("application/zip"), QStringLiteral("application/x-tar"), QStringLiteral("application/gzip"),
        QStringLiteral("application/x-compressed-tar"), QStringLiteral("application/x-7z-compressed"), QStringLiteral("application/x-xz"),
        QStringLiteral("application/x-xz-compressed-tar"), QStringLiteral("application/x-bzip2"), QStringLiteral("application/x-bzip2-compressed-tar"),
        QStringLiteral("application/zstd"), QStringLiteral("application/x-zstd-compressed-tar"), QStringLiteral("application/vnd.rar"),
        QStringLiteral("application/x-rar"), QStringLiteral("application/x-archive"),
    };
    if (kind == QLatin1String("image"))
        return mime.startsWith(QLatin1String("image/"));
    if (kind == QLatin1String("movie"))
        return mime.startsWith(QLatin1String("video/"));
    if (kind == QLatin1String("music"))
        return mime.startsWith(QLatin1String("audio/"));
    if (kind == QLatin1String("pdf"))
        return mime == QLatin1String("application/pdf");
    if (kind == QLatin1String("text"))
        return type.inherits(QStringLiteral("text/plain"));
    if (kind == QLatin1String("archive"))
        return archives.contains(mime);
    if (kind == QLatin1String("application"))
        return mime == QLatin1String("application/x-desktop") || mime == QLatin1String("application/vnd.appimage")
            || mime == QLatin1String("application/x-executable");
    if (kind == QLatin1String("presentation"))
        return mime.contains(QLatin1String("presentation")) || mime.contains(QLatin1String("powerpoint"));
    if (kind == QLatin1String("document"))
        return type.inherits(QStringLiteral("text/plain")) || mime == QLatin1String("application/pdf")
            || mime.startsWith(QLatin1String("application/vnd.")) || mime == QLatin1String("application/msword")
            || mime == QLatin1String("application/rtf");
    return true;
}

// Stats a search listing's items, leaving out the ones gone since.
// Returns whether any went.
bool statPaths(Listing &l)
{
    for (Entry &e : l.entries)
        e.flags |= FolderModel::Missing;
    statAll(AT_FDCWD, l);
    const auto gone = std::remove_if(l.entries.begin(), l.entries.end(), [](const Entry &e) { return e.flags & FolderModel::Missing; });
    const bool any = gone != l.entries.end();
    l.entries.erase(gone, l.entries.end());
    return any;
}

// Search results as a listing, each named by its path's last part. The
// index knows which are folders, so they show before they're stat'ed
// (stat: now, when the order needs sizes or dates).
std::shared_ptr<Listing> listPaths(const std::vector<std::string> &paths, const std::vector<bool> &dirs, const QString &kind, bool stat)
{
    auto l = std::make_shared<Listing>();
    l->paths = true;
    l->entries.reserve(paths.size());
    l->strings.reserve(paths.size() * 64);
    for (size_t i = 0; i < paths.size(); ++i) {
        const std::string &p = paths[i];
        const size_t slash = p.rfind('/');
        const size_t base = slash == std::string::npos ? 0 : slash + 1;
        const bool dir = i < dirs.size() && dirs[i] && !Format::isPackage(p.data() + base, p.size() - base);
        if (!ofKind(kind, QString::fromUtf8(p.data() + base, qsizetype(p.size() - base)), dir))
            continue;
        Entry e;
        e.name = addString(*l, p.data(), p.size());
        e.display = addString(*l, p.data() + base, p.size() - base);
        e.flags = dir ? FolderModel::Dir : 0;
        l->entries.push_back(e);
    }
    if (stat)
        statPaths(*l);
    return l;
}

// The installed applications as a listing: the desktop entries a launcher
// shows (none hidden, none another desktop's), each file under its
// application's name, with the icon it asks for. No sizes: an entry's own
// says nothing about its application's.
std::shared_ptr<Listing> listApplications()
{
    auto l = std::make_shared<Listing>();
    l->paths = true;
    const KService::List apps = KApplicationTrader::query([](const KService::Ptr &app) {
        return app->isApplication() && !app->isDeleted() && !app->noDisplay();
    });
    std::unordered_set<std::string> seen;
    for (const KService::Ptr &app : apps) {
        QString path = app->entryPath();
        if (QDir::isRelativePath(path))
            path = QStandardPaths::locate(QStandardPaths::ApplicationsLocation, path);
        const QByteArray file = QFile::encodeName(path), name = app->name().toUtf8(), icon = app->icon().toUtf8();
        if (path.isEmpty() || name.isEmpty() || !seen.insert(file.toStdString()).second)
            continue;
        Entry e;
        e.name = addString(*l, file.constData(), file.size());
        e.display = addString(*l, name.constData(), name.size());
        e.icon = addString(*l, icon.constData(), icon.size());
        e.flags = FolderModel::App;
        l->entries.push_back(e);
    }
    statPaths(*l);
    for (Entry &e : l->entries)
        e.size = -1;
    return l;
}

}

FolderModel::FolderModel(QObject *parent)
    : QAbstractListModel(parent)
    , m_listing(std::make_shared<Listing>())
    , m_watcher(new QFileSystemWatcher(this))
    , m_reload(new QTimer(this))
{
    // Changes come in bursts (a copy writes many files): reread once they
    // settle.
    m_reload->setSingleShot(true);
    m_reload->setInterval(150);
    foldersOnTop = Prefs::instance()->foldersFirst();
    connect(Prefs::instance(), &Prefs::foldersFirstChanged, this, [this] {
        foldersOnTop = Prefs::instance()->foldersFirst();
        if (columnOf(m_sortColumn) == Column::Name)
            resort();
    });
    connect(Prefs::instance(), &Prefs::showAllExtensionsChanged, this, [this] {
        if (rowCount() > 0)
            Q_EMIT dataChanged(index(0), index(rowCount() - 1), {DisplayNameRole});
    });
    connect(Prefs::instance(), &Prefs::hideExtensionChanged, this, [this](const QUrl &url) {
        for (const int row : rowsOf({url}))
            if (row >= 0)
                Q_EMIT dataChanged(index(row), index(row), {DisplayNameRole});
    });
    // Tags live in an attribute no folder watch sees change: Files says so
    // itself when it tags something.
    connect(Tags::instance(), &Tags::changed, this, [this](const QList<QUrl> &urls) {
        for (const int row : rowsOf(urls))
            if (row >= 0)
                Q_EMIT dataChanged(index(row), index(row), {TagsRole});
    });
    connect(Tags::instance(), &Tags::listChanged, this, [this] {
        if (rowCount() > 0)
            Q_EMIT dataChanged(index(0), index(rowCount() - 1), {TagsRole});
    });
    connect(m_reload, &QTimer::timeout, this, [this] {
        if (std::exchange(m_rootChanged, false))
            load(true);
    });
    connect(m_reload, &QTimer::timeout, this, [this] {
        const auto paths = std::exchange(m_changedPaths, {});
        for (const QString &path : paths)
            for (Node *node : std::as_const(m_nodes))
                if (node->open && node->listing && node->url.isLocalFile() && node->url.toLocalFile() == path)
                    loadNode(node);
    });
    connect(m_watcher, &QFileSystemWatcher::directoryChanged, this, &FolderModel::changed);
    // A search reads its names again when the index changes.
    connect(Index::instance(), &Index::changed, this, [this] {
        if (searching() && !m_loading) {
            m_rootChanged = true;
            if (!m_reload->isActive())
                m_reload->start();
        }
    });
    // KIO says when it changes what it lists (the Trash, as files go in and
    // come back out); inotify covers local folders.
    auto *notify = new OrgKdeKDirNotifyInterface(QString(), QString(), QDBusConnection::sessionBus(), this);
    connect(notify, &OrgKdeKDirNotifyInterface::FilesAdded, this, [this](const QString &dir) { notified({dir}, false); });
    connect(notify, &OrgKdeKDirNotifyInterface::FilesRemoved, this, [this](const QStringList &files) { notified(files, true); });
    connect(notify, &OrgKdeKDirNotifyInterface::FileRenamed, this, [this](const QString &from, const QString &to) { notified({from, to}, true); });
}

void FolderModel::notified(const QStringList &urls, bool parents)
{
    if (m_url.isLocalFile())
        return;
    for (const QString &url : urls) {
        QUrl dir(url);
        dir = dir.adjusted(parents ? QUrl::RemoveFilename | QUrl::StripTrailingSlash : QUrl::StripTrailingSlash);
        if (dir.adjusted(QUrl::StripTrailingSlash | QUrl::NormalizePathSegments) == m_url) {
            m_rootChanged = true;
            m_reload->start();
            return;
        }
    }
}

void FolderModel::changed(const QString &path)
{
    if ((m_url.isLocalFile() && path == m_url.toLocalFile()) || applications())
        m_rootChanged = true;
    else
        m_changedPaths.insert(path);
    m_reload->start();
}

void FolderModel::watch(const QString &path, bool on)
{
    if (on)
        m_watcher->addPath(path);
    else
        m_watcher->removePath(path);
}

FolderModel::~FolderModel()
{
    ++m_generation;
    if (m_job)
        m_job->kill();
    stopContents();
}

void FolderModel::setUrl(const QUrl &url)
{
    const QUrl clean = url.adjusted(QUrl::StripTrailingSlash | QUrl::NormalizePathSegments);
    if (clean == m_url)
        return;
    m_url = clean;
    Q_EMIT urlChanged();
    // Another folder: nothing in it is open yet.
    if (m_outline || !m_children.empty()) {
        beginResetModel();
        m_children.clear();
        m_nodes.clear();
        m_rows.clear();
        m_outline = false;
        endResetModel();
        Q_EMIT countChanged();
    }
    m_changedPaths.clear();
    if (!searching())
        stopContents();
    if (!m_watcher->directories().isEmpty())
        m_watcher->removePaths(m_watcher->directories());
    if (m_url.isLocalFile())
        m_watcher->addPath(m_url.toLocalFile());
    // Applications: the folders desktop entries are installed to.
    if (applications())
        for (const QString &dir : QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation))
            if (QFileInfo(dir).isDir())
                m_watcher->addPath(dir);
    load();
}

QString FolderModel::name() const
{
    if (searching()) {
        const Search s = parseSearch(m_url);
        if (!s.title.isEmpty())
            return s.title;
        if (!s.query.tag.isEmpty())
            return s.query.tag;
        return QStringLiteral("Searching “%1”").arg(s.query.scope.isEmpty() ? QStringLiteral("This Computer") : QFileInfo(s.query.scope).fileName());
    }
    if (m_url.isLocalFile() && m_url.path() == QLatin1String("/"))
        return QSysInfo::machineHostName();
    if (m_url.scheme() == QLatin1String("trash"))
        return QStringLiteral("Trash");
    if (m_url.scheme() == QLatin1String("recentlyused"))
        return QStringLiteral("Recents");
    if (applications())
        return QStringLiteral("Applications");
    const QString file = m_url.fileName();
    return file.isEmpty() ? m_url.toDisplayString() : file;
}

void FolderModel::reload()
{
    load(true);
}

void FolderModel::load(bool reread)
{
    if (m_url.isEmpty())
        return;
    // A folder another model has open shows at once, and is read again
    // behind it in case it changed since.
    if (!reread) {
        const auto open = openListings().value(listingKey(m_url, m_sortColumn, m_ascending, m_showHidden, m_groupBy)).lock();
        if (open && open != m_listing) {
            m_clock.start();
            m_firstMs = 0;
            apply(std::const_pointer_cast<Listing>(open), ++m_generation, false);
            reread = true;
        }
    }
    // A change while the folder is still coming in starts it over.
    reread = reread && !m_loading;
    const quint64 generation = ++m_generation;
    if (!reread) {
        m_clock.start();
        m_firstMs = 0;
        if (!m_loading) {
            m_loading = true;
            Q_EMIT loadingChanged();
        }
    }
    if (searching()) {
        listSearch(reread);
        return;
    }
    if (applications()) {
        listApps(reread);
        return;
    }
    if (!m_url.isLocalFile()) {
        listRemote(reread);
        return;
    }
    QPointer<FolderModel> self(this);
    const QString path = m_url.toLocalFile();
    const QString column = m_sortColumn;
    const QString group = m_groupBy;
    const bool ascending = m_ascending, hidden = m_showHidden;
    const std::shared_ptr<const Listing> before = reread ? m_listing : nullptr;
    QThreadPool::globalInstance()->start([self, generation, path, column, group, ascending, hidden, before] {
        if (before) {
            auto listing = listLocal(path, hidden, column, ascending, [](std::shared_ptr<Listing>) {}, group);
            auto from = matchListings(*before, *listing);
            if (QCoreApplication *app = QCoreApplication::instance()) {
                QMetaObject::invokeMethod(
                    app, [self, listing, generation, before, from] {
                        if (self)
                            self->reapply(listing, generation, before, from);
                    },
                    Qt::QueuedConnection);
            }
            return;
        }
        auto deliver = [self, generation](std::shared_ptr<Listing> listing, bool partial) {
            if (QCoreApplication *app = QCoreApplication::instance()) {
                QMetaObject::invokeMethod(
                    app, [self, listing, generation, partial] {
                        if (self)
                            self->apply(listing, generation, partial);
                    },
                    Qt::QueuedConnection);
            }
        };
        auto listing = listLocal(path, hidden, column, ascending, [&](std::shared_ptr<Listing> top) { deliver(top, true); }, group);
        deliver(listing, false);
    });
}

void FolderModel::listRemote(bool reread)
{
    if (m_job)
        m_job->kill();
    const quint64 generation = m_generation;
    const std::shared_ptr<const Listing> before = reread ? m_listing : nullptr;
    m_job = listWithKio(this, m_url, m_showHidden, [this, generation, before](std::shared_ptr<Listing> listing) {
        if (generation == m_generation)
            m_job = nullptr;
        QPointer<FolderModel> self(this);
        const QString column = m_sortColumn;
        const QString group = m_groupBy;
        const bool ascending = m_ascending;
        QThreadPool::globalInstance()->start([self, listing, generation, column, group, ascending, before] {
            sortListing(*listing, column, ascending, group);
            const auto from = before ? matchListings(*before, *listing) : std::vector<qint32>();
            if (QCoreApplication *app = QCoreApplication::instance()) {
                QMetaObject::invokeMethod(
                    app, [self, listing, generation, before, from] {
                        if (!self)
                            return;
                        if (before)
                            self->reapply(listing, generation, before, from);
                        else
                            self->apply(listing, generation, false);
                    },
                    Qt::QueuedConnection);
            }
        });
    });
}

void FolderModel::listApps(bool reread)
{
    const quint64 generation = m_generation;
    const std::shared_ptr<const Listing> before = reread ? m_listing : nullptr;
    QPointer<FolderModel> self(this);
    const QString column = m_sortColumn;
    const QString group = m_groupBy;
    const bool ascending = m_ascending;
    // Off the GUI thread: KService may have its cache to rebuild first.
    QThreadPool::globalInstance()->start([self, generation, before, column, group, ascending] {
        auto listing = listApplications();
        sortListing(*listing, column, ascending, group);
        const auto from = before ? matchListings(*before, *listing) : std::vector<qint32>();
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(
                app, [self, listing, generation, before, from] {
                    if (!self)
                        return;
                    if (before)
                        self->reapply(listing, generation, before, from);
                    else
                        self->apply(listing, generation, false);
                },
                Qt::QueuedConnection);
        }
    });
}

// Where the whole computer's contents are looked through: the home's
// Desktop, Documents and Downloads. rg over all of a home reads every file
// in it (over two hours on tenet's disk, holding its I/O pressure at 80%),
// so contents everywhere else come from a folder's own search.
static QStringList documentFolders()
{
    const QString home = QDir::homePath();
    QStringList dirs;
    for (const auto where : {QStandardPaths::DesktopLocation, QStandardPaths::DocumentsLocation, QStandardPaths::DownloadLocation}) {
        const QString dir = QDir::cleanPath(QStandardPaths::writableLocation(where));
        if (!dir.isEmpty() && dir != home && !dirs.contains(dir) && QFileInfo(dir).isDir())
            dirs << dir;
    }
    return dirs;
}

void FolderModel::listSearch(bool reread)
{
    const Search spec = parseSearch(m_url);
    // Finder's search matches names or contents: names from the index, and
    // contents from rg in the folder searched, or for the whole computer in
    // the document folders.
    const QString home = Index::instance()->root();
    const bool inFolder = !spec.query.scope.isEmpty() && QDir::cleanPath(spec.query.scope) != home;
    if (spec.query.tag.isEmpty() && spec.mode != QLatin1String("name"))
        searchContents(spec.text, inFolder ? QStringList{spec.query.scope} : documentFolders());
    else
        stopContents();
    const bool names = spec.mode != QLatin1String("content");
    const quint64 generation = m_generation;
    const std::shared_ptr<const Listing> before = reread ? m_listing : nullptr;
    QPointer<FolderModel> self(this);
    const QString column = m_sortColumn;
    const bool ascending = m_ascending;
    const std::vector<std::string> contents = m_contentHits;
    // In name order the rows show first and their sizes and dates follow.
    const bool later = column == QLatin1String("name") && m_groupBy == QLatin1String("none");
    const QString group = m_groupBy;
    QThreadPool::globalInstance()->start([self, spec, names, contents, generation, before, column, group, ascending, later] {
        Index::Result found;
        if (names && (!spec.query.words.isEmpty() || !spec.query.tag.isEmpty() || spec.query.all))
            found = Index::instance()->find(spec.query);
        std::vector<std::string> paths = std::move(found.paths);
        std::vector<bool> dirs = std::move(found.dirs);
        if (!contents.empty()) {
            paths.reserve(paths.size() + contents.size());
            std::unordered_set<std::string_view> seen(paths.begin(), paths.end());
            for (const std::string &p : contents)
                if (!seen.contains(p)) {
                    paths.push_back(p);
                    dirs.push_back(false);
                }
        }
        auto listing = listPaths(paths, dirs, spec.kind, !later);
        sortListing(*listing, column, ascending, group);
        const auto from = before ? matchListings(*before, *listing) : std::vector<qint32>();
        const double ms = found.ms;
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(
                app, [self, listing, generation, before, from, ms, later] {
                    if (!self)
                        return;
                    self->m_searchMs = ms;
                    if (before)
                        self->reapply(listing, generation, before, from);
                    else
                        self->apply(listing, generation, false);
                    if (later)
                        self->statResults(generation);
                },
                Qt::QueuedConnection);
        }
    });
}

// The second pass of a search in name order: the rows' sizes and dates, in
// place, the order unchanged (items gone since are taken out).
void FolderModel::statResults(quint64 generation)
{
    if (generation != m_generation || !m_listing || !m_listing->paths)
        return;
    QPointer<FolderModel> self(this);
    const std::shared_ptr<const Listing> shown = m_listing;
    QThreadPool::globalInstance()->start([self, shown, generation] {
        auto listing = std::make_shared<Listing>(*shown);
        const bool gone = statPaths(*listing);
        const auto from = gone ? matchListings(*shown, *listing) : std::vector<qint32>();
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(
                app, [self, listing, shown, generation, gone, from] {
                    if (!self || generation != self->m_generation || self->m_listing != shown)
                        return;
                    if (gone) {
                        self->reapply(listing, generation, shown, from);
                        return;
                    }
                    self->m_listing = listing;
                    self->share();
                    if (const int n = self->rowCount(); n > 0)
                        Q_EMIT self->dataChanged(self->index(0), self->index(n - 1));
                },
                Qt::QueuedConnection);
        }
    });
}

// Files whose contents have the text, as they come (Contents::search, with
// rg's rules but quiet reads): one run per text and scope, the last one
// stopped, starting once typing pauses.
void FolderModel::searchContents(const QString &text, const QStringList &dirs)
{
    const QString key = text + QLatin1Char('\n') + dirs.join(QLatin1Char('\n'));
    if (key == m_rgFor)
        return;
    stopContents();
    m_rgFor = key;
    if (text.size() < 2 || dirs.isEmpty())
        return;
    m_rgText = text;
    m_rgDirs = dirs;
    if (!m_rgLater) {
        m_rgLater = new QTimer(this);
        m_rgLater->setSingleShot(true);
        m_rgLater->setInterval(250);
        connect(m_rgLater, &QTimer::timeout, this, &FolderModel::startContents);
    }
    m_rgLater->start();
}

void FolderModel::startContents()
{
    // On a thread of its own (its priority is lowered for the search), so
    // the shared pool isn't held up; the stop flag outlives this model.
    auto stop = std::make_shared<std::atomic<bool>>(false);
    m_contentStop = stop;
    const quint64 run = ++m_contentRun;
    m_contentRunning = true;
    QPointer<FolderModel> self(this);
    const QString text = m_rgText;
    const QStringList dirs = m_rgDirs;
    const int seconds = qEnvironmentVariableIntValue("FILES_CONTENTS_LIMIT");
    std::thread([self, stop, run, text, dirs, seconds] {
        Contents::search(text, dirs, *stop, (seconds > 0 ? seconds : 20) * 1000, 2000, [&](std::vector<std::string> &&paths) {
            if (QCoreApplication *app = QCoreApplication::instance()) {
                QMetaObject::invokeMethod(
                    app, [self, run, paths = std::move(paths)] {
                        if (!self || run != self->m_contentRun || !self->m_contentRunning)
                            return;
                        for (const std::string &path : paths)
                            if (self->m_contentHits.size() < 5000 && self->m_contentSeen.insert(path).second)
                                self->m_contentHits.push_back(path);
                        self->m_rootChanged = true;
                        if (!self->m_reload->isActive())
                            self->m_reload->start();
                    },
                    Qt::QueuedConnection);
            }
        });
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(
                app, [self, run] {
                    if (self && run == self->m_contentRun && self->m_contentRunning) {
                        self->m_contentRunning = false;
                        Q_EMIT self->searchingContentsChanged();
                    }
                },
                Qt::QueuedConnection);
        }
    }).detach();
    Q_EMIT searchingContentsChanged();
}

void FolderModel::stopContents()
{
    m_rgFor.clear();
    m_contentHits.clear();
    m_contentSeen.clear();
    if (m_rgLater)
        m_rgLater->stop();
    if (auto stop = std::exchange(m_contentStop, nullptr))
        stop->store(true);
    ++m_contentRun;
    if (std::exchange(m_contentRunning, false))
        Q_EMIT searchingContentsChanged();
}

void FolderModel::resort()
{
    // Nothing read yet (a view setting the order before the folder): read it
    // in the new order, dropping any read in the old one.
    if (!m_listing) {
        load();
        return;
    }
    const quint64 generation = ++m_generation;
    m_clock.start();
    QPointer<FolderModel> self(this);
    auto copy = std::make_shared<Listing>(*m_listing);
    std::vector<std::pair<quint64, std::shared_ptr<Listing>>> open;
    for (Node *node : std::as_const(m_nodes))
        if (node->listing)
            open.emplace_back(node->id, std::make_shared<Listing>(*node->listing));
    const QString column = m_sortColumn;
    const QString group = m_groupBy;
    const bool ascending = m_ascending;
    QThreadPool::globalInstance()->start([self, copy, open, generation, column, group, ascending] {
        sortListing(*copy, column, ascending, group);
        for (const auto &[id, listing] : open)
            sortListing(*listing, column, ascending);
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(
                app, [self, copy, open, generation] {
                    if (!self || generation != self->m_generation)
                        return;
                    for (const auto &[id, listing] : open)
                        if (Node *node = self->m_nodes.value(id); node && node->listing)
                            node->listing = listing;
                    self->apply(copy, generation, false);
                },
                Qt::QueuedConnection);
        }
    });
}

void FolderModel::apply(std::shared_ptr<Listing> listing, quint64 generation, bool partial)
{
    if (generation != m_generation)
        return; // a newer request superseded this one
    const int before = rowCount();
    beginResetModel();
    m_listing = std::move(listing);
    rebuildRows();
    endResetModel();
    if (partial || m_firstMs == 0)
        m_firstMs = m_clock.nsecsElapsed() / 1e6;
    if (partial) {
        Q_EMIT countChanged();
        return;
    }
    m_loadMs = m_clock.nsecsElapsed() / 1e6;
    share();
    if (trace)
        std::fprintf(stderr, "files: applied  %7.2f ms after the request\n", m_loadMs);
    if (m_loading) {
        m_loading = false;
        Q_EMIT loadingChanged();
    }
    // A big listing leaves its read buffers free in the heap: hand them back.
    if (rowCount() > 10000)
        malloc_trim(0);
    if (before != rowCount())
        Q_EMIT countChanged();
    Q_EMIT loaded();
}

// A reread of the folder: lined up with what it showed, unless something
// else (a resort, an error) came between.
void FolderModel::reapply(std::shared_ptr<Listing> listing, quint64 generation, const std::shared_ptr<const Listing> &before,
                          const std::vector<qint32> &from)
{
    if (generation != m_generation)
        return;
    if (before != m_listing || !listing->error.isEmpty() || !before->error.isEmpty()) {
        apply(std::move(listing), generation, false);
        return;
    }
    replace(nullptr, std::move(listing), from);
    share();
    Q_EMIT loaded();
}

void FolderModel::share()
{
    if (!m_listing || !m_listing->error.isEmpty())
        return;
    OpenListings &open = openListings();
    if (open.size() > 64)
        open.removeIf([](OpenListings::iterator it) { return it.value().expired(); });
    open.insert(listingKey(m_url, m_sortColumn, m_ascending, m_showHidden, m_groupBy), m_listing);
}

QVariantMap FolderModel::infoAt(int row) const
{
    QVariantMap info;
    if (row < 0 || row >= rowCount())
        return info;
    const QModelIndex at = index(row);
    const QHash<int, QByteArray> roles = roleNames();
    for (auto it = roles.begin(); it != roles.end(); ++it)
        info.insert(QString::fromLatin1(it.value()), data(at, it.key()));
    return info;
}

QVariantMap FolderModel::timesAt(int row) const
{
    QVariantMap times;
    if (row < 0 || row >= rowCount())
        return times;
    times.insert(QStringLiteral("modified"), Format::date(data(index(row), DateRole).toLongLong(), 1));
    const QUrl url = urlAt(row);
    if (!url.isLocalFile())
        return times;
    const QFileInfo file(url.toLocalFile());
    const QDateTime created = file.birthTime(), opened = file.lastRead();
    if (created.isValid())
        times.insert(QStringLiteral("created"), Format::date(created.toSecsSinceEpoch(), 1));
    if (opened.isValid())
        times.insert(QStringLiteral("opened"), Format::date(opened.toSecsSinceEpoch(), 1));
    return times;
}

int FolderModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;
    return int(m_outline ? m_rows.size() : m_listing->entries.size());
}

QHash<int, QByteArray> FolderModel::roleNames() const
{
    return {
        {NameRole, "name"},
        {UrlRole, "url"},
        {IsDirRole, "isDir"},
        {SizeRole, "size"},
        {DateRole, "date"},
        {SizeTextRole, "sizeText"},
        {DateTextRole, "dateText"},
        {KindRole, "kind"},
        {IconRole, "icon"},
        {BadgeRole, "badge"},
        {KindShortRole, "kindShort"},
        {DepthRole, "depth"},
        {ExpandedRole, "expanded"},
        {TagsRole, "tags"},
        {ThumbRole, "thumb"},
        {OpenedRole, "opened"},
        {OpenedTextRole, "openedText"},
        {DisplayNameRole, "displayName"},
        {GroupRole, "group"},
        {EmptyDirRole, "emptyDir"},
        {ItemInfoRole, "itemInfo"},
    };
}

const FolderModel::CachedItemMeta &FolderModel::itemMetaFor(const QUrl &url, const Entry &e, bool dir, bool app) const
{
    static const CachedItemMeta empty{};
    if (app || !url.isLocalFile())
        return empty;
    const QString path = url.toLocalFile();
    const QString key = path + QLatin1Char('|') + QString::number(e.mtime) + QLatin1Char('|') + QString::number(e.size)
        + (m_showHidden ? QLatin1String("|1") : QLatin1String("|0"));
    if (auto it = m_metaCache.constFind(key); it != m_metaCache.cend())
        return *it;
    if (m_metaCache.size() >= 2048)
        m_metaCache.clear();

    CachedItemMeta meta;
    if (dir) {
        int count = 0;
        if (DIR *d = ::opendir(QFile::encodeName(path).constData())) {
            while (const dirent *ent = ::readdir(d)) {
                const char *n = ent->d_name;
                if (n[0] == '.' && (n[1] == '\0' || (n[1] == '.' && n[2] == '\0')))
                    continue;
                if (!m_showHidden && n[0] == '.')
                    continue;
                ++count;
                if (count >= 100000)
                    break;
            }
            ::closedir(d);
        }
        meta.emptyDir = (count == 0);
        if (count == 0)
            meta.itemInfo = QStringLiteral("No items");
        else if (count == 1)
            meta.itemInfo = QStringLiteral("1 item");
        else
            meta.itemInfo = QStringLiteral("%1 items").arg(count);
    } else {
        const QString name = QFileInfo(path).fileName();
        const QString ext = QFileInfo(name).suffix().toLower();
        static const QSet<QString> imageExts = {
            QStringLiteral("png"), QStringLiteral("jpg"), QStringLiteral("jpeg"), QStringLiteral("webp"),
            QStringLiteral("gif"), QStringLiteral("bmp"), QStringLiteral("tif"), QStringLiteral("tiff"),
            QStringLiteral("heic"), QStringLiteral("heif"), QStringLiteral("avif"), QStringLiteral("jxl"),
            QStringLiteral("ico"), QStringLiteral("svg"),
        };
        static const QSet<QString> mediaExts = {
            QStringLiteral("wav"), QStringLiteral("mp3"), QStringLiteral("m4a"), QStringLiteral("flac"),
            QStringLiteral("ogg"), QStringLiteral("opus"), QStringLiteral("aac"), QStringLiteral("aiff"),
            QStringLiteral("aif"), QStringLiteral("mp4"), QStringLiteral("mov"), QStringLiteral("m4v"),
            QStringLiteral("mkv"), QStringLiteral("webm"), QStringLiteral("avi"),
        };
        if (imageExts.contains(ext)) {
            QImageReader reader(path);
            reader.setAutoTransform(true);
            QSize sz = reader.size();
            if (reader.transformation() & QImageIOHandler::TransformationRotate90)
                sz.transpose();
            if (sz.isValid() && sz.width() > 0 && sz.height() > 0)
                meta.itemInfo = QStringLiteral("%1×%2").arg(sz.width()).arg(sz.height());
        } else if (mediaExts.contains(ext)) {
            struct stat st{};
            if (::stat(QFile::encodeName(path).constData(), &st) == 0 && S_ISREG(st.st_mode)) {
                QFile f(path);
                if (f.open(QIODevice::ReadOnly)) {
                    const QList<Metadata::Row> rows = Metadata::read(f, name, {});
                    for (const Metadata::Row &row : rows) {
                        if (row.label == QLatin1String("Duration") && !row.value.isEmpty()) {
                            meta.itemInfo = row.value;
                            break;
                        }
                    }
                }
            }
        }
    }
    return *m_metaCache.insert(key, meta);
}

QVariant FolderModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= rowCount())
        return {};
    const Row r = rowAt(index.row());
    const Entry &e = entryOf(r);
    const bool dir = e.flags & Dir;
    const bool app = e.flags & App;
    switch (role) {
    case NameRole:
    case Qt::DisplayRole:
        return displayOf(r);
    case DisplayNameRole: {
        const QString shown = displayOf(r);
        if (app || dir)
            return shown;
        const bool showAll = Prefs::instance()->showAllExtensions();
        if (showAll)
            return shown;
        const QUrl url = urlAt(index.row());
        const bool hidden = url.isLocalFile() && Format::hasHiddenExtensionAttr(url.toLocalFile());
        return Format::displayName(shown, false, hidden, false);
    }
    case UrlRole:
        return urlAt(index.row());
    case IsDirRole:
        return dir;
    case SizeRole:
        return e.size;
    case DateRole:
        return e.mtime;
    case SizeTextRole:
        return dir || app ? QStringLiteral("--") : Format::size(e.size);
    case DateTextRole:
        return Format::date(e.mtime, m_dateLevel);
    case OpenedRole:
        return e.atime;
    case OpenedTextRole:
        return e.atime > 0 ? Format::date(e.atime, m_dateLevel) : QStringLiteral("--");
    case KindRole:
    case KindShortRole: {
        if (app)
            return QStringLiteral("Application");
        // A link is an alias, whatever it points to, as in Finder.
        if (e.flags & Symlink)
            return QStringLiteral("Alias");
        const QString name = displayOf(r);
        const QString ext = dir ? QString() : name.section(QLatin1Char('.'), -1).toLower();
        auto it = m_kinds.find(ext);
        if (it == m_kinds.end()) {
            if (m_kinds.size() >= 2048)
                m_kinds.clear();
            it = m_kinds.insert(ext, Format::kind(name, dir));
        }
        return role == KindRole ? *it : Format::shortKind(*it);
    }
    case IconRole:
        return Format::icon(QString(), dir);
    case BadgeRole:
        return app ? QString() : Format::badge(displayOf(r), dir);
    case DepthRole:
        return int(r.depth);
    case ExpandedRole:
        return isExpanded(index.row());
    case TagsRole: {
        const QUrl url = urlAt(index.row());
        return url.isLocalFile() ? Tags::instance()->colorsOf(Tags::read(url.toLocalFile())) : QStringList();
    }
    case ThumbRole:
        // An application shows as its icon, from the icon theme.
        if (app)
            return QStringLiteral("image://icon/") + QString::fromLatin1(QUrl::toPercentEncoding(QString::fromUtf8(listingOf(r.node).strings.data() + e.icon), "/"));
        return Thumbnailer::source(urlAt(index.row()), displayOf(r), dir, e.mtime);
    case GroupRole: {
        const GroupMode gm = groupModeOf(m_groupBy);
        if (gm == GroupMode::None)
            return QString();
        const QString name = displayOf(r);
        QString kind;
        if (gm == GroupMode::Kind) {
            if (app)
                kind = QStringLiteral("Application");
            else if (e.flags & Symlink)
                kind = QStringLiteral("Alias");
            else {
                const QString ext = dir ? QString() : name.section(QLatin1Char('.'), -1).toLower();
                auto it = m_kinds.find(ext);
                if (it == m_kinds.end()) {
                    if (m_kinds.size() >= 2048)
                        m_kinds.clear();
                    it = m_kinds.insert(ext, Format::kind(name, dir));
                }
                kind = *it;
            }
        }
        return groupInfoOf(e, name, kind, gm, QDate::currentDate()).second;
    }
    case EmptyDirRole:
        return dir ? itemMetaFor(urlAt(index.row()), e, dir, app).emptyDir : false;
    case ItemInfoRole:
        return itemMetaFor(urlAt(index.row()), e, dir, app).itemInfo;
    }
    return {};
}

const char *FolderModel::nameOf(const Row &r) const
{
    const Listing &l = listingOf(r.node);
    return l.strings.data() + l.entries[r.index].name;
}

QString FolderModel::displayOf(const Row &r) const
{
    const Listing &l = listingOf(r.node);
    return QString::fromUtf8(l.strings.data() + l.entries[r.index].display);
}

QUrl FolderModel::urlAt(int row) const
{
    if (row < 0 || row >= rowCount())
        return {};
    const Row r = rowAt(row);
    const Listing &l = listingOf(r.node);
    if (!l.urls.empty())
        return l.urls[r.index];
    if (l.paths)
        return QUrl::fromLocalFile(QFile::decodeName(l.strings.data() + l.entries[r.index].name));
    QUrl url = r.node ? r.node->url : m_url;
    const QString path = url.path();
    url.setPath(path + (path.endsWith(QLatin1Char('/')) ? QString() : QStringLiteral("/")) + QString::fromUtf8(nameOf(r)));
    return url;
}

QString FolderModel::nameAt(int row) const
{
    return row >= 0 && row < rowCount() ? displayOf(rowAt(row)) : QString();
}

bool FolderModel::isDirAt(int row) const
{
    return row >= 0 && row < rowCount() && (entryOf(rowAt(row)).flags & Dir);
}

int FolderModel::indexOf(const QString &name) const
{
    for (int i = 0; i < rowCount(); ++i)
        if (rowAt(i).depth == 0 && displayOf(rowAt(i)) == name)
            return i;
    return -1;
}

QList<int> FolderModel::rowsOf(const QList<QUrl> &urls) const
{
    QList<int> rows(urls.size(), -1);
    // Search results by their paths.
    if (m_listing->paths) {
        std::unordered_multimap<std::string, int> wanted;
        for (int i = 0; i < urls.size(); ++i)
            if (urls[i].isLocalFile())
                wanted.emplace(QFile::encodeName(urls[i].toLocalFile()).toStdString(), i);
        for (int row = 0; row < rowCount(); ++row) {
            const Row r = rowAt(row);
            if (r.node)
                continue;
            const auto [first, last] = wanted.equal_range(nameOf(r));
            for (auto it = first; it != last; ++it)
                rows[it->second] = row;
        }
        return rows;
    }
    // Each one by its name and the folder it's in: this one, or one open in it.
    std::vector<std::string> names;
    std::vector<std::optional<const Node *>> folders;
    names.reserve(urls.size());
    for (const QUrl &url : urls) {
        const QUrl dir = url.adjusted(QUrl::RemoveFilename | QUrl::StripTrailingSlash | QUrl::NormalizePathSegments);
        std::optional<const Node *> folder;
        if (dir == m_url) {
            folder = nullptr;
        } else {
            for (const Node *node : std::as_const(m_nodes))
                if (node->listing && node->url.adjusted(QUrl::StripTrailingSlash | QUrl::NormalizePathSegments) == dir)
                    folder = node;
        }
        folders.push_back(folder);
        names.push_back(url.fileName().toStdString());
    }
    std::unordered_multimap<std::string_view, int> wanted;
    for (int i = 0; i < int(names.size()); ++i)
        if (folders[i])
            wanted.emplace(names[i], i);
    if (wanted.empty())
        return rows;
    const int n = rowCount();
    for (int row = 0; row < n; ++row) {
        const Row r = rowAt(row);
        const auto [first, last] = wanted.equal_range(nameOf(r));
        for (auto it = first; it != last; ++it)
            if (folders[it->second] == r.node)
                rows[it->second] = row;
    }
    return rows;
}

int FolderModel::match(const QString &prefix, int from) const
{
    const int n = rowCount();
    if (prefix.isEmpty() || n == 0)
        return -1;
    const int start = (from >= 0 && from < n) ? from : 0;
    for (int k = 0; k < n; ++k) {
        const int i = (start + k) % n;
        if (displayOf(rowAt(i)).startsWith(prefix, Qt::CaseInsensitive))
            return i;
    }
    return -1;
}

void FolderModel::setDateLevel(int level)
{
    if (level == m_dateLevel)
        return;
    m_dateLevel = level;
    Q_EMIT dateLevelChanged();
    if (rowCount() > 0)
        Q_EMIT dataChanged(index(0), index(rowCount() - 1), {DateTextRole});
}

// The outline

void FolderModel::appendRows(const Node *node, quint32 depth, std::vector<Row> &rows) const
{
    const Listing &l = listingOf(node);
    const Children &children = childrenOf(node);
    for (quint32 i = 0; i < l.entries.size(); ++i) {
        rows.push_back({node, i, depth});
        if (children.empty() || !(l.entries[i].flags & Dir))
            continue;
        const auto it = children.find(l.strings.data() + l.entries[i].name);
        if (it != children.end() && it->second->open && it->second->listing)
            appendRows(it->second.get(), depth + 1, rows);
    }
}

// The rows again, after the folder itself was reread or resorted.
void FolderModel::rebuildRows()
{
    m_rows.clear();
    m_outline = false;
    bool open = false;
    for (const auto &[name, node] : m_children)
        open = open || (node->open && node->listing);
    if (!open)
        return;
    appendRows(nullptr, 0, m_rows);
    m_outline = m_rows.size() != m_listing->entries.size();
    if (!m_outline)
        m_rows.clear();
}

// The row of the folder a node lists, or -1 when it isn't showing.
int FolderModel::rowOfNode(const Node *node) const
{
    const int n = rowCount();
    for (int i = 0; i < n; ++i) {
        const Row r = rowAt(i);
        if (r.node == node->parent && (entryOf(r).flags & Dir) && node->name == nameOf(r))
            return i;
    }
    return -1;
}

// One past the last row inside the folder at `row`.
int FolderModel::subtreeEnd(int row) const
{
    const quint32 depth = rowAt(row).depth;
    int end = row + 1;
    while (end < rowCount() && rowAt(end).depth > depth)
        ++end;
    return end;
}

bool FolderModel::isExpanded(int row) const
{
    if (row < 0 || row >= rowCount())
        return false;
    const Row r = rowAt(row);
    if (!(entryOf(r).flags & Dir))
        return false;
    const Children &children = childrenOf(r.node);
    const auto it = children.find(nameOf(r));
    return it != children.end() && it->second->open;
}

int FolderModel::parentRow(int row) const
{
    if (row < 0 || row >= rowCount() || rowAt(row).depth == 0)
        return -1;
    const quint32 depth = rowAt(row).depth;
    for (int i = row - 1; i >= 0; --i)
        if (rowAt(i).depth < depth)
            return i;
    return -1;
}

void FolderModel::setExpanded(int row, bool expanded, bool all)
{
    if (!isDirAt(row))
        return;
    const Row r = rowAt(row);
    Children &children = childrenOf(r.node);
    const std::string name = nameOf(r);
    auto it = children.find(name);
    if (expanded) {
        if (it == children.end()) {
            auto node = std::make_unique<Node>();
            node->parent = const_cast<Node *>(r.node);
            node->name = name;
            node->url = urlAt(row);
            node->id = ++m_nextNode;
            m_nodes.insert(node->id, node.get());
            it = children.emplace(name, std::move(node)).first;
        }
        Node *node = it->second.get();
        if (all)
            node->openAll = true;
        if (node->open) {
            if (all && node->listing)
                openAllIn(node);
            return;
        }
        node->open = true;
        Q_EMIT dataChanged(index(row), index(row), {ExpandedRole});
        loadNode(node);
        return;
    }
    if (it == children.end() || !it->second->open)
        return;
    Node *node = it->second.get();
    hideNode(node);
    if (all) {
        // Option-click forgets what was open inside, as Finder does.
        forget(node);
        children.erase(it);
    } else {
        node->open = false;
        closeListings(node);
    }
    Q_EMIT dataChanged(index(row), index(row), {ExpandedRole});
}

void FolderModel::loadNode(Node *node)
{
    const quint64 id = node->id, generation = ++node->generation;
    const QString column = m_sortColumn;
    const bool ascending = m_ascending;
    if (!node->url.isLocalFile()) {
        listWithKio(this, node->url, m_showHidden, [this, id, generation, column, ascending](std::shared_ptr<Listing> listing) {
            sortListing(*listing, column, ascending);
            nodeLoaded(id, generation, listing, column, ascending);
        });
        return;
    }
    QPointer<FolderModel> self(this);
    const QString path = node->url.toLocalFile();
    const bool hidden = m_showHidden;
    QThreadPool::globalInstance()->start([self, id, generation, path, column, ascending, hidden] {
        auto listing = listLocal(path, hidden, column, ascending, [](std::shared_ptr<Listing>) {});
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(
                app, [self, id, generation, listing, column, ascending] {
                    if (self)
                        self->nodeLoaded(id, generation, listing, column, ascending);
                },
                Qt::QueuedConnection);
        }
    });
}

void FolderModel::nodeLoaded(quint64 id, quint64 generation, std::shared_ptr<Listing> listing, const QString &column, bool ascending)
{
    Node *node = m_nodes.value(id);
    if (!node || node->generation != generation || !node->open)
        return;
    if (column != m_sortColumn || ascending != m_ascending)
        sortListing(*listing, m_sortColumn, m_ascending); // the order changed while it was read
    if (node->listing && rowOfNode(node) >= 0) {
        // A reread of a folder that's showing: lined up with its rows.
        const auto from = matchListings(*node->listing, *listing);
        replace(node, std::move(listing), from);
    } else {
        hideNode(node);
        if (!node->listing && node->url.isLocalFile())
            watch(node->url.toLocalFile(), true);
        node->listing = std::move(listing);
        showNode(node);
    }
    if (node->openAll)
        openAllIn(node);
    for (auto &[name, child] : node->children)
        if (child->open && !child->listing)
            loadNode(child.get());
}

// Inserts a node's rows (and those of the open folders in it) under its row.
void FolderModel::showNode(Node *node)
{
    const int at = rowOfNode(node);
    if (at < 0)
        return;
    std::vector<Row> rows;
    appendRows(node, rowAt(at).depth + 1, rows);
    if (rows.empty())
        return;
    if (!m_outline) {
        // Nothing else is open: the same rows as before, as an outline.
        m_rows.reserve(m_listing->entries.size() + rows.size());
        for (quint32 i = 0; i < m_listing->entries.size(); ++i)
            m_rows.push_back({nullptr, i, 0});
        m_outline = true;
    }
    beginInsertRows({}, at + 1, at + int(rows.size()));
    m_rows.insert(m_rows.begin() + at + 1, rows.begin(), rows.end());
    endInsertRows();
    Q_EMIT countChanged();
}

// Takes a node's rows out from under its row.
void FolderModel::hideNode(Node *node)
{
    if (!node->listing)
        return;
    const int at = rowOfNode(node);
    if (at < 0)
        return;
    const int end = subtreeEnd(at);
    if (end == at + 1)
        return;
    beginRemoveRows({}, at + 1, end - 1);
    m_rows.erase(m_rows.begin() + at + 1, m_rows.begin() + end);
    endRemoveRows();
    if (m_rows.size() == m_listing->entries.size()) {
        m_rows.clear();
        m_outline = false;
    }
    Q_EMIT countChanged();
}

// A reread of a folder that's showing (null: this one; else one open in
// place) replaces its listing in the rows: entries that went are taken out
// with whatever is open under them, new ones are put in, and the rest stay
// where they are with their new sizes and dates. `from` is matchListings'
// answer. Changes in many places reset the model instead, since each run
// moves every row after it.
void FolderModel::replace(Node *node, std::shared_ptr<const Listing> next, const std::vector<qint32> &from)
{
    const std::shared_ptr<const Listing> prev = node ? node->listing : m_listing; // alive until the rows are moved
    auto setListing = [&] {
        if (node)
            node->listing = next;
        else
            m_listing = next;
    };
    const int count = rowCount();
    const int row = node ? rowOfNode(node) : -1;
    if (node && row < 0) {
        setListing();
        dropGone(node);
        return;
    }
    std::vector<qint32> to(prev->entries.size(), -1);
    for (size_t i = 0; i < from.size(); ++i)
        if (from[i] >= 0)
            to[from[i]] = qint32(i);
    int runs = 0;
    for (size_t i = 0; i < to.size(); ++i)
        runs += to[i] < 0 && (i == 0 || to[i - 1] >= 0);
    for (size_t i = 0; i < from.size(); ++i)
        runs += from[i] < 0 && (i == 0 || from[i - 1] >= 0);
    if (runs > 64) {
        beginResetModel();
        setListing();
        dropGone(node);
        rebuildRows();
        endResetModel();
        if (count != rowCount())
            Q_EMIT countChanged();
        return;
    }
    if (!m_outline) {
        m_rows.reserve(m_listing->entries.size());
        for (quint32 i = 0; i < m_listing->entries.size(); ++i)
            m_rows.push_back({nullptr, i, 0});
        m_outline = true;
    }
    const int at = row + 1; // the folder's first row
    const quint32 depth = node ? m_rows[row].depth + 1 : 0;
    const int end = node ? subtreeEnd(row) : int(m_rows.size());

    // Out, from the last run back, so the rows before each stay put.
    std::vector<std::pair<int, int>> gone;
    for (int p = at; p < end;) {
        const int q = subtreeEnd(p);
        if (to[m_rows[p].index] < 0) {
            if (!gone.empty() && gone.back().second == p)
                gone.back().second = q;
            else
                gone.emplace_back(p, q);
        }
        p = q;
    }
    for (auto it = gone.rbegin(); it != gone.rend(); ++it) {
        beginRemoveRows({}, it->first, it->second - 1);
        m_rows.erase(m_rows.begin() + it->first, m_rows.begin() + it->second);
        endRemoveRows();
    }
    // The rows that stay take their entries' places in the new listing.
    setListing();
    const int stay = node ? subtreeEnd(row) : int(m_rows.size());
    for (int p = at; p < stay; ++p)
        if (m_rows[p].node == node)
            m_rows[p].index = quint32(to[m_rows[p].index]);
    dropGone(node);

    // In: each run of new entries at its place, with whatever is open in a
    // folder the sort moved.
    const Children &children = childrenOf(node);
    int p = at;
    for (size_t i = 0; i < from.size();) {
        if (from[i] >= 0) {
            p = subtreeEnd(p);
            ++i;
            continue;
        }
        std::vector<Row> rows;
        for (; i < from.size() && from[i] < 0; ++i) {
            rows.push_back({node, quint32(i), depth});
            const Entry &e = next->entries[i];
            if (children.empty() || !(e.flags & Dir))
                continue;
            const auto it = children.find(next->strings.data() + e.name);
            if (it != children.end() && it->second->open && it->second->listing)
                appendRows(it->second.get(), depth + 1, rows);
        }
        beginInsertRows({}, p, p + int(rows.size()) - 1);
        m_rows.insert(m_rows.begin() + p, rows.begin(), rows.end());
        endInsertRows();
        p += int(rows.size());
    }
    if (m_rows.size() == m_listing->entries.size()) {
        m_rows.clear();
        m_outline = false;
    }
    if (rowCount() > 0)
        Q_EMIT dataChanged(index(0), index(rowCount() - 1));
    if (count != rowCount())
        Q_EMIT countChanged();
}

// Forgets the folders opened in a folder that it no longer has.
void FolderModel::dropGone(Node *node)
{
    Children &children = childrenOf(node);
    if (children.empty())
        return;
    const Listing &l = listingOf(node);
    std::unordered_set<std::string_view> dirs;
    for (const Entry &e : l.entries)
        if (e.flags & Dir)
            dirs.insert(l.strings.data() + e.name);
    for (auto it = children.begin(); it != children.end();) {
        if (dirs.count(it->first)) {
            ++it;
            continue;
        }
        forget(it->second.get());
        it = children.erase(it);
    }
}

// Opens every folder in an open node, and every folder in those as they come.
void FolderModel::openAllIn(Node *node)
{
    int depth = 0;
    for (const Node *p = node; p; p = p->parent)
        if (++depth > 32)
            return;
    const Listing &l = *node->listing;
    for (quint32 i = 0; i < l.entries.size(); ++i) {
        if (!(l.entries[i].flags & Dir))
            continue;
        const std::string name = l.strings.data() + l.entries[i].name;
        auto it = node->children.find(name);
        if (it == node->children.end()) {
            auto child = std::make_unique<Node>();
            child->parent = node;
            child->name = name;
            if (!l.urls.empty()) {
                child->url = l.urls[i];
            } else {
                child->url = node->url;
                child->url.setPath(node->url.path() + QLatin1Char('/') + QString::fromUtf8(name.c_str()));
            }
            child->id = ++m_nextNode;
            m_nodes.insert(child->id, child.get());
            it = node->children.emplace(name, std::move(child)).first;
        }
        Node *child = it->second.get();
        child->openAll = true;
        if (!child->open) {
            child->open = true;
            loadNode(child);
        } else if (child->listing) {
            openAllIn(child);
        }
    }
    if (rowCount() > 0)
        Q_EMIT dataChanged(index(0), index(rowCount() - 1), {ExpandedRole});
}

// A closed folder keeps which folders in it were open, not their contents.
void FolderModel::closeListings(Node *node)
{
    if (node->listing && node->url.isLocalFile())
        watch(node->url.toLocalFile(), false);
    node->listing.reset();
    node->openAll = false;
    ++node->generation;
    for (auto &[name, child] : node->children)
        closeListings(child.get());
}

void FolderModel::forget(Node *node)
{
    closeListings(node);
    m_nodes.remove(node->id);
    for (auto &[name, child] : node->children)
        forget(child.get());
}

void FolderModel::setSortColumn(const QString &column)
{
    if (column == m_sortColumn)
        return;
    m_sortColumn = column;
    Q_EMIT sortChanged();
    resort();
}

void FolderModel::setAscending(bool ascending)
{
    if (ascending == m_ascending)
        return;
    m_ascending = ascending;
    Q_EMIT sortChanged();
    resort();
}

void FolderModel::setGroupBy(const QString &group)
{
    const QString clean = (group == QLatin1String("name") || group == QLatin1String("kind")
                           || group == QLatin1String("date") || group == QLatin1String("size"))
        ? group
        : QStringLiteral("none");
    if (clean == m_groupBy)
        return;
    m_groupBy = clean;
    Q_EMIT groupByChanged();
    resort();
}

void FolderModel::setShowHidden(bool show)
{
    if (show == m_showHidden)
        return;
    m_showHidden = show;
    Q_EMIT showHiddenChanged();
    load();
}
