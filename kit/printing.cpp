#include "printing.h"
#include "clock.h"

#include "shadow.h"

#if __has_include(<KWindowShadow>)
#include <KWindowShadow>
#endif

#include <QCoreApplication>
#include <QDate>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFont>
#include <QGuiApplication>
#include <QHash>
#include <QLocale>
#include <QMutex>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#if __has_include(<QPdfDocument>)
#include <QPdfDocument>
#define KIT_PRINTING_PDF 1
#endif
#include <QPdfWriter>
#include <QPointer>
#include <QProcess>
#include <QQmlEngine>
#include <QQuickImageProvider>
#include <QQuickWindow>
#include <QStandardPaths>
#include <QTemporaryDir>
#include <QThread>
#include <QUrlQuery>
#include <QUuid>

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cups/cups.h>
#include <sys/socket.h>

using namespace Qt::StringLiterals;

namespace
{
struct Paper {
    const char *name;
    const char *key; // PWG's name, which CUPS knows it by
    const char *note;
    int width, height; // hundredths of a millimetre
};
const Paper known[] = {
    {QT_TRANSLATE_NOOP("Ambrosia", "US Letter"), "na_letter_8.5x11in", QT_TRANSLATE_NOOP("Ambrosia", "8.50 by 11.00 inches"), 21590, 27940},
    {QT_TRANSLATE_NOOP("Ambrosia", "US Legal"), "na_legal_8.5x14in", QT_TRANSLATE_NOOP("Ambrosia", "8.50 by 14.00 inches"), 21590, 35560},
    {"A4", "iso_a4_210x297mm", QT_TRANSLATE_NOOP("Ambrosia", "210 by 297 mm"), 21000, 29700},
    {"A5", "iso_a5_148x210mm", QT_TRANSLATE_NOOP("Ambrosia", "148 by 210 mm"), 14800, 21000},
    {"A3", "iso_a3_297x420mm", QT_TRANSLATE_NOOP("Ambrosia", "297 by 420 mm"), 29700, 42000},
    {"JIS B5", "jis_b5_182x257mm", QT_TRANSLATE_NOOP("Ambrosia", "182 by 257 mm"), 18200, 25700},
    {QT_TRANSLATE_NOOP("Ambrosia", "Tabloid"), "na_ledger_11x17in", QT_TRANSLATE_NOOP("Ambrosia", "11.00 by 17.00 inches"), 27940, 43180},
    {QT_TRANSLATE_NOOP("Ambrosia", "Envelope #10"), "na_number-10_4.125x9.5in", QT_TRANSLATE_NOOP("Ambrosia", "4.12 by 9.50 inches"), 10477, 24130},
    {QT_TRANSLATE_NOOP("Ambrosia", "Envelope DL"), "iso_dl_110x220mm", QT_TRANSLATE_NOOP("Ambrosia", "110 by 220 mm"), 11000, 22000},
};

QVariantMap told(const Paper &paper)
{
    return {
        {u"key"_s, QLatin1String(paper.key)},
        {u"name"_s, QCoreApplication::translate("Ambrosia", paper.name)},
        {u"note"_s, QCoreApplication::translate("Ambrosia", paper.note)},
        {u"width"_s, paper.width * 72 / 2540.0},
        {u"height"_s, paper.height * 72 / 2540.0},
    };
}

// Is CUPS there to ask? (Its own calls wait half a minute on a server
// that isn't.)
bool answering()
{
    http_t *http = httpConnect2(cupsServer(), ippPort(), nullptr, AF_UNSPEC, cupsEncryption(), 1, 2000, nullptr);
    if (!http)
        return false;
    httpClose(http);
    return true;
}

// A printer by name with the connection to print through and what it can
// do. A printer found on the network and never added becomes a queue of
// CUPS's for the while, by the connecting.
struct Reached {
    cups_dest_t *dest = nullptr;
    http_t *http = nullptr;
    cups_dinfo_t *info = nullptr;

