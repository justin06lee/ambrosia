#include "printers.h"

#include "dryrun.h"
#include "printers_args.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QLocale>
#include <QPointer>
#include <QProcess>
#include <QSaveFile>
#include <QThread>
#include <QTimer>
#include <QUrl>
#include <algorithm>
#include <functional>
#include <cups/cups.h>
#include <sys/socket.h>

using namespace Qt::StringLiterals;

namespace
{
struct Paper {
    const char *name;
    const char *pwg;
    const char *legacy; // what a PPD and older tools call it
};
const Paper paperSizes[] = {
    {QT_TRANSLATE_NOOP("Printers", "US Letter"), "na_letter_8.5x11in", "Letter"},
    {QT_TRANSLATE_NOOP("Printers", "US Legal"), "na_legal_8.5x14in", "Legal"},
    {QT_TRANSLATE_NOOP("Printers", "A4"), "iso_a4_210x297mm", "A4"},
    {QT_TRANSLATE_NOOP("Printers", "A5"), "iso_a5_148x210mm", "A5"},
    {QT_TRANSLATE_NOOP("Printers", "JIS B5"), "jis_b5_182x257mm", "B5"},
    {QT_TRANSLATE_NOOP("Printers", "Envelope #10"), "na_number-10_4.125x9.5in", "Env10"},
    {QT_TRANSLATE_NOOP("Printers", "Envelope DL"), "iso_dl_110x220mm", "EnvDL"},
    {QT_TRANSLATE_NOOP("Printers", "Tabloid"), "na_ledger_11x17in", "Tabloid"},
    {QT_TRANSLATE_NOOP("Printers", "A3"), "iso_a3_297x420mm", "A3"},
};

QString pwgOf(const QString &media)
{
    for (const Paper &each : paperSizes) {
        if (media.compare(QLatin1String(each.pwg), Qt::CaseInsensitive) == 0 || media.compare(QLatin1String(each.legacy), Qt::CaseInsensitive) == 0)
            return QLatin1String(each.pwg);
    }
    return media;
}

QString option(const cups_dest_t &dest, const char *name)
{
    return QString::fromUtf8(cupsGetOption(name, dest.num_options, dest.options));
}

QVariantList markersOf(const cups_dest_t &dest)
{
    const QString rawNames = option(dest, "marker-names");
    const QString rawLevels = option(dest, "marker-levels");
    if (rawNames.isEmpty() || rawLevels.isEmpty())
        return {};
    const QStringList names = rawNames.split(u',');
    const QStringList levels = rawLevels.split(u',');
    const QStringList colors = option(dest, "marker-colors").split(u',');
    const int n = std::min(names.size(), levels.size());
    QVariantList out;
    for (int i = 0; i < n; ++i) {
        bool ok = false;
        const int lvl = levels.at(i).trimmed().toInt(&ok);
        if (!ok || lvl < 0 || lvl > 100)
            continue;
        QString color = i < colors.size() ? colors.at(i).trimmed() : QString();
        if (!color.startsWith(u'#') || (color.size() != 7 && color.size() != 4))
            color = u"#8e8e93"_s;
        QString label = names.at(i).trimmed();
        if (label.size() >= 2 && label.startsWith(u'"') && label.endsWith(u'"'))
            label = label.mid(1, label.size() - 2).trimmed();
        if (label.isEmpty())
            label = u"Ink"_s;
        if (color == u"#8e8e93"_s) {
            const QString low = label.toLower();
            if (low.contains(u"black"_s) || low.contains(u"photo black"_s)) color = u"#2c2c2e"_s;
            else if (low.contains(u"cyan"_s)) color = u"#00a8e8"_s;
            else if (low.contains(u"magenta"_s)) color = u"#e5007d"_s;
            else if (low.contains(u"yellow"_s)) color = u"#ffd60a"_s;
        }
        out.append(QVariantMap{
            {u"name"_s, label},
            {u"color"_s, color},
            {u"level"_s, lvl},
        });
    }
    return out;
}

// Where a printer is, from its device address: a host name, or "" for a
// DNS-SD name (which says nothing a person can use) and local devices.
QString hostOf(const QString &uri)
{
    const QUrl url(uri);
    if (url.scheme() == u"dnssd" || url.host().isEmpty())
        return {};
    return url.host();
}

struct Snapshot {
    bool running = false;
    QVariantList printers;
    QString defaultPrinter;
    QString paper;
};

Snapshot snapshot()
{
    Snapshot result;
    http_t *http = httpConnect2(cupsServer(), ippPort(), nullptr, AF_UNSPEC, cupsEncryption(), 1, 2000, nullptr);
    result.running = http != nullptr;
    if (!http)
        return result;
    httpClose(http);

    cups_dest_t *dests = nullptr;
    const int count = cupsGetDests2(CUPS_HTTP_DEFAULT, &dests);
    QString media;
    QString firstMedia;
    for (int i = 0; dests && i < count; i++) {
        const cups_dest_t &dest = dests[i];
        if (dest.instance) // a saved set of options for a printer, not a printer
            continue;
        const QString name = QString::fromUtf8(dest.name);
        const uint type = option(dest, "printer-type").toUInt();
        const bool added = !(type & CUPS_PRINTER_DISCOVERED);
        const int state = option(dest, "printer-state").toInt();
        int jobs = 0;
        QVariantList activeJobs;
        if (added) {
            cups_job_t *list = nullptr;
            jobs = std::max(0, cupsGetJobs2(CUPS_HTTP_DEFAULT, &list, dest.name, 0, CUPS_WHICHJOBS_ACTIVE));
            for (int j = 0; j < jobs; ++j) {
                activeJobs.append(QVariantMap{
                    {u"id"_s, list[j].id},
                    {u"title"_s, list[j].title ? QString::fromUtf8(list[j].title) : QObject::tr("Untitled Document")},
                    {u"sizeKb"_s, list[j].size},
                });
            }
            cupsFreeJobs(jobs, list);
        }
        const QString title = option(dest, "printer-info");
        const bool shared = option(dest, "printer-is-shared").compare(u"true"_s, Qt::CaseInsensitive) == 0;
        QVariantMap printer{
            {u"name"_s, name},
            {u"title"_s, title.isEmpty() ? name : title},
            {u"model"_s, option(dest, "printer-make-and-model")},
            {u"location"_s, option(dest, "printer-location")},
            {u"address"_s, hostOf(option(dest, "device-uri"))},
            {u"webUrl"_s, ambrosia::printers::printerWebUrl(option(dest, "printer-more-info"), option(dest, "device-uri"))},
            {u"state"_s, !added ? u"nearby"_s : state == IPP_PSTATE_STOPPED ? u"stopped"_s : state == IPP_PSTATE_PROCESSING || jobs > 0 ? u"printing"_s : u"idle"_s},
            {u"jobs"_s, jobs},
            {u"activeJobs"_s, activeJobs},
            {u"markers"_s, markersOf(dest)},
            {u"shared"_s, shared},
            {u"isDefault"_s, dest.is_default != 0},
            {u"added"_s, added},
        };
        result.printers.append(printer);
        const QString own = option(dest, "media");
        if (dest.is_default) {
            result.defaultPrinter = name;
            media = own;
        }
        if (firstMedia.isEmpty())
            firstMedia = own;
    }
    if (count > 0 && dests)
        cupsFreeDests(count, dests);
    std::sort(result.printers.begin(), result.printers.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(u"title"_s).toString().localeAwareCompare(b.toMap().value(u"title"_s).toString()) < 0;
    });
    if (media.isEmpty())
        media = firstMedia;
    // Nothing chosen yet: what the region uses, as apps assume.
    if (media.isEmpty())
        media = QLocale().measurementSystem() == QLocale::MetricSystem ? u"iso_a4_210x297mm"_s : u"na_letter_8.5x11in"_s;
    result.paper = pwgOf(media);
    return result;
}

