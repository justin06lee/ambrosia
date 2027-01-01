#include "sampler.h"

#include <KService>

#include <QCoreApplication>
#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QProcess>
#include <QSaveFile>
#include <QStandardPaths>
#include <QStorageInfo>
#include <QSysInfo>

#include <algorithm>
#include <cmath>
#include <functional>

#include <arpa/inet.h>
#include <cerrno>
#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <dirent.h>
#include <fcntl.h>
#include <linux/inet_diag.h>
#include <linux/netlink.h>
#include <linux/rtnetlink.h>
#include <linux/sock_diag.h>
#include <linux/tcp.h>
#include <netinet/in.h>
#include <pwd.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <unistd.h>

namespace
{
// The kernel marks its own threads with this in a task's flags.
constexpr quint64 KernelThread = 0x00200000;

// A whole file of /proc, which never says how long it is beforehand.
QByteArray slurp(const char *path)
{
    const int fd = ::open(path, O_RDONLY | O_CLOEXEC | O_NONBLOCK);
    if (fd < 0)
        return {};
    QByteArray all;
    char buffer[4096];
    constexpr qsizetype kMaxSlurp = 4 << 20;
    for (;;) {
        const ssize_t n = ::read(fd, buffer, sizeof buffer);
        if (n < 0) {
            if (errno == EINTR)
                continue;
            break;
        }
        if (n == 0)
            break;
        if (all.size() + n > kMaxSlurp) {
            all.append(buffer, int(kMaxSlurp - all.size()));
            break;
        }
        all.append(buffer, n);
    }
    ::close(fd);
    return all;
}

// The number after `key` in a file of "key: value" lines, or -1.
qint64 after(const QByteArray &text, const char *key)
{
    const char *p = nullptr;
    if (key[0] == '\n' && text.startsWith(key + 1)) {
        p = text.constData() + qstrlen(key + 1);
    } else {
        const int at = text.indexOf(key);
        if (at < 0)
            return -1;
        p = text.constData() + at + qstrlen(key);
    }
    while (*p == ' ' || *p == '\t')
        ++p;
    return strtoll(p, nullptr, 10);
}

// How often the process's threads have gone to sleep of their own accord
// (and so been woken again): the nearest the kernel has to a Mac's idle
// wake-ups. Every thread says its own.
qint64 voluntarySwitches(int pid, int threads)
{
    char path[320];
    if (threads <= 1) {
        snprintf(path, sizeof path, "/proc/%d/status", pid);
        return after(slurp(path), "\nvoluntary_ctxt_switches:");
    }
    snprintf(path, sizeof path, "/proc/%d/task", pid);
    DIR *tasks = opendir(path);
    if (!tasks)
        return -1;
    qint64 sum = 0;
    bool any = false;
    while (const dirent *task = readdir(tasks)) {
        if (task->d_name[0] < '0' || task->d_name[0] > '9')
            continue;
        snprintf(path, sizeof path, "/proc/%d/task/%s/status", pid, task->d_name);
        const qint64 one = after(slurp(path), "\nvoluntary_ctxt_switches:");
        if (one >= 0) {
            sum += one;
            any = true;
        }
    }
    closedir(tasks);
    return any ? sum : -1;
}

// Every TCP connection the kernel has, with what it has carried: asked of
// the kernel's socket diagnostics, which answer anyone. `each` gets the
// socket's inode (how /proc/PID/fd names it), its counters and its two ends.
void connections(int family, const std::function<void(quint64, const tcp_info &, const QString &)> &each)
{
    const int fd = ::socket(AF_NETLINK, SOCK_DGRAM | SOCK_CLOEXEC, NETLINK_SOCK_DIAG);
    if (fd < 0)
        return;
    timeval patience{0, 200000};
    setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &patience, sizeof patience);
    struct {
        nlmsghdr header;
        inet_diag_req_v2 ask;
    } request{};
    request.header.nlmsg_len = sizeof request;
    request.header.nlmsg_type = SOCK_DIAG_BY_FAMILY;
    request.header.nlmsg_flags = NLM_F_REQUEST | NLM_F_DUMP;
    request.ask.sdiag_family = family;
    request.ask.sdiag_protocol = IPPROTO_TCP;
    request.ask.idiag_ext = 1 << (INET_DIAG_INFO - 1);
    request.ask.idiag_states = ~0u;
    if (::send(fd, &request, sizeof request, 0) < 0) {
        ::close(fd);
        return;
    }
    QByteArray buffer(65536, Qt::Uninitialized);
    bool done = false;
    while (!done) {
        const ssize_t got = ::recv(fd, buffer.data(), buffer.size(), 0);
        if (got < 0 && errno == EINTR)
            continue;
        if (got <= 0)
            break;
        int left = int(got);
        for (auto *header = reinterpret_cast<nlmsghdr *>(buffer.data()); NLMSG_OK(header, left); header = NLMSG_NEXT(header, left)) {
            if (header->nlmsg_type == NLMSG_DONE || header->nlmsg_type == NLMSG_ERROR) {
                done = true;
                break;
            }
            if (header->nlmsg_len < NLMSG_LENGTH(sizeof(inet_diag_msg)))
                continue;
            const auto *message = static_cast<const inet_diag_msg *>(NLMSG_DATA(header));
            int room = int(header->nlmsg_len) - int(NLMSG_LENGTH(sizeof *message));
            if (room < 0)
                continue;
            for (auto *attribute = reinterpret_cast<const rtattr *>(message + 1); RTA_OK(attribute, room); attribute = RTA_NEXT(attribute, room)) {
                if (attribute->rta_type != INET_DIAG_INFO)
                    continue;
                tcp_info info{};
                memcpy(&info, RTA_DATA(attribute), qMin<size_t>(sizeof info, RTA_PAYLOAD(attribute)));
                if (message->idiag_family != AF_INET && message->idiag_family != AF_INET6)
                    continue;
                char from[INET6_ADDRSTRLEN] = "", to[INET6_ADDRSTRLEN] = "";
                inet_ntop(message->idiag_family, message->id.idiag_src, from, sizeof from);
                inet_ntop(message->idiag_family, message->id.idiag_dst, to, sizeof to);
                const int toPort = ntohs(message->id.idiag_dport);
                auto formatHost = [&](const char *addr, int port) {
                    if (message->idiag_family == AF_INET6)
                        return QStringLiteral("[%1]:%2").arg(QLatin1String(addr)).arg(port);
                    return QStringLiteral("%1:%2").arg(QLatin1String(addr)).arg(port);
                };
                QString ends = formatHost(from, ntohs(message->id.idiag_sport));
                if (toPort != 0)
                    ends += QStringLiteral("->") + formatHost(to, toPort);
                each(message->idiag_inode, info, ends);
            }
        }
    }
    ::close(fd);
}

// The inode of the socket a /proc/PID/fd link names ("socket:[1234]"), or 0.
quint64 socketInode(const char *link)
{
    if (strncmp(link, "socket:[", 8) != 0)
        return 0;
    return strtoull(link + 8, nullptr, 10);
}
}

Sampler::Sampler(QObject *parent)
    : QObject(parent)
{
    m_tick = sysconf(_SC_CLK_TCK) > 0 ? sysconf(_SC_CLK_TCK) : 100;
    m_page = sysconf(_SC_PAGESIZE) > 0 ? sysconf(_SC_PAGESIZE) : 4096;
    readApps();
    m_timer.setInterval(5000);
    connect(&m_timer, &QTimer::timeout, this, &Sampler::sample);
    connect(this, &Sampler::wantsChanged, this, [this] {
        // A tab that has just come into view shows its own columns at once
        // (their rates a reading later).
        QTimer::singleShot(250, this, &Sampler::sample);
    });
    sample();
    // A second reading soon, so the rates aren't empty for a whole interval.
    QTimer::singleShot(1000, this, &Sampler::sample);
    m_timer.start();
}

void Sampler::setInterval(int milliseconds)
{
    milliseconds = qBound(500, milliseconds, 60000);
    if (milliseconds == m_timer.interval())
        return;
    m_timer.setInterval(milliseconds);
    Q_EMIT intervalChanged();
}

int Sampler::me() const
{
    return int(geteuid());
}