    explicit Reached(const QString &printer, int wait)
    {
        if (!answering())
            return;
        dest = cupsGetNamedDest(CUPS_HTTP_DEFAULT, printer.toUtf8().constData(), nullptr);
        if (!dest)
            return;
        char resource[256];
        http = cupsConnectDest(dest, CUPS_DEST_FLAGS_NONE, wait, nullptr, resource, sizeof(resource), nullptr, nullptr);
        if (http)
            info = cupsCopyDestInfo(http, dest);
    }
    ~Reached()
    {
        if (info)
            cupsFreeDestInfo(info);
        if (http)
            httpClose(http);
        if (dest)
            cupsFreeDests(1, dest);
    }
    Q_DISABLE_COPY(Reached)
};

// The PDFs being shown, and their pictures: a page on white at the size asked
// for, drawn off the main thread (as Preview's pages.cpp). Each QPdfDocument
// carries a mutex so concurrent async requests never race inside PDFium.
#ifdef KIT_PRINTING_PDF
struct ShownDoc {
    std::shared_ptr<QPdfDocument> doc;
    std::shared_ptr<QMutex> mutex;
};
QMutex s_lock;
QHash<QString, ShownDoc> s_shown;
#endif

class Printed : public QQuickImageProvider
{
public:
    Printed()
        : QQuickImageProvider(QQuickImageProvider::Image, QQmlImageProviderBase::ForceAsynchronousImageLoading)
    {
    }
    QImage requestImage(const QString &id, QSize *size, const QSize &requested) override
    {
#ifndef KIT_PRINTING_PDF
        Q_UNUSED(id);
        Q_UNUSED(size);
        Q_UNUSED(requested);
        return {};
#else
        const qsizetype slash = id.lastIndexOf(QLatin1Char('/'));
        if (slash <= 0)
            return {};
        ShownDoc entry;
        {
            QMutexLocker locker(&s_lock);
            entry = s_shown.value(id.left(slash));
        }
        bool okPage = false;
        const int page = id.mid(slash + 1).toInt(&okPage);
        if (!okPage || !entry.doc || !entry.mutex || page < 0)
            return {};
        QImage drawn;
        {
            QMutexLocker docLock(entry.mutex.get());
            if (page >= entry.doc->pageCount())
                return {};
            const QSizeF points = entry.doc->pagePointSize(page);
            if (!std::isfinite(points.width()) || !std::isfinite(points.height()) || points.width() <= 0 || points.height() <= 0)
                return {};
            QSize want = requested.boundedTo(QSize(2400, 2400));
            if (want.width() <= 0 && want.height() <= 0)
                want = points.toSize();
            else if (want.height() <= 0)
                want.setHeight(std::clamp(qRound(want.width() * points.height() / points.width()), 1, 2400));
            else if (want.width() <= 0)
                want.setWidth(std::clamp(qRound(want.height() * points.width() / points.height()), 1, 2400));
            want = QSize(std::clamp(want.width(), 1, 2400), std::clamp(want.height(), 1, 2400));
            drawn = entry.doc->render(page, want);
        }
        if (drawn.isNull())
            return {};
        // PDFium leaves what the page doesn't paint transparent.
        QImage paper(drawn.size(), QImage::Format_RGB32);
        if (paper.isNull())
            return {};
        paper.fill(Qt::white);
        QPainter painter(&paper);
        painter.drawImage(0, 0, drawn);
        painter.end();
        if (size)
            *size = paper.size();
        return paper;
#endif
    }
};

// Re-renders a PDF with custom percentage scaling and/or macOS-style page
// header (title + date) and footer ("Page X of N") burned into a temporary PDF.
bool composePrintPdf(const QString &sourcePath, const QString &outPath, const QString &title, int scalePercent, bool headerFooter)
{
#ifndef KIT_PRINTING_PDF
    Q_UNUSED(sourcePath);
    Q_UNUSED(outPath);
    Q_UNUSED(title);
    Q_UNUSED(scalePercent);
    Q_UNUSED(headerFooter);
    return false;
#else
    if (!QFileInfo(sourcePath).isFile())
        return false;
    QPdfDocument doc;
    if (doc.load(sourcePath) != QPdfDocument::Error::None || doc.pageCount() <= 0)
        return false;
    const int pages = doc.pageCount();
    const int dpi = 300;
    const double scale = std::clamp(scalePercent, 25, 400) / 100.0;
    const QString dateText = kitFormatShortDate(QDate::currentDate());

    QPdfWriter writer(outPath);
    writer.setResolution(dpi);
    writer.setTitle(title);
    writer.setPageMargins(QMarginsF(0, 0, 0, 0), QPageLayout::Point);
    const QSizeF firstPts = doc.pagePointSize(0);
    if (std::isfinite(firstPts.width()) && std::isfinite(firstPts.height()) && firstPts.width() > 0 && firstPts.height() > 0)
        writer.setPageSize(QPageSize(firstPts, QPageSize::Point));

    QPainter painter(&writer);
    if (!painter.isActive())
        return false;

    for (int i = 0; i < pages; ++i) {
        const QSizeF pts = doc.pagePointSize(i);
        if (i > 0) {
            if (std::isfinite(pts.width()) && std::isfinite(pts.height()) && pts.width() > 0 && pts.height() > 0)
                writer.setPageSize(QPageSize(pts, QPageSize::Point));
            if (!writer.newPage())
                return false;
        }
        const QRectF pageRect(0, 0, writer.width(), writer.height());
        const QSize renderPx(
            std::clamp(qRound(pageRect.width() * scale), 64, 4800),
            std::clamp(qRound(pageRect.height() * scale), 64, 4800));
        const QImage img = doc.render(i, renderPx);
        if (!img.isNull()) {
            const qreal w = pageRect.width() * scale;
            const qreal h = pageRect.height() * scale;
            const QRectF dst((pageRect.width() - w) / 2.0, (pageRect.height() - h) / 2.0, w, h);
            painter.save();
            painter.setClipRect(pageRect);
            painter.drawImage(dst, img);
            painter.restore();
        }
        if (headerFooter) {
            const qreal padX = 28.0 * dpi / 72.0;
            const qreal padY = 18.0 * dpi / 72.0;
            const qreal bandH = 20.0 * dpi / 72.0;
            QFont font(u"Sans Serif"_s);
            font.setPointSizeF(9.0);
            painter.setFont(font);
            painter.setPen(QColor(0x55, 0x55, 0x55));
            const QRectF headerRect(padX, padY, pageRect.width() - 2 * padX, bandH);
            const qreal dateW = painter.fontMetrics().horizontalAdvance(dateText);
            const int titleMaxPx = qMax(48, int(headerRect.width() - dateW - 16.0 * dpi / 72.0));
            const QString elidedTitle = painter.fontMetrics().elidedText(title, Qt::ElideRight, titleMaxPx);
            painter.drawText(headerRect, Qt::AlignLeft | Qt::AlignVCenter, elidedTitle);
            painter.drawText(headerRect, Qt::AlignRight | Qt::AlignVCenter, dateText);
            const QRectF footerRect(padX, pageRect.height() - padY - bandH, pageRect.width() - 2 * padX, bandH);
            painter.drawText(footerRect, Qt::AlignHCenter | Qt::AlignVCenter,
                QCoreApplication::translate("Ambrosia", "Page %1 of %2").arg(i + 1).arg(pages));
        }
    }
    painter.end();
    return QFileInfo::exists(outPath) && QFileInfo(outPath).size() > 0;
#endif
}
}