// Your printing defaults, ~/.cups/lpoptions: a line a printer, "Default name
// options…" for the default one and "Dest name options…" for the rest.
// Edited here and not through lpoptions, which saves nothing while CUPS has
// no queue of its own (cupsSetDests gives up when the server lists no
// printers), which is whenever every printer is one found on the network.
bool validPrinterName(const QString &name)
{
    if (name.isEmpty() || name.startsWith(u'-') || name.size() > 128)
        return false;
    for (const QChar c : name) {
        if (c.isSpace() || c == u'/' || c == u'\\' || c == QChar(0))
            return false;
    }
    return true;
}

bool validPaperKey(const QString &paper)
{
    if (paper.isEmpty() || paper.size() > 96)
        return false;
    for (const QChar c : paper) {
        if (!c.isLetterOrNumber() && c != u'_' && c != u'-' && c != u'.')
            return false;
    }
    return true;
}

void editOptions(const std::function<void(QList<QByteArrayList> &)> &edit)
{
    const QString path = QDir::homePath() + u"/.cups/lpoptions"_s;
    QList<QByteArrayList> lines;
    QFile file(path);
    if (QFileInfo(path).isFile() && file.open(QIODevice::ReadOnly)) {
        const QByteArrayList text = file.read(1 << 20).split('\n');
        for (const QByteArray &each : text) {
            QByteArrayList words = each.simplified().split(' ');
            if (words.size() >= 2 && (words.at(0) == "Default" || words.at(0) == "Dest"))
                lines.append(words);
        }
    }
    edit(lines);
    QDir().mkpath(QDir::homePath() + u"/.cups"_s);
    QSaveFile out(path);
    if (!out.open(QIODevice::WriteOnly))
        return;
    for (const QByteArrayList &line : std::as_const(lines)) {
        const QByteArray row = line.join(' ') + '\n';
        if (out.write(row) != row.size()) {
            out.cancelWriting();
            return;
        }
    }
    out.commit();
}
}