QString Sampler::userName(uint uid)
{
    const auto known = m_users.constFind(uid);
    if (known != m_users.constEnd())
        return *known;
    const passwd *entry = getpwuid(uid);
    const QString name = entry ? QString::fromLocal8Bit(entry->pw_name) : QString::number(uid);
    m_users.insert(uid, name);
    return name;
}

// The apps the launcher knows, by the file each runs: a process running
// that file is the app, and takes its name and icon. A file several
// entries run (a settings module's host) is nobody's unless one entry is
// named for it.
void Sampler::readApps()
{
    QHash<QString, KService::List> byFile;
    const KService::List all = KService::allServices();
    for (const KService::Ptr &service : all) {
        if (!service->isApplication() || service->noDisplay())
            continue;
        QString file;
        const QStringList words = service->exec().split(QLatin1Char(' '), Qt::SkipEmptyParts);
        for (const QString &word : words) {
            if (word == QLatin1String("env") || word.contains(QLatin1Char('=')))
                continue;
            file = word.section(QLatin1Char('/'), -1);
            break;
        }
        static const QStringList runners{QStringLiteral("flatpak"), QStringLiteral("sh"), QStringLiteral("bash"), QStringLiteral("python"), QStringLiteral("python3"), QStringLiteral("kcmshell6"), QStringLiteral("xdg-open")};
        if (file.isEmpty() || runners.contains(file))
            continue;
        byFile[file].append(service);
    }
    for (auto it = byFile.constBegin(); it != byFile.constEnd(); ++it) {
        KService::Ptr chosen;
        if (it->size() == 1) {
            chosen = it->first();
        } else {
            for (const KService::Ptr &service : *it) {
                if (service->desktopEntryName().endsWith(it.key(), Qt::CaseInsensitive)) {
                    chosen = service;
                    break;
                }
            }
        }
        if (chosen)
            m_apps.insert(it.key(), {chosen->name(), chosen->icon()});
    }
}

// What a process is called. The kernel's own name for it is cut at 15
// letters: where it is that long, the file it runs or its first argument
// gives the rest.
void Sampler::name(int pid, Known &known, const QByteArray &comm)
{
    known.comm = comm;
    known.path.clear();
    known.exe.clear();
    known.appName.clear();
    known.icon.clear();
    char path[64], target[4096];
    snprintf(path, sizeof path, "/proc/%d/exe", pid);
    const ssize_t length = readlink(path, target, sizeof target - 1);
    if (length > 0) {
        QString full = QString::fromLocal8Bit(target, length);
        if (full.endsWith(QLatin1String(" (deleted)")))
            full.chop(10);
        known.path = full;
        known.exe = full.section(QLatin1Char('/'), -1);
    }
    QString name = QString::fromUtf8(comm);
    if (comm.size() >= 15) {
        snprintf(path, sizeof path, "/proc/%d/cmdline", pid);
        const QByteArray line = slurp(path);
        const QString first = QString::fromLocal8Bit(line.constData()).section(QLatin1Char('/'), -1);
        if (known.exe.startsWith(name))
            name = known.exe;
        else if (first.startsWith(name) && !first.contains(QLatin1Char(' ')))
            name = first;
    }
    known.name = name;
    const auto app = m_apps.constFind(known.exe);
    if (app != m_apps.constEnd()) {
        known.appName = app->name;
        known.icon = app->icon;
    }
}

// Every connection's counters, and what each has carried since the last
// reading set aside for the process it turns out to belong to. One first
// seen is owed all it has carried so far.
void Sampler::readSockets()
{
    for (auto it = m_sockets.begin(); it != m_sockets.end(); ++it)
        it->seen = false;
    const auto take = [this](quint64 inode, const tcp_info &info, const QString &) {
        if (inode == 0)
            return;
        Socket &socket = m_sockets[inode];
        const quint64 sent = info.tcpi_bytes_acked, received = info.tcpi_bytes_received;
        const quint64 sentPackets = info.tcpi_segs_out, receivedPackets = info.tcpi_segs_in;
        if (sent < socket.sent || received < socket.received) {
            // The inode is another connection's now.
            socket = Socket();
        }
        socket.owedSent += sent - socket.sent;
        socket.owedReceived += received - socket.received;
        socket.owedSentPackets += sentPackets >= socket.sentPackets ? sentPackets - socket.sentPackets : 0;
        socket.owedReceivedPackets += receivedPackets >= socket.receivedPackets ? receivedPackets - socket.receivedPackets : 0;
        socket.sent = sent;
        socket.received = received;
        socket.sentPackets = sentPackets;
        socket.receivedPackets = receivedPackets;
        socket.seen = true;
    };
    connections(AF_INET, take);
    connections(AF_INET6, take);
    for (auto it = m_sockets.begin(); it != m_sockets.end();) {
        if (it->seen)
            ++it;
        else
            it = m_sockets.erase(it);
    }
}

// The processes holding the computer awake: logind's blocking inhibitors
// of sleep or of idling.
QSet<int> Sampler::awake() const
{
    QSet<int> holding;
    const QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.login1"), QStringLiteral("/org/freedesktop/login1"),
                                                             QStringLiteral("org.freedesktop.login1.Manager"), QStringLiteral("ListInhibitors"));
    const QDBusMessage reply = QDBusConnection::systemBus().call(call, QDBus::Block, 300);
    if (reply.type() != QDBusMessage::ReplyMessage || reply.arguments().isEmpty())
        return holding;
    const QVariant first = reply.arguments().constFirst();
    if (!first.canConvert<QDBusArgument>())
        return holding;
    const QDBusArgument list = first.value<QDBusArgument>();
    list.beginArray();
    while (!list.atEnd()) {
        QString what, who, why, mode;
        uint uid = 0, pid = 0;
        list.beginStructure();
        list >> what >> who >> why >> mode >> uid >> pid;
        list.endStructure();
        if (mode == QLatin1String("block") && (what.contains(QLatin1String("sleep")) || what.contains(QLatin1String("idle"))))
            holding.insert(int(pid));
    }
    list.endArray();
    return holding;
}