Cups::Cups(QObject *parent)
    : QObject(parent)
{
}

Cups::~Cups()
{
#ifdef KIT_PRINTING_PDF
    QMutexLocker locker(&s_lock);
    s_shown.clear();
#endif
}

Cups *Cups::create(QQmlEngine *engine, QJSEngine *)
{
    if (engine)
        engine->addImageProvider(u"printing"_s, new Printed);
    return new Cups;
}

void Cups::look()
{
    if (m_looking)
        return;
    m_looking = true;
    QPointer<Cups> self(this);
    QThread *thread = QThread::create([self] {
        QVariantList found;
        if (answering()) {
            cups_dest_t *dests = nullptr;
            const int count = cupsGetDests2(CUPS_HTTP_DEFAULT, &dests);
            for (int i = 0; dests && i < count; i++) {
                const cups_dest_t &dest = dests[i];
                if (dest.instance) // a saved set of options, not a printer
                    continue;
                const QString name = QString::fromUtf8(dest.name);
                const QString title = QString::fromUtf8(cupsGetOption("printer-info", dest.num_options, dest.options));
                QVariantList markers;
                const char *mNamesRaw = cupsGetOption("marker-names", dest.num_options, dest.options);
                const char *mLevelsRaw = cupsGetOption("marker-levels", dest.num_options, dest.options);
                const char *mColorsRaw = cupsGetOption("marker-colors", dest.num_options, dest.options);
                if (mNamesRaw && mLevelsRaw) {
                    const QStringList names = QString::fromUtf8(mNamesRaw).split(QLatin1Char(','));
                    const QStringList levels = QString::fromUtf8(mLevelsRaw).split(QLatin1Char(','));
                    const QStringList colors = mColorsRaw ? QString::fromUtf8(mColorsRaw).split(QLatin1Char(',')) : QStringList{};
                    const qsizetype n = qMin(names.size(), levels.size());
                    for (qsizetype k = 0; k < n && markers.size() < 6; ++k) {
                        bool ok = false;
                        const int pct = levels.at(k).trimmed().toInt(&ok);
                        if (!ok || pct < 0 || pct > 100)
                            continue;
                        QString col = (k < colors.size()) ? colors.at(k).trimmed() : QString();
                        if (col.isEmpty() || col.compare(QLatin1String("none"), Qt::CaseInsensitive) == 0)
                            col = QStringLiteral("#636366");
                        QString label = names.at(k).trimmed();
                        if (label.isEmpty())
                            label = QCoreApplication::translate("Ambrosia", "Supply %1").arg(k + 1);
                        markers.append(QVariantMap{
                            {u"name"_s, label},
                            {u"level"_s, pct},
                            {u"color"_s, col},
                        });
                    }
                }
                found.append(QVariantMap{
                    {u"name"_s, name},
                    {u"title"_s, title.isEmpty() ? name : title},
                    {u"isDefault"_s, dest.is_default != 0},
                    {u"markers"_s, markers},
                });
            }
            if (dests && count > 0)
                cupsFreeDests(count, dests);
            std::sort(found.begin(), found.end(), [](const QVariant &a, const QVariant &b) {
                return a.toMap().value(u"title"_s).toString().localeAwareCompare(b.toMap().value(u"title"_s).toString()) < 0;
            });
        }
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(app, [self, found] {
                if (!self)
                    return;
                self->m_looking = false;
                self->m_looked = true;
                self->m_printers = found;
                Q_EMIT self->changed();
            }, Qt::QueuedConnection);
        }
    });
    connect(thread, &QThread::finished, thread, &QObject::deleteLater);
    thread->start();
}