Printers::Printers(QObject *parent)
    : QObject(parent)
{
    read();
}

void Printers::read()
{
    if (m_reading) {
        m_again = true;
        return;
    }
    m_reading = true;
    QPointer<Printers> self(this);
    QThread *thread = QThread::create([self] {
        Snapshot result = snapshot();
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(app, [self, result] {
                if (!self)
                    return;
                self->m_reading = false;
                if (self->m_running != result.running || self->m_printers != result.printers || self->m_default != result.defaultPrinter
                    || self->m_paper != result.paper) {
                    self->m_running = result.running;
                    self->m_printers = result.printers;
                    self->m_default = result.defaultPrinter;
                    self->m_paper = result.paper;
                    Q_EMIT self->changed();
                }
                if (self->m_again) {
                    self->m_again = false;
                    self->read();
                }
            }, Qt::QueuedConnection);
        }
    });
    connect(thread, &QThread::finished, thread, &QObject::deleteLater);
    thread->start();
}

QVariantList Printers::papers() const
{
    QVariantList list;
    for (const Paper &each : paperSizes)
        list.append(QVariantMap{{u"text"_s, tr(each.name)}, {u"value"_s, QLatin1String(each.pwg)}});
    return list;
}

void Printers::clearError()
{
    if (!m_lastError.isEmpty()) {
        m_lastError.clear();
        Q_EMIT lastErrorChanged();
    }
}

// Runs one of CUPS's own tools, reports non-zero exit / FailedToStart to UI
// callers via actionError + lastError, then reads CUPS state again.
void Printers::run(const QString &program, const QStringList &arguments, const char *what)
{
    if (dryRun(what)) {
        clearError();
        read();
        return;
    }
    const QString whatStr = QString::fromLatin1(what);
    auto *process = new QProcess(this);
    connect(process, &QProcess::finished, this, [this, process, program, whatStr](int code, QProcess::ExitStatus status) {
        process->setReadChannel(QProcess::StandardError);
        const QString errOut = QString::fromLocal8Bit(process->read(8192));
        process->deleteLater();
        const QString msg = ambrosia::printers::formatPrinterCommandError(
            program, whatStr, code, status == QProcess::NormalExit, errOut);
        if (!msg.isEmpty()) {
            m_lastError = msg;
            Q_EMIT lastErrorChanged();
            Q_EMIT actionError(msg);
        } else {
            clearError();
        }
        read();
    });
    connect(process, &QProcess::errorOccurred, this, [this, process, program, whatStr](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart) {
            process->deleteLater();
            const QString msg = ambrosia::printers::formatPrinterCommandError(
                program, whatStr, -1, false, tr("Couldn't start %1.").arg(program));
            m_lastError = msg;
            Q_EMIT lastErrorChanged();
            Q_EMIT actionError(msg);
            read();
        }
    });
    process->start(program, arguments);
}