void Sampler::sample()
{
    const double seconds = m_first ? 0 : m_clock.nsecsElapsed() / 1e9;
    // Two readings on each other's heels (a tab changed as the timer
    // fired) would make rates of nothing: keep the one before.
    if (!m_first && seconds < 0.2)
        return;
    m_clock.start();
    m_first = false;

    struct Row {
        int pid = 0, ppid = 0, pgid = 0, threads = 0, ports = -1;
        uint uid = 0;
        double cpu = -1, cpuTime = 0, wakeups = -1, gpu = 0, gpuTime = 0;
        qint64 memory = 0, read = -1, written = -1;
        bool active = false, mine = false, usesGpu = false;
    };
    QList<Row> rows;
    Row kernel;
    bool kernelTimed = false;
    int allThreads = 0, count = 0;
    const uid_t self = geteuid();

    for (auto it = m_known.begin(); it != m_known.end(); ++it)
        it->seen = false;
    if (m_wantNetwork)
        readSockets();

    DIR *proc = opendir("/proc");
    if (!proc)
        return;
    char path[320], link[512];
    while (const dirent *entry = readdir(proc)) {
        if (entry->d_name[0] < '0' || entry->d_name[0] > '9')
            continue;
        const int pid = atoi(entry->d_name);
        if (pid <= 0)
            continue;
        snprintf(path, sizeof path, "/proc/%d/stat", pid);
        const QByteArray stat = slurp(path);
        const int open = stat.indexOf('('), close = stat.lastIndexOf(')');
        if (open < 0 || close < open || close + 2 >= stat.size())
            continue;
        const QByteArray comm = stat.mid(open + 1, close - open - 1);
        // From the state on: field n of proc(5) is fields[n - 3].
        const QList<QByteArray> fields = stat.mid(close + 2).split(' ');
        if (fields.size() < 22)
            continue;
        const quint64 ticks = fields[11].toULongLong() + fields[12].toULongLong();
        const quint64 start = fields[19].toULongLong();
        const int threads = fields[17].toInt();

        Known &known = m_known[pid];
        // A pid the kernel has given to another process starts over.
        const bool fresh = !known.measured || known.start != start;
        if (fresh) {
            known = Known();
            known.start = start;
            known.measured = true;
        }
        double cpu = -1;
        if (!fresh && seconds > 0 && ticks >= known.ticks)
            cpu = 100.0 * double(ticks - known.ticks) / double(m_tick) / seconds;
        known.ticks = ticks;
        known.seen = true;
        known.ppid = fields[1].toInt();
        allThreads += threads;
        ++count;

        if (fields[6].toULongLong() & KernelThread) {
            // One row for all of the kernel's threads.
            kernel.threads += 1;
            kernel.cpuTime += double(ticks) / double(m_tick);
            if (cpu >= 0) {
                kernel.cpu = (kernelTimed ? kernel.cpu : 0) + cpu;
                kernelTimed = true;
            }
            continue;
        }

        Row row;
        row.pid = pid;
        row.ppid = known.ppid;
        row.pgid = fields[2].toInt();
        row.threads = threads;
        row.cpu = cpu;
        row.cpuTime = double(ticks) / double(m_tick);
        row.active = cpu > 0 || fields[0] == "R";
        snprintf(path, sizeof path, "/proc/%d", pid);
        struct stat owner;
        row.uid = ::stat(path, &owner) == 0 ? owner.st_uid : 0;
        row.mine = row.uid == self || self == 0;
        if (known.comm != comm || known.name.isEmpty())
            name(pid, known, comm);

        // Its own memory: what it holds in RAM less what it shares.
        snprintf(path, sizeof path, "/proc/%d/statm", pid);
        const QList<QByteArray> pages = slurp(path).split(' ');
        if (pages.size() >= 3)
            row.memory = qMax<qint64>(0, pages[1].toLongLong() - pages[2].toLongLong()) * m_page;

        if (m_wantWakeups) {
            const qint64 switches = voluntarySwitches(pid, threads);
            if (switches >= 0 && known.switches >= 0 && seconds > 0)
                row.wakeups = double(qMax<qint64>(0, switches - known.switches)) / seconds;
            known.switches = switches;
        } else {
            known.switches = -1;
        }
        if (m_wantDisk) {
            snprintf(path, sizeof path, "/proc/%d/io", pid);
            const QByteArray io = slurp(path);
            row.read = after(io, "\nread_bytes:");
            row.written = after(io, "\nwrite_bytes:");
        }
        if ((m_wantNetwork || m_wantPorts || m_wantGpu) && row.mine) {
            // Count open file descriptors (shown as Ports on Memory), map
            // sockets to processes on Network, and read DRM fdinfo GPU engine
            // nanoseconds (AMD/Intel/VirtIO/NVIDIA) when GPU metrics are wanted.
            snprintf(path, sizeof path, "/proc/%d/fd", pid);
            if (DIR *files = opendir(path)) {
                int fds = 0;
                QSet<QByteArray> drmClients;
                quint64 totalGpuNs = 0;
                bool sawDrm = false;
                while (const dirent *file = readdir(files)) {
                    if (file->d_name[0] == '.')
                        continue;
                    ++fds;
                    if (!m_wantNetwork && !m_wantGpu)
                        continue;
                    snprintf(path, sizeof path, "/proc/%d/fd/%s", pid, file->d_name);
                    const ssize_t length = readlink(path, link, sizeof link - 1);
                    if (length <= 0)
                        continue;
                    link[length] = 0;
                    if (m_wantNetwork) {
                        const quint64 inode = socketInode(link);
                        if (inode != 0) {
                            const auto socket = m_sockets.find(inode);
                            if (socket != m_sockets.end() && socket->pid < 0)
                                socket->pid = pid;
                        }
                    }
                    if (m_wantGpu && strncmp(link, "/dev/dri/", 9) == 0) {
                        sawDrm = true;
                        snprintf(path, sizeof path, "/proc/%d/fdinfo/%s", pid, file->d_name);
                        const QByteArray fdinfo = slurp(path);
                        QByteArray clientId;
                        quint64 clientNs = 0;
                        const QList<QByteArray> infoLines = fdinfo.split('\n');
                        for (const QByteArray &ln : infoLines) {
                            if (ln.startsWith("drm-client-id:")) {
                                clientId = ln.mid(14).trimmed();
                            } else if (ln.startsWith("drm-engine-")) {
                                const int colon = ln.indexOf(':');
                                if (colon < 0)
                                    continue;
                                const QList<QByteArray> parts = ln.mid(colon + 1).simplified().split(' ');
                                if (parts.isEmpty())
                                    continue;
                                quint64 v = parts[0].toULongLong();
                                if (parts.size() >= 2) {
                                    if (parts[1] == "us") v *= 1000ULL;
                                    else if (parts[1] == "ms") v *= 1000000ULL;
                                    else if (parts[1] == "s") v *= 1000000000ULL;
                                }
                                clientNs += v;
                            }
                        }
                        if (clientId.isEmpty() || !drmClients.contains(clientId)) {
                            if (!clientId.isEmpty())
                                drmClients.insert(clientId);
                            totalGpuNs += clientNs;
                        }
                    }
                }
                closedir(files);
                if (m_wantPorts)
                    row.ports = fds;
                if (sawDrm) {
                    row.usesGpu = true;
                    row.gpuTime = double(totalGpuNs) / 1e9;
                    if (known.hasGpu && seconds > 0 && totalGpuNs >= known.gpuNs)
                        row.gpu = 100.0 * double(totalGpuNs - known.gpuNs) / 1e9 / seconds;
                    known.gpuNs = totalGpuNs;
                    known.hasGpu = true;
                }
            }
        }
        rows.append(row);
    }
    closedir(proc);

    for (auto it = m_known.begin(); it != m_known.end();) {
        if (it->seen)
            ++it;
        else
            it = m_known.erase(it);
    }
    // Each connection's traffic to the process it belongs to; one whose
    // process has gone is free for another that holds it.
    for (auto it = m_sockets.begin(); it != m_sockets.end(); ++it) {
        if (it->pid < 0)
            continue;
        const auto owner = m_known.find(it->pid);
        if (owner == m_known.end()) {
            it->pid = -1;
            continue;
        }
        owner->sent += qint64(it->owedSent);
        owner->received += qint64(it->owedReceived);
        owner->sentPackets += qint64(it->owedSentPackets);
        owner->receivedPackets += qint64(it->owedReceivedPackets);
        it->owedSent = it->owedReceived = it->owedSentPackets = it->owedReceivedPackets = 0;
    }

    m_system = machine(allThreads, count, seconds);
    const QSet<int> holding = m_wantSleep ? awake() : QSet<int>();

    static const QString archKind = [] {
        const QString arch = QSysInfo::currentCpuArchitecture();
        return arch == QLatin1String("arm64") ? QStringLiteral("ARM64") : arch;
    }();
    QVariantList list;
    list.reserve(rows.size() + 1);
    if (kernel.threads > 0) {
        QVariantMap row;
        row.insert(QStringLiteral("pid"), 0);
        row.insert(QStringLiteral("ppid"), 0);
        row.insert(QStringLiteral("pgid"), 0);
        row.insert(QStringLiteral("uid"), 0);
        row.insert(QStringLiteral("user"), userName(0));
        row.insert(QStringLiteral("name"), QStringLiteral("kernel_task"));
        row.insert(QStringLiteral("icon"), QString());
        row.insert(QStringLiteral("windowed"), false);
        row.insert(QStringLiteral("threads"), kernel.threads);
        row.insert(QStringLiteral("ports"), -1);
        row.insert(QStringLiteral("cpu"), kernel.cpu);
        row.insert(QStringLiteral("cpuTime"), kernel.cpuTime);
        row.insert(QStringLiteral("kind"), archKind);
        row.insert(QStringLiteral("gpu"), 0.0);
        row.insert(QStringLiteral("gpuTime"), 0.0);
        row.insert(QStringLiteral("usesGpu"), false);
        row.insert(QStringLiteral("active"), kernel.cpu > 0);
        row.insert(QStringLiteral("memory"), m_kernelMemory);
        row.insert(QStringLiteral("wakeups"), -1);
        row.insert(QStringLiteral("read"), -1);
        row.insert(QStringLiteral("written"), -1);
        row.insert(QStringLiteral("sent"), -1);
        row.insert(QStringLiteral("received"), -1);
        row.insert(QStringLiteral("sentPackets"), -1);
        row.insert(QStringLiteral("receivedPackets"), -1);
        row.insert(QStringLiteral("sleep"), false);
        list.append(row);
    }
    for (const Row &one : std::as_const(rows)) {
        const Known &known = m_known[one.pid];
        // An app's own process has its name and icon; the helpers it starts
        // from the same file keep the names they give themselves.
        const auto parent = m_known.constFind(one.ppid);
        const bool app = !known.appName.isEmpty() && (parent == m_known.constEnd() || parent->exe != known.exe);
        QVariantMap row;
        row.insert(QStringLiteral("pid"), one.pid);
        row.insert(QStringLiteral("ppid"), one.ppid);
        row.insert(QStringLiteral("pgid"), one.pgid);
        row.insert(QStringLiteral("uid"), one.uid);
        row.insert(QStringLiteral("user"), userName(one.uid));
        row.insert(QStringLiteral("name"), app ? known.appName : known.name);
        row.insert(QStringLiteral("icon"), app ? known.icon : QString());
        row.insert(QStringLiteral("windowed"), app && !known.icon.isEmpty());
        row.insert(QStringLiteral("threads"), one.threads);
        row.insert(QStringLiteral("ports"), one.ports);
        row.insert(QStringLiteral("cpu"), one.cpu);
        row.insert(QStringLiteral("cpuTime"), one.cpuTime);
        row.insert(QStringLiteral("kind"), archKind);
        row.insert(QStringLiteral("gpu"), one.gpu);
        row.insert(QStringLiteral("gpuTime"), one.gpuTime);
        row.insert(QStringLiteral("usesGpu"), one.usesGpu);
        row.insert(QStringLiteral("active"), one.active);
        row.insert(QStringLiteral("memory"), one.memory);
        row.insert(QStringLiteral("wakeups"), one.wakeups);
        row.insert(QStringLiteral("read"), one.read);
        row.insert(QStringLiteral("written"), one.written);
        const bool counted = m_wantNetwork && one.mine;
        row.insert(QStringLiteral("sent"), counted ? known.sent : -1);
        row.insert(QStringLiteral("received"), counted ? known.received : -1);
        row.insert(QStringLiteral("sentPackets"), counted ? known.sentPackets : -1);
        row.insert(QStringLiteral("receivedPackets"), counted ? known.receivedPackets : -1);
        row.insert(QStringLiteral("sleep"), holding.contains(one.pid));
        list.append(row);
    }
    m_processes = list;
    Q_EMIT sampled();
}