QVariantList Cups::papers() const
{
    QVariantList all;
    for (const Paper &paper : known)
        all.append(::told(paper));
    return all;
}

QString Cups::usual() const
{
    return QLocale().measurementSystem() == QLocale::MetricSystem ? u"iso_a4_210x297mm"_s : u"na_letter_8.5x11in"_s;
}

void Cups::ask(const QString &printer)
{
    const QString fallback = usual();
    QPointer<Cups> self(this);
    QThread *thread = QThread::create([self, printer, fallback] {
        QVariantList takes;
        QString unlessTold;
        QVariantMap can{{u"duplex"_s, false}, {u"color"_s, false}, {u"colorOn"_s, true}};
        {
            const Reached reached(printer, 5000);
            if (reached.info) {
                const auto supports = [&reached](const char *option, const char *value) {
                    return cupsCheckDestSupported(reached.http, reached.dest, reached.info, option, value) != 0;
                };
                can[u"duplex"_s] = supports(CUPS_SIDES, CUPS_SIDES_TWO_SIDED_PORTRAIT);
                // A choice only where it prints both ways.
                can[u"color"_s] = supports(CUPS_PRINT_COLOR_MODE, CUPS_PRINT_COLOR_MODE_COLOR)
                    && supports(CUPS_PRINT_COLOR_MODE, CUPS_PRINT_COLOR_MODE_MONOCHROME);
                if (ipp_attribute_t *mode = cupsFindDestDefault(reached.http, reached.dest, reached.info, CUPS_PRINT_COLOR_MODE)) {
                    const char *said = ippGetString(mode, 0, nullptr);
                    can[u"colorOn"_s] = !said || qstrcmp(said, CUPS_PRINT_COLOR_MODE_MONOCHROME) != 0;
                }
                QStringList keys;
                const int count = cupsGetDestMediaCount(reached.http, reached.dest, reached.info, CUPS_MEDIA_FLAGS_DEFAULT);
                cups_size_t size;
                for (int i = 0; i < count; i++) {
                    if (cupsGetDestMediaByIndex(reached.http, reached.dest, reached.info, i, CUPS_MEDIA_FLAGS_DEFAULT, &size))
                        keys.append(QString::fromUtf8(size.media).toLower());
                }
                for (const Paper &paper : known) {
                    if (keys.contains(QLatin1String(paper.key)))
                        takes.append(::told(paper));
                }
                if (cupsGetDestMediaDefault(reached.http, reached.dest, reached.info, CUPS_MEDIA_FLAGS_DEFAULT, &size))
                    unlessTold = QString::fromUtf8(size.media).toLower();
            }
        }
        // A printer that says nothing we know takes what we name.
        if (takes.isEmpty()) {
            for (const Paper &paper : known)
                takes.append(::told(paper));
        }
        const bool among = std::any_of(takes.cbegin(), takes.cend(), [&](const QVariant &each) {
            return each.toMap().value(u"key"_s).toString() == unlessTold;
        });
        if (!among) {
            const bool has = std::any_of(takes.cbegin(), takes.cend(), [&](const QVariant &each) {
                return each.toMap().value(u"key"_s).toString() == fallback;
            });
            unlessTold = has ? fallback : takes.constFirst().toMap().value(u"key"_s).toString();
        }
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(app, [self, printer, takes, unlessTold, can] {
                if (self)
                    Q_EMIT self->told(printer, takes, unlessTold, can);
            }, Qt::QueuedConnection);
        }
    });
    connect(thread, &QThread::finished, thread, &QObject::deleteLater);
    thread->start();
}