void Printers::setDefaultPrinter(const QString &name)
{
    if (name == m_default || (!name.isEmpty() && !validPrinterName(name)) || dryRun("set the default printer (~/.cups/lpoptions)"))
        return;
    // "" is none: every line a Dest.
    editOptions([&name](QList<QByteArrayList> &lines) {
        bool found = false;
        for (QByteArrayList &line : lines) {
            const bool it = !name.isEmpty() && line.at(1) == name.toUtf8();
            line[0] = it ? "Default" : "Dest";
            found = found || it;
        }
        if (!found && !name.isEmpty())
            lines.append({"Default", name.toUtf8()});
    });
    read();
}

void Printers::setPaper(const QString &paper)
{
    if (paper == m_paper || !validPaperKey(paper) || m_printers.isEmpty() || dryRun("set every printer's default paper size (~/.cups/lpoptions)"))
        return;
    QByteArrayList names;
    for (const QVariant &each : std::as_const(m_printers))
        names.append(each.toMap().value(u"name"_s).toString().toUtf8());
    editOptions([&names, &paper](QList<QByteArrayList> &lines) {
        for (const QByteArray &name : std::as_const(names)) {
            auto line = std::find_if(lines.begin(), lines.end(), [&name](const QByteArrayList &each) { return each.at(1) == name; });
            if (line == lines.end()) {
                lines.append({"Dest", name});
                line = lines.end() - 1;
            }
            line->removeIf([](const QByteArray &word) { return word.startsWith("media=") || word.startsWith("PageSize="); });
            line->append("media=" + paper.toUtf8());
        }
    });
    read();
}

QString Printers::queueName(const QString &title) const
{
    QString name;
    for (const QChar c : title.trimmed()) {
        if (c.isLetterOrNumber() || c == u'-' || c == u'.')
            name += c;
        else if (!name.endsWith(u'_'))
            name += u'_';
    }
    while (name.endsWith(u'_'))
        name.chop(1);
    while (name.startsWith(u'-') || name.startsWith(u'.') || name.startsWith(u'_'))
        name.remove(0, 1);
    return name.left(100);
}

void Printers::add(const QString &address, const QString &title, const QString &location)
{
    if (m_adding)
        return;
    const auto plan = ambrosia::printers::buildLpadminAddArgs(address, title, location);
    if (!plan.ok) {
        Q_EMIT addDone(false, plan.error);
        return;
    }
    QStringList existingNames;
    for (const QVariant &each : std::as_const(m_printers)) {
        const QVariantMap m = each.toMap();
        if (m.value(u"added"_s).toBool())
            existingNames.append(m.value(u"name"_s).toString());
    }
    const bool existedBefore = ambrosia::printers::hasExistingQueue(plan.queueName, existingNames);
    if (existedBefore) {
        Q_EMIT addDone(false, tr("A printer named “%1” already exists.").arg(plan.queueName));
        return;
    }
    if (dryRun(qPrintable(u"add the printer %1 at %2 (lpadmin)"_s.arg(plan.queueName, plan.uri)))) {
        Q_EMIT addDone(true, QString());
        return;
    }
    auto *process = new QProcess(this);
    m_addProc = process;
    m_addingQueueName = plan.queueName;
    m_addingExistedBefore = existedBefore;
    m_adding = true;
    Q_EMIT addingChanged();
    auto done = [this, process](bool ok, const QString &message) {
        if (m_addProc == process) {
            m_addProc.clear();
            m_addingQueueName.clear();
            m_addingExistedBefore = false;
        }
        process->deleteLater();
        if (!m_adding)
            return;
        m_adding = false;
        Q_EMIT addingChanged();
        Q_EMIT addDone(ok, message);
        read();
    };
    connect(process, &QProcess::finished, this, [process, done](int code, QProcess::ExitStatus status) {
        process->setReadChannel(QProcess::StandardError);
        QString message = QString::fromLocal8Bit(process->read(8192)).trimmed();
        if (message.startsWith(u"lpadmin: "))
            message.remove(0, 9);
        const bool ok = status == QProcess::NormalExit && code == 0;
        done(ok, ok ? QString() : message.isEmpty() ? tr("The printer couldn't be added.") : message);
    });
    connect(process, &QProcess::errorOccurred, this, [done](QProcess::ProcessError error) {
        if (error == QProcess::FailedToStart)
            done(false, tr("The printer couldn't be added."));
    });
    process->start(u"lpadmin"_s, plan.args);
}