// The whole machine's counters as the kernel keeps them (monitor.mjs makes
// shares and rates of them): cpu (the first line of /proc/stat), meminfo
// (kB, with ZramUsed), some and full (memory pressure, ten-second
// averages), the disks' reads, writes, readBytes and writtenBytes, the
// network's packetsIn, packetsOut, bytesIn and bytesOut, threads and
// count, and the seconds since the reading before.
QVariantMap Sampler::machine(int threads, int count, double seconds)
{
    QVariantMap all;
    all.insert(QStringLiteral("threads"), threads);
    all.insert(QStringLiteral("count"), count);
    all.insert(QStringLiteral("seconds"), seconds);

    QVariantList cpu;
    QVariantList cores;
    const QByteArray stat = slurp("/proc/stat");
    const QList<QByteArray> statLines = stat.split('\n');
    for (const QByteArray &line : statLines) {
        if (!line.startsWith("cpu"))
            continue;
        const QList<QByteArray> fields = line.simplified().split(' ');
        if (fields.size() < 5)
            continue;
        if (fields[0] == "cpu") {
            for (int i = 1; i < fields.size() && i <= 8; ++i)
                cpu.append(fields[i].toDouble());
        } else if (fields[0].size() > 3 && fields[0][3] >= '0' && fields[0][3] <= '9') {
            QVariantList oneCore;
            for (int i = 1; i < fields.size() && i <= 8; ++i)
                oneCore.append(fields[i].toDouble());
            cores.append(QVariant(oneCore));
        }
    }
    all.insert(QStringLiteral("cpu"), cpu);
    all.insert(QStringLiteral("cores"), cores);

    // DRM GPU busy percentages (AMD/Intel sysfs), when exposed by the kernel driver.
    QVariantList gpus;
    QStringList drmCards;
    if (DIR *drm = opendir("/sys/class/drm")) {
        while (const dirent *ent = readdir(drm)) {
            if (strncmp(ent->d_name, "card", 4) != 0 || strchr(ent->d_name, '-') != nullptr)
                continue;
            drmCards.append(QString::fromLatin1(ent->d_name));
        }
        closedir(drm);
    }
    std::sort(drmCards.begin(), drmCards.end(), [](const QString &a, const QString &b) {
        const int na = a.mid(4).toInt();
        const int nb = b.mid(4).toInt();
        return na != nb ? na < nb : a < b;
    });
    char gpath[320];
    for (const QString &card : std::as_const(drmCards)) {
        const QByteArray cardBytes = card.toLatin1();
        snprintf(gpath, sizeof gpath, "/sys/class/drm/%s/device/uevent", cardBytes.constData());
        const QByteArray uevent = slurp(gpath);
        if (uevent.isEmpty())
            continue;
        QString driver = card;
        for (const QByteArray &ln : uevent.split('\n')) {
            if (ln.startsWith("DRIVER=")) {
                driver = QString::fromLatin1(ln.mid(7).trimmed());
                break;
            }
        }
        snprintf(gpath, sizeof gpath, "/sys/class/drm/%s/device/gpu_busy_percent", cardBytes.constData());
        const QByteArray busyRaw = slurp(gpath).trimmed();
        bool busyOk = false;
        const double busyVal = busyRaw.toDouble(&busyOk);
        const double busy = (busyOk && std::isfinite(busyVal)) ? busyVal : -1.0;
        gpus.append(QVariantMap{
            {QStringLiteral("name"), QStringLiteral("GPU %1 (%2)").arg(gpus.size() + 1).arg(driver)},
            {QStringLiteral("busy"), busy},
        });
    }
    all.insert(QStringLiteral("gpus"), gpus);

    // Battery & AC adapter telemetry from Linux /sys/class/power_supply/* for the Energy tab.
    bool batPresent = false;
    bool acOnline = false;
    bool sawMains = false;
    double energyNowUwh = 0.0, energyFullUwh = 0.0, powerNowUw = 0.0;
    double fallbackCapSum = 0.0;
    int batCount = 0;
    QString batStatus;
    if (DIR *ps = opendir("/sys/class/power_supply")) {
        char ppath[320];
        auto readNum = [&](const char *dev, const char *attr) -> double {
            snprintf(ppath, sizeof ppath, "/sys/class/power_supply/%s/%s", dev, attr);
            const QByteArray raw = slurp(ppath).trimmed();
            bool ok = false;
            const double v = raw.toDouble(&ok);
            return (ok && std::isfinite(v)) ? v : -1.0;
        };
        while (const dirent *ent = readdir(ps)) {
            if (ent->d_name[0] == '.')
                continue;
            snprintf(ppath, sizeof ppath, "/sys/class/power_supply/%s/type", ent->d_name);
            const QByteArray kind = slurp(ppath).trimmed();
            if (kind == "Mains") {
                sawMains = true;
                if (readNum(ent->d_name, "online") > 0.5)
                    acOnline = true;
            } else if (kind == "Battery") {
                const double pres = readNum(ent->d_name, "present");
                if (pres == 0.0)
                    continue;
                batPresent = true;
                ++batCount;
                snprintf(ppath, sizeof ppath, "/sys/class/power_supply/%s/status", ent->d_name);
                const QString st = QString::fromLatin1(slurp(ppath).trimmed());
                if (batStatus.isEmpty() || st == QLatin1String("Discharging") || st == QLatin1String("Charging"))
                    batStatus = st;
                const double eNow = readNum(ent->d_name, "energy_now");
                const double eFull = readNum(ent->d_name, "energy_full");
                const double pNow = readNum(ent->d_name, "power_now");
                if (eFull > 0.0 && eNow >= 0.0) {
                    energyNowUwh += eNow;
                    energyFullUwh += eFull;
                    if (pNow > 0.0)
                        powerNowUw += pNow;
                } else {
                    const double cNow = readNum(ent->d_name, "charge_now");
                    const double cFull = readNum(ent->d_name, "charge_full");
                    const double volt = readNum(ent->d_name, "voltage_now");
                    const double curr = readNum(ent->d_name, "current_now");
                    if (cFull > 0.0 && cNow >= 0.0 && volt > 0.0) {
                        energyNowUwh += (cNow * volt) / 1e6;
                        energyFullUwh += (cFull * volt) / 1e6;
                        if (curr > 0.0)
                            powerNowUw += (curr * volt) / 1e6;
                    }
                }
                const double cap = readNum(ent->d_name, "capacity");
                if (cap >= 0.0)
                    fallbackCapSum += cap;
            }
        }
        closedir(ps);
    }
    if (!sawMains && !batPresent)
        acOnline = true;
    const double batPercent = energyFullUwh > 0.0
        ? qBound(0.0, 100.0 * energyNowUwh / energyFullUwh, 100.0)
        : (batCount > 0 ? qBound(0.0, fallbackCapSum / batCount, 100.0) : 0.0);
    const double batWatts = powerNowUw > 0.0 ? powerNowUw / 1e6 : 0.0;
    int minsRem = -1;
    if (batPresent && powerNowUw > 1000.0 && energyFullUwh > 0.0) {
        if (batStatus == QLatin1String("Discharging")) {
            const double mins = (energyNowUwh / powerNowUw) * 60.0;
            if (std::isfinite(mins))
                minsRem = qRound(qBound(0.0, mins, 600000.0));
        } else if (batStatus == QLatin1String("Charging") && energyFullUwh >= energyNowUwh) {
            const double mins = ((energyFullUwh - energyNowUwh) / powerNowUw) * 60.0;
            if (std::isfinite(mins))
                minsRem = qRound(qBound(0.0, mins, 600000.0));
        }
    }
    QVariantMap battery;
    battery.insert(QStringLiteral("present"), batPresent);
    battery.insert(QStringLiteral("percent"), batPercent);
    battery.insert(QStringLiteral("status"), batPresent ? (batStatus.isEmpty() ? QCoreApplication::translate("Ambrosia", "Unknown") : batStatus) : QCoreApplication::translate("Ambrosia", "AC Power"));
    battery.insert(QStringLiteral("watts"), batWatts);
    battery.insert(QStringLiteral("acOnline"), acOnline);
    battery.insert(QStringLiteral("minutesRemaining"), minsRem);
    all.insert(QStringLiteral("battery"), battery);

    QVariantMap memory;
    const QList<QByteArray> lines = slurp("/proc/meminfo").split('\n');
    for (const QByteArray &line : lines) {
        const int colon = line.indexOf(':');
        if (colon > 0)
            memory.insert(QString::fromLatin1(line.left(colon)), strtod(line.constData() + colon + 1, nullptr));
    }
    double zram = 0;
    if (DIR *blocks = opendir("/sys/block")) {
        char path[320];
        while (const dirent *block = readdir(blocks)) {
            if (strncmp(block->d_name, "zram", 4) != 0)
                continue;
            snprintf(path, sizeof path, "/sys/block/%s/mm_stat", block->d_name);
            const QList<QByteArray> numbers = slurp(path).simplified().split(' ');
            if (numbers.size() >= 3)
                zram += numbers[2].toDouble() / 1024;
        }
        closedir(blocks);
    }
    memory.insert(QStringLiteral("ZramUsed"), zram);
    all.insert(QStringLiteral("meminfo"), memory);
    const auto kb = [&memory](const char *name) { return memory.value(QLatin1String(name)).toDouble(); };
    m_kernelMemory = qint64(kb("SUnreclaim") + kb("KernelStack") + kb("PageTables") + kb("Percpu")) * 1024;

    const QByteArray pressure = slurp("/proc/pressure/memory");
    const auto average = [&pressure](const char *kind) {
        const int line = pressure.indexOf(kind);
        const int at = line < 0 ? -1 : pressure.indexOf("avg10=", line);
        return at < 0 ? 0.0 : strtod(pressure.constData() + at + 6, nullptr);
    };
    all.insert(QStringLiteral("some"), average("some"));
    all.insert(QStringLiteral("full"), average("full"));

    // Whole disks only: a partition's traffic is its disk's too, and a
    // mapped or looped device's is that of the disk under it.
    double reads = 0, writes = 0, readSectors = 0, writtenSectors = 0;
    const QList<QByteArray> disks = slurp("/proc/diskstats").split('\n');
    for (const QByteArray &line : disks) {
        const QList<QByteArray> f = line.simplified().split(' ');
        if (f.size() < 10)
            continue;
        const QString name = QString::fromLatin1(f[2]);
        auto whole = m_disks.constFind(name);
        if (whole == m_disks.constEnd()) {
            static const char *const layered[] = {"loop", "ram", "zram", "dm-", "md", "sr", "fd"};
            bool real = access(("/sys/block/" + f[2]).constData(), F_OK) == 0;
            for (const char *prefix : layered)
                real = real && !f[2].startsWith(prefix);
            whole = m_disks.insert(name, real);
        }
        if (!*whole)
            continue;
        reads += f[3].toDouble();
        readSectors += f[5].toDouble();
        writes += f[7].toDouble();
        writtenSectors += f[9].toDouble();
    }
    all.insert(QStringLiteral("reads"), reads);
    all.insert(QStringLiteral("writes"), writes);
    all.insert(QStringLiteral("readBytes"), readSectors * 512);
    all.insert(QStringLiteral("writtenBytes"), writtenSectors * 512);

    double packetsIn = 0, packetsOut = 0, bytesIn = 0, bytesOut = 0;
    const QList<QByteArray> interfaces = slurp("/proc/net/dev").split('\n');
    for (const QByteArray &line : interfaces) {
        const int colon = line.indexOf(':');
        if (colon < 0 || line.left(colon).trimmed() == "lo")
            continue;
        const QList<QByteArray> f = line.mid(colon + 1).simplified().split(' ');
        if (f.size() < 10)
            continue;
        bytesIn += f[0].toDouble();
        packetsIn += f[1].toDouble();
        bytesOut += f[8].toDouble();
        packetsOut += f[9].toDouble();
    }
    all.insert(QStringLiteral("packetsIn"), packetsIn);
    all.insert(QStringLiteral("packetsOut"), packetsOut);
    all.insert(QStringLiteral("bytesIn"), bytesIn);
    all.insert(QStringLiteral("bytesOut"), bytesOut);
    return all;
}