static QString privatePrintTempBase()
{
    const QString runtime = QStandardPaths::writableLocation(QStandardPaths::RuntimeLocation);
    return runtime.isEmpty() ? QDir::tempPath() : runtime;
}

QString Cups::folder()
{
    if (!m_folder)
        m_folder = std::make_unique<QTemporaryDir>(privatePrintTempBase() + u"/ambrosia-print-XXXXXX"_s);
    return m_folder->isValid() ? m_folder->path() : QString();
}

QUrl Cups::scratch()
{
    const QString dir = folder();
    if (dir.isEmpty())
        return {};
    return QUrl::fromLocalFile(dir + u'/' + QString::number(++m_files) + u".pdf"_s);
}

void Cups::discard(const QUrl &file)
{
    // Only what `scratch` gave.
    if (m_folder && file.isLocalFile() && file.toLocalFile().startsWith(m_folder->path() + u'/'))
        QFile::remove(file.toLocalFile());
}

QVariantMap Cups::open(const QUrl &file)
{
    QVariantList pages;
    const QString id = QString::number(++m_opened);
#ifdef KIT_PRINTING_PDF
    auto document = std::make_shared<QPdfDocument>();
    const QString local = file.toLocalFile();
    if (QFileInfo(local).isFile() && document->load(local) == QPdfDocument::Error::None) {
        const int count = std::min(document->pageCount(), 100000);
        for (int page = 0; page < count; page++) {
            const QSizeF size = document->pagePointSize(page);
            if (std::isfinite(size.width()) && std::isfinite(size.height()) && size.width() > 0 && size.height() > 0)
                pages.append(QVariantMap{{u"width"_s, size.width()}, {u"height"_s, size.height()}});
            else
                pages.append(QVariantMap{{u"width"_s, 612.0}, {u"height"_s, 792.0}});
        }
    }
    {
        QMutexLocker locker(&s_lock);
        s_shown.insert(id, ShownDoc{document, std::make_shared<QMutex>()});
    }
#else
    Q_UNUSED(file);
#endif
    return {{u"id"_s, id}, {u"pages"_s, pages}};
}

void Cups::close(const QString &id)
{
#ifdef KIT_PRINTING_PDF
    QMutexLocker locker(&s_lock);
    s_shown.remove(id);
#else
    Q_UNUSED(id);
#endif
}