void Printers::cancelAdd()
{
    const QString queueToClean = ambrosia::printers::shouldCleanupCancelledQueue(m_addingQueueName, m_addingExistedBefore)
        ? m_addingQueueName
        : QString();
    m_addingQueueName.clear();
    m_addingExistedBefore = false;

    if (m_addProc) {
        QPointer<QProcess> proc = m_addProc;
        m_addProc.clear();
        proc->disconnect(this);
        auto cleanupQueue = [this, queueToClean]() {
            if (!queueToClean.isEmpty() && validPrinterName(queueToClean) && !dryRun("remove cancelled printer queue (lpadmin)")) {
                run(u"lpadmin"_s, {u"-x"_s, queueToClean}, "remove cancelled printer queue (lpadmin)");
            } else {
                read();
            }
        };
        if (proc->state() != QProcess::NotRunning) {
            // Non-blocking cancel: terminate immediately, force-kill after 400ms
            // if still running, and clean up any half-made queue once it exits.
            connect(proc, &QProcess::finished, this, [proc, cleanupQueue](int, QProcess::ExitStatus) {
                if (proc)
                    proc->deleteLater();
                cleanupQueue();
            });
            proc->terminate();
            QTimer::singleShot(400, this, [proc] {
                if (proc && proc->state() != QProcess::NotRunning)
                    proc->kill();
            });
        } else {
            proc->deleteLater();
            cleanupQueue();
        }
    }
    if (m_adding) {
        m_adding = false;
        Q_EMIT addingChanged();
    }
}

void Printers::remove(const QString &name)
{
    const QString clean = name.trimmed();
    if (clean.isEmpty() || clean.startsWith(u'-') || dryRun("remove a printer (lpadmin)"))
        return;
    // Its saved defaults go with it.
    const QByteArray gone = clean.toUtf8();
    editOptions([&gone](QList<QByteArrayList> &lines) {
        lines.removeIf([&gone](const QByteArrayList &line) { return line.at(1) == gone || line.at(1).startsWith(gone + '/'); });
    });
    run(u"lpadmin"_s, {u"-x"_s, clean}, "remove a printer (lpadmin)");
}

void Printers::printTestPage(const QString &name)
{
    const QString clean = name.trimmed();
    if (!validPrinterName(clean))
        return;
    run(u"lp"_s, {u"-d"_s, clean, u"-t"_s, tr("Test Page"), u"/usr/share/cups/data/testprint"_s}, "print a test page (lp)");
}

void Printers::setPaused(const QString &name, bool paused)
{
    const QString clean = name.trimmed();
    if (!validPrinterName(clean))
        return;
    run(paused ? u"cupsdisable"_s : u"cupsenable"_s, {clean}, paused ? "pause printer (cupsdisable)" : "resume printer (cupsenable)");
}

void Printers::setShared(const QString &name, bool shared)
{
    const QString clean = name.trimmed();
    if (!validPrinterName(clean))
        return;
    run(u"lpadmin"_s, {u"-p"_s, clean, u"-o"_s, shared ? u"printer-is-shared=true"_s : u"printer-is-shared=false"_s}, "toggle printer sharing (lpadmin)");
}

void Printers::updatePrinterInfo(const QString &name, const QString &description, const QString &location)
{
    const QStringList args = ambrosia::printers::buildLpadminModifyArgs(name, description, location);
    if (args.isEmpty())
        return;
    run(u"lpadmin"_s, args, "update printer description and location (lpadmin)");
}

void Printers::cancelJob(const QString &name, int jobId)
{
    const QString clean = name.trimmed();
    if (!validPrinterName(clean) || jobId <= 0)
        return;
    run(u"cancel"_s, {u"%1-%2"_s.arg(clean).arg(jobId)}, "cancel print job (cancel)");
}

void Printers::cancelAllJobs(const QString &name)
{
    const QString clean = name.trimmed();
    if (!validPrinterName(clean))
        return;
    run(u"cancel"_s, {u"-a"_s, clean}, "cancel all print jobs (cancel -a)");
}