QVariantMap Sampler::inspect(int pid)
{
    QVariantMap about;
    if (pid <= 0) {
        about.insert(QStringLiteral("gone"), true);
        return about;
    }
    char path[320];
    snprintf(path, sizeof path, "/proc/%d/stat", pid);
    const QByteArray stat = slurp(path);
    const int close = stat.lastIndexOf(')');
    const QList<QByteArray> fields = close < 0 ? QList<QByteArray>() : stat.mid(close + 2).split(' ');
    if (fields.size() < 22) {
        about.insert(QStringLiteral("gone"), true);
        return about;
    }
    const auto called = [this](int id) {
        if (id == 0)
            return QStringLiteral("kernel_task (0)");
        const auto known = m_known.constFind(id);
        const QString name = known == m_known.constEnd() ? QString() : (known->appName.isEmpty() ? known->name : known->appName);
        return name.isEmpty() ? QString::number(id) : QStringLiteral("%1 (%2)").arg(name).arg(id);
    };
    const int ppid = fields[1].toInt();
    const auto known = m_known.constFind(pid);
    about.insert(QStringLiteral("gone"), false);
    about.insert(QStringLiteral("exe"), known == m_known.constEnd() ? QString() : known->path);
    about.insert(QStringLiteral("parent"), called(ppid));
    about.insert(QStringLiteral("parentPid"), ppid);
    about.insert(QStringLiteral("group"), called(fields[2].toInt()));
    snprintf(path, sizeof path, "/proc/%d", pid);
    struct stat owner;
    const uint uid = ::stat(path, &owner) == 0 ? owner.st_uid : 0;
    about.insert(QStringLiteral("user"), QStringLiteral("%1 (%2)").arg(userName(uid)).arg(uid));
    const int threads = fields[17].toInt();
    about.insert(QStringLiteral("threads"), threads);
    about.insert(QStringLiteral("cpuTime"), double(fields[11].toULongLong() + fields[12].toULongLong()) / double(m_tick));
    const double minor = fields[7].toDouble(), major = fields[9].toDouble();
    about.insert(QStringLiteral("faults"), minor + major);
    about.insert(QStringLiteral("pageIns"), major);
    about.insert(QStringLiteral("vsize"), fields[20].toDouble());
    snprintf(path, sizeof path, "/proc/%d/statm", pid);
    const QList<QByteArray> pages = slurp(path).split(' ');
    const double resident = pages.size() >= 3 ? pages[1].toDouble() * m_page : 0;
    const double shared = pages.size() >= 3 ? pages[2].toDouble() * m_page : 0;
    about.insert(QStringLiteral("rss"), resident);
    about.insert(QStringLiteral("shared"), shared);
    about.insert(QStringLiteral("own"), qMax(0.0, resident - shared));
    // Every switch, asked for or not, of every thread.
    double switches = 0;
    snprintf(path, sizeof path, "/proc/%d/task", pid);
    if (DIR *tasks = opendir(path)) {
        while (const dirent *task = readdir(tasks)) {
            if (task->d_name[0] < '0' || task->d_name[0] > '9')
                continue;
            snprintf(path, sizeof path, "/proc/%d/task/%s/status", pid, task->d_name);
            const QByteArray status = slurp(path);
            switches += qMax<qint64>(0, after(status, "\nvoluntary_ctxt_switches:")) + qMax<qint64>(0, after(status, "\nnonvoluntary_ctxt_switches:"));
        }
        closedir(tasks);
    }
    about.insert(QStringLiteral("switches"), switches);
    // Open file descriptor count ("Ports") and syscall/disk I/O totals.
    int fdCount = 0;
    snprintf(path, sizeof path, "/proc/%d/fd", pid);
    if (DIR *fds = opendir(path)) {
        while (const dirent *fd = readdir(fds)) {
            if (fd->d_name[0] >= '0' && fd->d_name[0] <= '9')
                ++fdCount;
        }
        closedir(fds);
    }
    about.insert(QStringLiteral("ports"), fdCount);
    snprintf(path, sizeof path, "/proc/%d/io", pid);
    const QByteArray ioData = slurp(path);
    const qint64 syscr = qMax<qint64>(0, after(ioData, "\nsyscr:"));
    const qint64 syscw = qMax<qint64>(0, after(ioData, "\nsyscw:"));
    const qint64 rbytes = qMax<qint64>(0, after(ioData, "\nread_bytes:"));
    const qint64 wbytes = qMax<qint64>(0, after(ioData, "\nwrite_bytes:"));
    about.insert(QStringLiteral("syscalls"), double(syscr + syscw));
    about.insert(QStringLiteral("readBytes"), double(rbytes));
    about.insert(QStringLiteral("writeBytes"), double(wbytes));
    about.insert(QStringLiteral("hangs"), 0);
    return about;
}