void Cups::send(const QString &printer, const QUrl &file, const QString &title, const QVariantMap &options)
{
    const QString path = file.toLocalFile();
    QPointer<Cups> self(this);
    QThread *thread = QThread::create([self, printer, path, title, options] {
        const auto said = [self](bool ok, const QString &why) {
            if (QCoreApplication *app = QCoreApplication::instance()) {
                QMetaObject::invokeMethod(app, [self, ok, why] {
                    if (self)
                        Q_EMIT self->sent(ok, why);
                }, Qt::QueuedConnection);
            }
        };
        const int scalePercent = std::clamp(options.value(u"scale"_s, 100).toInt(), 25, 400);
        const bool headerFooter = options.value(u"headerFooter"_s, false).toBool();
        QString sendPath = path;
        std::unique_ptr<QTemporaryDir> composedDir;
        if (scalePercent != 100 || headerFooter) {
            composedDir = std::make_unique<QTemporaryDir>(privatePrintTempBase() + u"/ambrosia-print-send-XXXXXX"_s);
            if (composedDir->isValid()) {
                const QString composedTmp = composedDir->filePath(u"print.pdf"_s);
                if (composePrintPdf(path, composedTmp, title, scalePercent, headerFooter))
                    sendPath = composedTmp;
            }
        }

        QFile pdf(sendPath);
        if (!QFileInfo(sendPath).isFile() || !pdf.open(QIODevice::ReadOnly)) {
            said(false, QCoreApplication::translate("Ambrosia", "The document could not be read."));
            return;
        }
        int count = 0;
        cups_option_t *list = nullptr;
        const int copies = std::clamp(options.value(u"copies"_s, 1).toInt(), 1, 999);
        count = cupsAddOption(CUPS_COPIES, QByteArray::number(copies).constData(), count, &list);
        if (copies > 1)
            count = cupsAddOption("multiple-document-handling", "separate-documents-collated-copies", count, &list);
        const QString pageRanges = options.value(u"pageRanges"_s).toString().trimmed();
        bool validRanges = !pageRanges.isEmpty();
        for (const QChar ch : pageRanges) {
            if (!ch.isDigit() && ch != QLatin1Char(',') && ch != QLatin1Char('-')) {
                validRanges = false;
                break;
            }
        }
        if (validRanges) {
            count = cupsAddOption("page-ranges", pageRanges.toLatin1().constData(), count, &list);
        } else {
            const int from = options.value(u"from"_s).toInt(), to = options.value(u"to"_s).toInt();
            if (from >= 1 && to >= from)
                count = cupsAddOption("page-ranges", (QByteArray::number(from) + '-' + QByteArray::number(to)).constData(), count, &list);
        }
        const int numberUp = options.value(u"numberUp"_s, 1).toInt();
        if (numberUp == 2 || numberUp == 4 || numberUp == 6 || numberUp == 9 || numberUp == 16)
            count = cupsAddOption("number-up", QByteArray::number(numberUp).constData(), count, &list);
        const QByteArray paper = options.value(u"paper"_s).toString().trimmed().toUtf8();
        const bool safePaper = !paper.isEmpty() && paper.size() <= 96
            && std::all_of(paper.cbegin(), paper.cend(), [](char c) {
                   return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')
                       || c == '_' || c == '-' || c == '.';
               });
        if (safePaper)
            count = cupsAddOption(CUPS_MEDIA, paper.constData(), count, &list);
        if (options.value(u"landscape"_s).toBool())
            count = cupsAddOption(CUPS_ORIENTATION, CUPS_ORIENTATION_LANDSCAPE, count, &list);
        if (options.value(u"fit"_s).toBool() && scalePercent == 100)
            count = cupsAddOption("fit-to-page", "true", count, &list);
        const QByteArray sides = options.value(u"sides"_s).toString().toUtf8();
        if (sides == CUPS_SIDES_ONE_SIDED || sides == CUPS_SIDES_TWO_SIDED_PORTRAIT || sides == CUPS_SIDES_TWO_SIDED_LANDSCAPE)
            count = cupsAddOption(CUPS_SIDES, sides.constData(), count, &list);
        if (options.contains(u"color"_s))
            count = cupsAddOption(CUPS_PRINT_COLOR_MODE,
                options.value(u"color"_s).toBool() ? CUPS_PRINT_COLOR_MODE_COLOR : CUPS_PRINT_COLOR_MODE_MONOCHROME, count, &list);

        const QByteArray name = title.toUtf8();
        bool ok = false;
        QString why;
        {
            const Reached reached(printer, 30000);
            if (reached.info) {
                int job = 0;
                if (cupsCreateDestJob(reached.http, reached.dest, reached.info, &job, name.constData(), count, list) <= IPP_STATUS_OK_EVENTS_COMPLETE
                    && cupsStartDestDocument(reached.http, reached.dest, reached.info, job, name.constData(), CUPS_FORMAT_PDF, count, list, 1) == HTTP_STATUS_CONTINUE) {
                    ok = true;
                    char buffer[65536];
                    for (qint64 got; (got = pdf.read(buffer, sizeof(buffer))) > 0;) {
                        if (cupsWriteRequestData(reached.http, buffer, size_t(got)) != HTTP_STATUS_CONTINUE) {
                            ok = false;
                            break;
                        }
                    }
                    if (cupsFinishDestDocument(reached.http, reached.dest, reached.info) > IPP_STATUS_OK_EVENTS_COMPLETE)
                        ok = false;
                    if (!ok) {
                        why = QString::fromUtf8(cupsLastErrorString());
                        cupsCancelDestJob(reached.http, reached.dest, job);
                    }
                } else {
                    why = QString::fromUtf8(cupsLastErrorString());
                }
            } else if (reached.dest) {
                // A printer that won't say what it can do is still handed
                // the file, the plain way.
                ok = cupsPrintFile2(CUPS_HTTP_DEFAULT, reached.dest->name, sendPath.toUtf8().constData(), name.constData(), count, list) != 0;
                if (!ok)
                    why = QString::fromUtf8(cupsLastErrorString());
            } else {
                why = QCoreApplication::translate("Ambrosia", "The printer could not be reached.");
            }
        }
        cupsFreeOptions(count, list);
        said(ok, why);
    });
    connect(thread, &QThread::finished, thread, &QObject::deleteLater);
    thread->start();
}