QString Sampler::sampleProcess(int pid)
{
    if (pid <= 0)
        return QCoreApplication::translate("Ambrosia", "Invalid process ID.");
    char path[128];
    snprintf(path, sizeof path, "/proc/%d/status", pid);
    const QByteArray status = slurp(path);
    if (status.isEmpty())
        return QCoreApplication::translate("Ambrosia", "Process %1 has exited or cannot be read.").arg(pid);

    QStringList out;
    const auto known = m_known.constFind(pid);
    const QString procName = known != m_known.constEnd()
        ? (known->appName.isEmpty() ? known->name : known->appName)
        : QString::number(pid);
    out << QCoreApplication::translate("Ambrosia", "Analysis of sampling %1 (pid %2) every 1 millisecond").arg(procName).arg(pid);
    out << QCoreApplication::translate("Ambrosia", "Process:          %1 [%2]").arg(procName).arg(pid);
    if (known != m_known.constEnd() && !known->path.isEmpty())
        out << QCoreApplication::translate("Ambrosia", "Path:             %1").arg(known->path);
    snprintf(path, sizeof path, "/proc/%d/cmdline", pid);
    QByteArray cmd = slurp(path);
    if (!cmd.isEmpty()) {
        cmd.replace('\0', ' ');
        out << QCoreApplication::translate("Ambrosia", "Command:          %1").arg(QString::fromLocal8Bit(cmd).trimmed());
    }
    out << QCoreApplication::translate("Ambrosia", "Date/Time:        %1").arg(QDateTime::currentDateTime().toString(Qt::ISODateWithMs));
    out << QCoreApplication::translate("Ambrosia", "OS Version:       %1 (%2)").arg(QSysInfo::prettyProductName(), QSysInfo::kernelVersion());
    out << QCoreApplication::translate("Ambrosia", "Architecture:     %1").arg(QSysInfo::currentCpuArchitecture());

    // Pull key status fields (PPid, Threads, VmSize, VmRSS, State)
    const auto statusLines = status.split('\n');
    for (const QByteArray &line : statusLines) {
        if (line.startsWith("State:") || line.startsWith("PPid:") || line.startsWith("Threads:")
            || line.startsWith("VmSize:") || line.startsWith("VmRSS:") || line.startsWith("voluntary_ctxt_switches:")
            || line.startsWith("nonvoluntary_ctxt_switches:")) {
            const int colon = line.indexOf(':');
            if (colon > 0) {
                const QString k = QString::fromLatin1(line.left(colon)).trimmed();
                const QString v = QString::fromLatin1(line.mid(colon + 1)).trimmed();
                out << QStringLiteral("%1 %2").arg((k + QLatin1Char(':')).leftJustified(17)).arg(v);
            }
        }
    }

    out << QString();
    out << QCoreApplication::translate("Ambrosia", "Call graph / threads:");

    QList<int> tids;
    snprintf(path, sizeof path, "/proc/%d/task", pid);
    if (DIR *tasks = opendir(path)) {
        while (const dirent *task = readdir(tasks)) {
            if (task->d_name[0] >= '0' && task->d_name[0] <= '9')
                tids.append(atoi(task->d_name));
        }
        closedir(tasks);
    }
    std::sort(tids.begin(), tids.end());
    constexpr int kMaxSampleThreads = 256;
    const int shownThreads = std::min<int>(kMaxSampleThreads, tids.size());
    for (int i = 0; i < shownThreads; ++i) {
        const int tid = tids.at(i);
        snprintf(path, sizeof path, "/proc/%d/task/%d/comm", pid, tid);
        const QString tname = QString::fromLocal8Bit(slurp(path)).trimmed();
        snprintf(path, sizeof path, "/proc/%d/task/%d/wchan", pid, tid);
        const QString wchan = QString::fromLocal8Bit(slurp(path)).trimmed();
        out << QStringLiteral("  Thread %1%2%3")
                   .arg(tid)
                   .arg(tname.isEmpty() ? QString() : QStringLiteral(" (%1)").arg(tname))
                   .arg(wchan.isEmpty() || wchan == QLatin1String("0") ? QString() : QStringLiteral("  wchan: %1").arg(wchan));
        snprintf(path, sizeof path, "/proc/%d/task/%d/stack", pid, tid);
        const QByteArray stack = slurp(path);
        if (!stack.isEmpty()) {
            const auto frames = stack.split('\n');
            for (const QByteArray &frame : frames) {
                const QByteArray trimmed = frame.trimmed();
                if (!trimmed.isEmpty())
                    out << QStringLiteral("    %1").arg(QString::fromLocal8Bit(trimmed));
            }
        }
    }
    if (tids.size() > shownThreads)
        out << QCoreApplication::translate("Ambrosia", "  … %1 additional thread(s) omitted").arg(tids.size() - shownThreads);

    // Binary images summary from /proc/<pid>/maps (unique executable/shared library paths)
    snprintf(path, sizeof path, "/proc/%d/maps", pid);
    const QByteArray maps = slurp(path);
    if (!maps.isEmpty()) {
        QSet<QString> seenImages;
        QStringList images;
        for (const QByteArray &line : maps.split('\n')) {
            const int slash = line.indexOf('/');
            if (slash < 0)
                continue;
            const QString img = QString::fromLocal8Bit(line.mid(slash)).trimmed();
            if (!img.isEmpty() && !seenImages.contains(img)) {
                seenImages.insert(img);
                images << img;
                if (images.size() >= 60)
                    break;
            }
        }
        if (!images.isEmpty()) {
            out << QString();
            out << QCoreApplication::translate("Ambrosia", "Binary Images (%1 shown):").arg(images.size());
            for (const QString &img : std::as_const(images))
                out << QStringLiteral("  %1").arg(img);
        }
    }
    return out.join(QLatin1Char('\n'));
}