static QString safePdfTitle(const QString &raw)
{
    QString name = raw.trimmed();
    name.replace(u'/', u'-');
    name.replace(u'\\', u'-');
    name.remove(QChar(0));
    if (name.isEmpty() || name == u"."_s || name == u".."_s)
        name = u"Untitled"_s;
    return name;
}

void Cups::preview(const QUrl &file, const QString &title, const QVariantMap &options)
{
    // Under the document's name, in a folder of its own: Preview's title
    // is the file's.
    const QString dir = folder();
    if (dir.isEmpty() || !file.isLocalFile() || !QFileInfo(file.toLocalFile()).isFile())
        return;
    QString name = safePdfTitle(title);
    if (name.endsWith(u".pdf"_s, Qt::CaseInsensitive))
        name.chop(4);
    if (name.isEmpty())
        name = u"Untitled"_s;
    const QString within = dir + u"/preview-"_s + QString::number(++m_files);
    if (!QDir().mkpath(within))
        return;
    const QString copy = within + u'/' + name + u".pdf"_s;
    const int scalePercent = std::clamp(options.value(u"scale"_s, 100).toInt(), 25, 400);
    const bool headerFooter = options.value(u"headerFooter"_s, false).toBool();
    const QString srcPath = file.toLocalFile();
    if (!QFileInfo(srcPath).isFile())
        return;
    const bool ok = (scalePercent != 100 || headerFooter)
        ? composePrintPdf(srcPath, copy, title, scalePercent, headerFooter)
        : QFile::copy(srcPath, copy);
    if (ok)
        QProcess::startDetached(u"ambrosia-preview"_s, {u"--"_s, copy});
}

QUrl Cups::defaultPdfFolder() const
{
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    return QUrl::fromLocalFile(docs.isEmpty() ? QDir::homePath() + u"/Documents"_s : docs);
}

QUrl Cups::defaultPdfTarget(const QString &title) const
{
    QString name = safePdfTitle(title);
    if (!name.endsWith(u".pdf"_s, Qt::CaseInsensitive))
        name += u".pdf"_s;
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    const QDir dir(docs.isEmpty() ? QDir::homePath() + u"/Documents"_s : docs);
    return QUrl::fromLocalFile(dir.filePath(name));
}

bool Cups::savePdf(const QUrl &file, const QUrl &target, const QString &title, const QVariantMap &options)
{
    const QString src = file.toLocalFile();
    QString dest = target.toLocalFile();
    if (src.isEmpty() || dest.isEmpty() || !QFileInfo(src).isFile())
        return false;
    if (!dest.endsWith(u".pdf"_s, Qt::CaseInsensitive))
        dest += u".pdf"_s;
    const QFileInfo destInfo(dest);
    if (destInfo.exists() && (!destInfo.isFile() || destInfo.isSymLink()))
        return false;
    if (!destInfo.dir().mkpath(u"."_s))
        return false;
    const int scalePercent = std::clamp(options.value(u"scale"_s, 100).toInt(), 25, 400);
    const bool headerFooter = options.value(u"headerFooter"_s, false).toBool();
    const QString srcCanon = QFileInfo(src).canonicalFilePath();
    const bool sameFile = destInfo.exists() && !srcCanon.isEmpty() && destInfo.canonicalFilePath() == srcCanon;
    bool ok = false;
    const QString tmp = dest + u".ambrosia-tmp-"_s + QUuid::createUuid().toString(QUuid::Id128);
    if (scalePercent != 100 || headerFooter) {
        QFile::remove(tmp);
        ok = composePrintPdf(src, tmp, title, scalePercent, headerFooter) && QFileInfo(tmp).size() > 0;
        if (ok) {
            if (destInfo.exists())
                QFile::setPermissions(tmp, destInfo.permissions());
            ok = std::rename(QFile::encodeName(tmp).constData(), QFile::encodeName(dest).constData()) == 0;
            if (!ok)
                QFile::remove(tmp);
        } else {
            QFile::remove(tmp);
        }
    } else if (sameFile) {
        ok = true;
    } else {
        QFile::remove(tmp);
        ok = QFile::copy(src, tmp) && QFileInfo(tmp).size() > 0;
        if (ok) {
            QFile::setPermissions(tmp, destInfo.exists()
                ? destInfo.permissions()
                : (QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ReadGroup | QFileDevice::ReadOther));
            ok = std::rename(QFile::encodeName(tmp).constData(), QFile::encodeName(dest).constData()) == 0;
        }
        if (!ok)
            QFile::remove(tmp);
    }
    if (ok)
        QProcess::startDetached(u"/usr/lib/ambrosia/sound"_s, {u"complete"_s});
    return ok;
}

bool Cups::savePdfToDesktop(const QUrl &file, const QString &title, const QVariantMap &options)
{
    QString name = safePdfTitle(title);
    if (name.endsWith(u".pdf"_s, Qt::CaseInsensitive))
        name.chop(4);
    const QString desktop = QStandardPaths::writableLocation(QStandardPaths::DesktopLocation);
    QDir dir(desktop.isEmpty() ? QDir::homePath() + u"/Desktop"_s : desktop);
    if (!dir.mkpath(u"."_s))
        return false;
    QString dest = dir.filePath(name + u".pdf"_s);
    for (int n = 2; QFileInfo::exists(dest) && n < 10000; ++n)
        dest = dir.filePath(QStringLiteral("%1 %2.pdf").arg(name).arg(n));
    if (QFileInfo::exists(dest))
        return false;
    return savePdf(file, QUrl::fromLocalFile(dest), title, options);
}

bool Cups::saveWebReceipt(const QUrl &file, const QString &title, const QVariantMap &options)
{
    QString name = safePdfTitle(title);
    if (name.endsWith(u".pdf"_s, Qt::CaseInsensitive))
        name.chop(4);
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    const QString receipts = (docs.isEmpty() ? QDir::homePath() + u"/Documents"_s : docs) + u"/Web Receipts"_s;
    QDir dir(receipts);
    if (!dir.mkpath(u"."_s))
        return false;
    QString dest = dir.filePath(name + u".pdf"_s);
    for (int n = 2; QFileInfo::exists(dest) && n < 10000; ++n)
        dest = dir.filePath(QStringLiteral("%1 %2.pdf").arg(name).arg(n));
    if (QFileInfo::exists(dest))
        return false;
    return savePdf(file, QUrl::fromLocalFile(dest), title, options);
}

void Cups::mailPdf(const QUrl &file, const QString &title, const QVariantMap &options)
{
    const QString dir = folder();
    if (dir.isEmpty() || !file.isLocalFile() || !QFileInfo(file.toLocalFile()).isFile())
        return;
    QString name = safePdfTitle(title);
    if (name.endsWith(u".pdf"_s, Qt::CaseInsensitive))
        name.chop(4);
    if (name.isEmpty())
        name = u"Untitled"_s;
    if (name.startsWith(u'-'))
        name.prepend(u'_');
    const QString within = dir + u"/mail-"_s + QString::number(++m_files);
    if (!QDir().mkpath(within))
        return;
    const QString copy = within + u'/' + name + u".pdf"_s;
    const int scalePercent = std::clamp(options.value(u"scale"_s, 100).toInt(), 25, 400);
    const bool headerFooter = options.value(u"headerFooter"_s, false).toBool();
    const QString srcPath = file.toLocalFile();
    if (!QFileInfo(srcPath).isFile())
        return;
    const bool ok = (scalePercent != 100 || headerFooter)
        ? composePrintPdf(srcPath, copy, title, scalePercent, headerFooter)
        : QFile::copy(srcPath, copy);
    if (!ok)
        return;
    QUrl mailto(u"mailto:"_s);
    QUrlQuery mq;
    mq.addQueryItem(u"subject"_s, name);
    mailto.setQuery(mq);
    if (!QStandardPaths::findExecutable(u"ambrosia-mail"_s).isEmpty()) {
        QProcess::startDetached(u"ambrosia-mail"_s, {u"--attach"_s, copy, u"--"_s, mailto.toString()});
    } else {
        QProcess::startDetached(u"xdg-email"_s, {u"--subject"_s, name, u"--attach"_s, copy});
    }
}

void Cups::settings()
{
    QProcess::startDetached(u"ambrosia-settings"_s, {u"--pane"_s, u"printers"_s});
}

void Cups::shade(QQuickWindow *window, int radius)
{
#if __has_include(<KWindowShadow>)
    if (!window || QGuiApplication::platformName() == QLatin1String("offscreen"))
        return;
    KWindowShadow *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("Print panel: KWin took no shadow for the window");
#else
    Q_UNUSED(window);
    Q_UNUSED(radius);
#endif
}