QString Sampler::runSpindump()
{
    QStringList out;
    out << QStringLiteral("Date/Time:        %1").arg(QDateTime::currentDateTime().toString(Qt::ISODateWithMs));
    out << QStringLiteral("Host:             %1").arg(QSysInfo::machineHostName());
    out << QStringLiteral("OS Version:       %1 (%2)").arg(QSysInfo::prettyProductName(), QSysInfo::kernelVersion());
    out << QStringLiteral("Architecture:     %1").arg(QSysInfo::currentCpuArchitecture());

    const QString loadAvg = QString::fromLatin1(slurp("/proc/loadavg")).trimmed();
    if (!loadAvg.isEmpty())
        out << QStringLiteral("Load Average:     %1").arg(loadAvg);
    const QString uptime = QString::fromLatin1(slurp("/proc/uptime")).trimmed().section(QLatin1Char(' '), 0, 0);
    if (!uptime.isEmpty())
        out << QStringLiteral("Uptime:           %1 s").arg(uptime);

    QVariantList procs = m_processes;
    std::sort(procs.begin(), procs.end(), [](const QVariant &a, const QVariant &b) {
        const QVariantMap ma = a.toMap();
        const QVariantMap mb = b.toMap();
        double ca = ma.value(QStringLiteral("cpu")).toDouble();
        double cb = mb.value(QStringLiteral("cpu")).toDouble();
        if (!std::isfinite(ca)) ca = -1.0;
        if (!std::isfinite(cb)) cb = -1.0;
        if (ca != cb)
            return ca > cb;
        return ma.value(QStringLiteral("memory")).toLongLong() > mb.value(QStringLiteral("memory")).toLongLong();
    });

    const int limit = std::min<int>(25, procs.size());
    out << QString();
    out << QStringLiteral("Spindump — Top %1 of %2 processes:").arg(limit).arg(procs.size());
    out << QString(72, QLatin1Char('='));

    for (int i = 0; i < limit; ++i) {
        const QVariantMap p = procs.at(i).toMap();
        const int pid = p.value(QStringLiteral("pid")).toInt();
        if (pid <= 0)
            continue;
        const QString pname = p.value(QStringLiteral("name")).toString();
        const QString user = p.value(QStringLiteral("user")).toString();
        const double cpu = std::max(0.0, p.value(QStringLiteral("cpu")).toDouble());
        const double memMb = p.value(QStringLiteral("memory")).toLongLong() / (1024.0 * 1024.0);
        const int threads = p.value(QStringLiteral("threads")).toInt();
        out << QString();
        out << QStringLiteral("Process:          %1 [%2]  (user: %3, CPU: %4%, Memory: %5 MB, Threads: %6)")
                   .arg(pname)
                   .arg(pid)
                   .arg(user)
                   .arg(cpu, 0, 'f', 1)
                   .arg(memMb, 0, 'f', 1)
                   .arg(threads);
        char tpath[128];
        snprintf(tpath, sizeof tpath, "/proc/%d/task", pid);
        QList<int> tids;
        if (DIR *tasks = opendir(tpath)) {
            while (const dirent *task = readdir(tasks)) {
                if (task->d_name[0] >= '0' && task->d_name[0] <= '9')
                    tids.append(atoi(task->d_name));
            }
            closedir(tasks);
        }
        std::sort(tids.begin(), tids.end());
        const int maxThreads = std::min<int>(12, tids.size());
        for (int t = 0; t < maxThreads; ++t) {
            const int tid = tids.at(t);
            snprintf(tpath, sizeof tpath, "/proc/%d/task/%d/comm", pid, tid);
            const QString tname = QString::fromLocal8Bit(slurp(tpath)).trimmed();
            snprintf(tpath, sizeof tpath, "/proc/%d/task/%d/wchan", pid, tid);
            const QString wchan = QString::fromLocal8Bit(slurp(tpath)).trimmed();
            out << QStringLiteral("  Thread %1%2%3")
                       .arg(tid)
                       .arg(tname.isEmpty() ? QString() : QStringLiteral(" (%1)").arg(tname))
                       .arg(wchan.isEmpty() || wchan == QLatin1String("0") ? QString() : QStringLiteral("  wchan: %1").arg(wchan));
            snprintf(tpath, sizeof tpath, "/proc/%d/task/%d/stack", pid, tid);
            const QByteArray stack = slurp(tpath);
            if (!stack.isEmpty()) {
                int framesShown = 0;
                for (const QByteArray &frame : stack.split('\n')) {
                    const QByteArray trimmed = frame.trimmed();
                    if (!trimmed.isEmpty()) {
                        out << QStringLiteral("    %1").arg(QString::fromLocal8Bit(trimmed));
                        if (++framesShown >= 8)
                            break;
                    }
                }
            }
        }
        if (tids.size() > maxThreads)
            out << QStringLiteral("  … %1 additional thread(s) omitted").arg(tids.size() - maxThreads);
    }
    return out.join(QLatin1Char('\n'));
}

QVariantMap Sampler::runSystemDiagnostics()
{
    QStringList out;
    const QDateTime now = QDateTime::currentDateTime();
    out << QStringLiteral("Ambrosia System Diagnostics (sysdiagnose)");
    out << QString(72, QLatin1Char('='));
    out << QStringLiteral("Generated:        %1").arg(now.toString(Qt::ISODateWithMs));
    out << QStringLiteral("Hostname:         %1").arg(QSysInfo::machineHostName());
    out << QStringLiteral("OS:               %1").arg(QSysInfo::prettyProductName());
    out << QStringLiteral("Kernel:           %1 %2 (%3)")
               .arg(QSysInfo::kernelType(), QSysInfo::kernelVersion(), QSysInfo::currentCpuArchitecture());

    const QString version = QString::fromLatin1(slurp("/proc/version")).trimmed();
    if (!version.isEmpty())
        out << QStringLiteral("Proc Version:     %1").arg(version);
    const QString loadAvg = QString::fromLatin1(slurp("/proc/loadavg")).trimmed();
    if (!loadAvg.isEmpty())
        out << QStringLiteral("Load Average:     %1").arg(loadAvg);
    const QString uptime = QString::fromLatin1(slurp("/proc/uptime")).trimmed();
    if (!uptime.isEmpty())
        out << QStringLiteral("Uptime (s):       %1").arg(uptime);

    // CPU info summary
    const QByteArray cpuinfo = slurp("/proc/cpuinfo");
    if (!cpuinfo.isEmpty()) {
        QString model;
        QString hardware;
        int cores = 0;
        for (const QByteArray &line : cpuinfo.split('\n')) {
            if (line.startsWith("processor"))
                ++cores;
            else if (model.isEmpty() && line.startsWith("model name"))
                model = QString::fromLatin1(line.mid(line.indexOf(':') + 1)).trimmed();
            else if (hardware.isEmpty() && line.startsWith("Hardware"))
                hardware = QString::fromLatin1(line.mid(line.indexOf(':') + 1)).trimmed();
        }
        if (model.isEmpty())
            model = hardware;
        if (model.isEmpty()) {
            QByteArray dtModel = slurp("/proc/device-tree/model");
            dtModel.replace('\0', ' ');
            model = QString::fromUtf8(dtModel).trimmed();
        }
        out << QStringLiteral("CPU:              %1 (%2 logical cores)").arg(model.isEmpty() ? QStringLiteral("Unknown") : model).arg(cores);
    }

    // Memory summary
    const QByteArray meminfo = slurp("/proc/meminfo");
    if (!meminfo.isEmpty()) {
        out << QString();
        out << QStringLiteral("Memory (/proc/meminfo):");
        for (const QByteArray &line : meminfo.split('\n')) {
            if (line.startsWith("MemTotal:") || line.startsWith("MemFree:") || line.startsWith("MemAvailable:")
                || line.startsWith("Buffers:") || line.startsWith("Cached:") || line.startsWith("SwapTotal:")
                || line.startsWith("SwapFree:")) {
                out << QStringLiteral("  %1").arg(QString::fromLatin1(line).trimmed());
            }
        }
    }

    // Mounted storage volumes
    const auto volumes = QStorageInfo::mountedVolumes();
    if (!volumes.isEmpty()) {
        out << QString();
        out << QStringLiteral("Storage Volumes:");
        for (const QStorageInfo &vol : volumes) {
            if (!vol.isValid() || !vol.isReady() || vol.bytesTotal() <= 0)
                continue;
            const double totalGb = vol.bytesTotal() / (1024.0 * 1024.0 * 1024.0);
            const double freeGb = vol.bytesAvailable() / (1024.0 * 1024.0 * 1024.0);
            out << QStringLiteral("  %1  (%2)  %3 GB free / %4 GB total")
                       .arg(vol.rootPath(), QString::fromLatin1(vol.fileSystemType()))
                       .arg(freeGb, 0, 'f', 1)
                       .arg(totalGb, 0, 'f', 1);
        }
    }

    // Network interfaces
    const QByteArray netdev = slurp("/proc/net/dev");
    if (!netdev.isEmpty()) {
        out << QString();
        out << QStringLiteral("Network Interfaces (/proc/net/dev):");
        const auto lines = netdev.split('\n');
        for (int i = 2; i < lines.size(); ++i) {
            const QString trimmed = QString::fromLatin1(lines.at(i)).trimmed();
            if (!trimmed.isEmpty())
                out << QStringLiteral("  %1").arg(trimmed);
        }
    }

    // Top 20 processes by CPU and Memory
    QVariantList byCpu = m_processes;
    std::sort(byCpu.begin(), byCpu.end(), [](const QVariant &a, const QVariant &b) {
        double ca = a.toMap().value(QStringLiteral("cpu")).toDouble();
        double cb = b.toMap().value(QStringLiteral("cpu")).toDouble();
        if (!std::isfinite(ca)) ca = -1.0;
        if (!std::isfinite(cb)) cb = -1.0;
        return ca > cb;
    });
    out << QString();
    out << QStringLiteral("Top Processes by CPU:");
    const int cpuLimit = std::min<int>(20, byCpu.size());
    for (int i = 0; i < cpuLimit; ++i) {
        const QVariantMap p = byCpu.at(i).toMap();
        out << QStringLiteral("  PID %1  %2% CPU  %3 MB  %4 (%5)")
                   .arg(p.value(QStringLiteral("pid")).toInt(), 7)
                   .arg(std::max(0.0, p.value(QStringLiteral("cpu")).toDouble()), 5, 'f', 1)
                   .arg(p.value(QStringLiteral("memory")).toLongLong() / (1024.0 * 1024.0), 7, 'f', 1)
                   .arg(p.value(QStringLiteral("name")).toString(), p.value(QStringLiteral("user")).toString());
    }

    QVariantList byMem = m_processes;
    std::sort(byMem.begin(), byMem.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(QStringLiteral("memory")).toLongLong() > b.toMap().value(QStringLiteral("memory")).toLongLong();
    });
    out << QString();
    out << QStringLiteral("Top Processes by Memory:");
    const int memLimit = std::min<int>(20, byMem.size());
    for (int i = 0; i < memLimit; ++i) {
        const QVariantMap p = byMem.at(i).toMap();
        out << QStringLiteral("  PID %1  %2 MB  %3% CPU  %4 (%5)")
                   .arg(p.value(QStringLiteral("pid")).toInt(), 7)
                   .arg(p.value(QStringLiteral("memory")).toLongLong() / (1024.0 * 1024.0), 7, 'f', 1)
                   .arg(std::max(0.0, p.value(QStringLiteral("cpu")).toDouble()), 5, 'f', 1)
                   .arg(p.value(QStringLiteral("name")).toString(), p.value(QStringLiteral("user")).toString());
    }

    out << QString();
    out << runSpindump();

    const QString report = out.join(QLatin1Char('\n'));
    QString dir = QStandardPaths::writableLocation(QStandardPaths::DesktopLocation);
    if (dir.isEmpty() || !QDir(dir).exists())
        dir = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    if (dir.isEmpty() || !QDir(dir).exists())
        dir = QDir::homePath();

    const QString baseStamp = now.toString(QStringLiteral("yyyy-MM-dd_HH-mm-ss"));
    QString fullPath = QDir(dir).filePath(QStringLiteral("sysdiagnose_%1.txt").arg(baseStamp));
    for (int seq = 2; QFileInfo::exists(fullPath) && seq <= 100; ++seq)
        fullPath = QDir(dir).filePath(QStringLiteral("sysdiagnose_%1_%2.txt").arg(baseStamp).arg(seq));
    bool saved = false;
    QSaveFile sf(fullPath);
    if (sf.open(QIODevice::WriteOnly | QIODevice::Text)) {
        sf.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
        const QByteArray payload = report.toUtf8();
        if (sf.write(payload) == payload.size())
            saved = sf.commit();
        else
            sf.cancelWriting();
    }
    return {
        { QStringLiteral("ok"), saved },
        { QStringLiteral("path"), saved ? fullPath : QString() },
        { QStringLiteral("report"), report },
        { QStringLiteral("lines"), out.size() },
    };
}

QString Sampler::openFiles(int pid)
{
    if (pid <= 0)
        return {};
    char path[320], link[4096];
    QStringList lines;
    const auto target = [&](const char *name) -> QString {
        snprintf(path, sizeof path, "/proc/%d/%s", pid, name);
        const ssize_t length = readlink(path, link, sizeof link - 1);
        return length > 0 ? QString::fromLocal8Bit(link, length) : QString();
    };
    const QString cwd = target("cwd");
    if (cwd.isEmpty())
        return {};
    lines << QStringLiteral("cwd") << cwd;
    const QString exe = target("exe");
    if (!exe.isEmpty())
        lines << QStringLiteral("txt") << exe;

    QHash<quint64, QString> ends;
    const auto note = [&ends](quint64 inode, const tcp_info &, const QString &where) { ends.insert(inode, where); };
    connections(AF_INET, note);
    connections(AF_INET6, note);

    QList<int> numbers;
    snprintf(path, sizeof path, "/proc/%d/fd", pid);
    if (DIR *files = opendir(path)) {
        while (const dirent *file = readdir(files)) {
            if (file->d_name[0] >= '0' && file->d_name[0] <= '9')
                numbers.append(atoi(file->d_name));
        }
        closedir(files);
    }
    std::sort(numbers.begin(), numbers.end());
    constexpr int kMaxOpenFds = 2000;
    const int shownFds = std::min<int>(kMaxOpenFds, numbers.size());
    for (int i = 0; i < shownFds; ++i) {
        const int number = numbers.at(i);
        char name[32];
        snprintf(name, sizeof name, "fd/%d", number);
        QString what = target(name);
        if (what.isEmpty())
            continue;
        const quint64 inode = socketInode(what.toLocal8Bit().constData());
        if (inode != 0 && ends.contains(inode))
            what = ends.value(inode);
        lines << QString::number(number) << what;
    }
    if (numbers.size() > shownFds)
        lines << QStringLiteral("…") << QCoreApplication::translate("Ambrosia", "%1 additional open file descriptor(s) omitted").arg(numbers.size() - shownFds);
    return lines.join(QLatin1Char('\n'));
}

int Sampler::quit(int pid, bool force)
{
    if (pid <= 1)
        return EPERM;
    if (::kill(pid, force ? SIGKILL : SIGTERM) == 0) {
        QTimer::singleShot(600, this, &Sampler::sample);
        return 0;
    }
    return errno;
}

void Sampler::quitAsAdministrator(int pid, bool force)
{
    if (pid <= 1)
        return;
    // polkit asks for an administrator's password (the shell's own prompt).
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart)
            proc->deleteLater();
    });
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        proc->deleteLater();
        QTimer::singleShot(300, this, &Sampler::sample);
    });
    proc->start(QStringLiteral("pkexec"), {QStringLiteral("kill"), QStringLiteral("-s"), force ? QStringLiteral("KILL") : QStringLiteral("TERM"), QStringLiteral("--"), QString::number(pid)});
}

int Sampler::sendSignal(int pid, int sig)
{
    if (pid <= 1 || sig <= 0 || sig >= 64)
        return EPERM;
    if (::kill(pid, sig) == 0) {
        QTimer::singleShot(600, this, &Sampler::sample);
        return 0;
    }
    return errno;
}

void Sampler::sendSignalAsAdministrator(int pid, int sig)
{
    if (pid <= 1 || sig <= 0 || sig >= 64)
        return;
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart)
            proc->deleteLater();
    });
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        proc->deleteLater();
        QTimer::singleShot(300, this, &Sampler::sample);
    });
    proc->start(QStringLiteral("pkexec"), {QStringLiteral("kill"), QStringLiteral("-s"), QString::number(sig), QStringLiteral("--"), QString::number(pid)});
}
