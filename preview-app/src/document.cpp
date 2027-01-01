#include "document.h"
#include "info.h"
#include "pages.h"
#include "pdfperms.h"

#include <QCoreApplication>
#include <QElapsedTimer>
#include <QFile>
#include <QFileInfo>
#include <QLocale>
#include <QMutexLocker>
#include <QPdfBookmarkModel>
#include <QPdfDocument>
#include <QPdfLink>
#include <QPdfLinkModel>
#include <QPdfSearchModel>
#include <QPdfSelection>
#include <QPolygonF>
#include <QRegularExpression>

#include <cmath>
#include <functional>

namespace
{
int s_next = 1;
}

Document::Document(QObject *parent)
    : QObject(parent)
    , m_id(QString::number(s_next++))
    , m_lock(std::make_shared<QRecursiveMutex>())
    // A page still being drawn on the image thread may hold the last
    // reference: the document is deleted on its own thread either way.
    , m_document(new QPdfDocument, [](QPdfDocument *document) { document->deleteLater(); })
    , m_search(new QPdfSearchModel(this))
{
    m_search->setDocument(m_document.get());
    Pages::add(m_id, m_document, m_lock);
    m_searchTimer.setInterval(0);
    connect(&m_searchTimer, &QTimer::timeout, this, &Document::searchMore);
}

Document::~Document()
{
    Pages::remove(m_id);
}

int Document::pageCount() const
{
    QMutexLocker locker(m_lock.get());
    return m_locked || m_failed ? 0 : m_document->pageCount();
}

void Document::setSource(const QUrl &source)
{
    if (source == m_source)
        return;
    m_source = source;
    m_wasUnlocked = false;
    {
        QMutexLocker locker(m_lock.get());
        m_document->setPassword(QString());
    }
    Q_EMIT sourceChanged();
    load();
}

bool Document::unlock(const QString &password)
{
    {
        QMutexLocker locker(m_lock.get());
        m_document->setPassword(password);
    }
    load();
    if (!m_locked && !m_failed)
        m_wasUnlocked = true;
    return !m_locked && !m_failed;
}

void Document::load()
{
    m_pageSizes.clear();
    m_outline.clear();
    m_lines.clear();
    m_links.clear();
    m_locked = false;
    m_failed = false;
    setFind(QString());
    {
        QMutexLocker locker(m_lock.get());
        if (m_source.isEmpty()) {
            m_document->close();
        } else {
            const QFileInfo fi(m_source.toLocalFile());
            constexpr qint64 kMaxPdfBytes = 256ll << 20;
            if (!fi.isFile() || fi.size() == 0 || fi.size() > kMaxPdfBytes) {
                m_document->close();
                m_failed = true;
            } else {
            const QPdfDocument::Error error = m_document->load(m_source.toLocalFile());
            m_locked = error == QPdfDocument::Error::IncorrectPassword;
            m_failed = error != QPdfDocument::Error::None && !m_locked;
            if (!m_locked && !m_failed) {
                const int pages = m_document->pageCount();
                if (pages > 0 && pages <= 100000)
                    m_pageSizes.reserve(pages);
                for (int page = 0; page < pages && page < 100000; ++page)
                    m_pageSizes.append(m_document->pagePointSize(page));

                QPdfBookmarkModel bookmarks;
                bookmarks.setDocument(m_document.get());
                const std::function<void(const QModelIndex &, int)> walk = [&](const QModelIndex &parent, int depth) {
                    if (depth > 32 || m_outline.size() >= 10000)
                        return;
                    for (int row = 0; row < bookmarks.rowCount(parent); ++row) {
                        if (m_outline.size() >= 10000)
                            return;
                        const QModelIndex index = bookmarks.index(row, 0, parent);
                        m_outline.append(QVariantMap{
                            {QStringLiteral("title"), bookmarks.data(index, int(QPdfBookmarkModel::Role::Title))},
                            {QStringLiteral("page"), bookmarks.data(index, int(QPdfBookmarkModel::Role::Page))},
                            {QStringLiteral("level"), bookmarks.data(index, int(QPdfBookmarkModel::Role::Level))},
                            {QStringLiteral("y"), bookmarks.data(index, int(QPdfBookmarkModel::Role::Location)).toPointF().y()},
                        });
                        walk(index, depth + 1);
                    }
                };
                walk({}, 0);
            }
            }
        }
    }
    Q_EMIT loaded();
}

QVariantList Document::info(int page) const
{
    QMutexLocker locker(m_lock.get());
    const QString path = m_source.toLocalFile();
    const auto row = [](const char *label, const QString &value) {
        return QVariant(QVariantList{QCoreApplication::translate("Ambrosia", label), value.isEmpty() ? QStringLiteral("-") : value});
    };
    const bool open = !m_locked && !m_failed && m_document->pageCount() > 0;
    const auto said = [&](QPdfDocument::MetaDataField field) {
        const QVariant value = open ? m_document->metaData(field) : QVariant();
        return value.typeId() == QMetaType::QDateTime ? Info::date(value.toDateTime()) : value.toString();
    };
    // "%PDF-1.7" opens the file.
    QString version;
    QFile file(path);
    if (QFileInfo(path).isFile() && file.open(QIODevice::ReadOnly)) {
        const QByteArray start = file.read(1024);
        const int at = start.indexOf("%PDF-");
        if (at >= 0)
            version = QString::fromLatin1(start.mid(at + 5, 3)).trimmed();
    }
    // A page's size in the units the place measures paper by.
    QString size;
    if (open && page >= 0 && page < m_document->pageCount()) {
        const QSizeF points = m_document->pagePointSize(page);
        if (std::isfinite(points.width()) && std::isfinite(points.height())
            && points.width() > 0 && points.height() > 0
            && points.width() <= 1e6 && points.height() <= 1e6) {
            const QLocale locale;
            const bool inches = locale.measurementSystem() != QLocale::MetricSystem;
            const auto side = [&](qreal value) {
                QString text = locale.toString(inches ? value / 72 : value / 72 * 2.54, 'f', 2);
                while (text.contains(locale.decimalPoint()) && (text.endsWith(QLatin1Char('0')) || text.endsWith(locale.decimalPoint())))
                    text.chop(1);
                return text;
            };
            size = QStringLiteral("%1 × %2 %3").arg(
                side(points.width()),
                side(points.height()),
                inches ? QCoreApplication::translate("Ambrosia", "inches") : QCoreApplication::translate("Ambrosia", "cm"));
        }
    }
    QVariantList rows = Info::file(path);
    rows.append(QVariant(QVariantList()));
    rows.append(row(QT_TRANSLATE_NOOP("Ambrosia", "PDF version:"), version));
    rows.append(row(QT_TRANSLATE_NOOP("Ambrosia", "Page count:"), open ? QLocale().toString(m_document->pageCount()) : QString()));
    rows.append(row(QT_TRANSLATE_NOOP("Ambrosia", "Page size:"), size));
    rows.append(QVariant(QVariantList()));
    rows.append(row(QT_TRANSLATE_NOOP("Ambrosia", "Title:"), said(QPdfDocument::MetaDataField::Title)));
    rows.append(row(QT_TRANSLATE_NOOP("Ambrosia", "Author:"), said(QPdfDocument::MetaDataField::Author)));
    rows.append(row(QT_TRANSLATE_NOOP("Ambrosia", "Subject:"), said(QPdfDocument::MetaDataField::Subject)));
    rows.append(row(QT_TRANSLATE_NOOP("Ambrosia", "PDF Producer:"), said(QPdfDocument::MetaDataField::Producer)));
    rows.append(row(QT_TRANSLATE_NOOP("Ambrosia", "Content creator:"), said(QPdfDocument::MetaDataField::Creator)));
    rows.append(row(QT_TRANSLATE_NOOP("Ambrosia", "Creation date:"), said(QPdfDocument::MetaDataField::CreationDate)));
    rows.append(row(QT_TRANSLATE_NOOP("Ambrosia", "Modification date:"), said(QPdfDocument::MetaDataField::ModificationDate)));
    return rows;
}

QStringList Document::keywords() const
{
    QMutexLocker locker(m_lock.get());
    if (m_locked || m_failed || m_document->pageCount() <= 0)
        return {};
    const QString raw = m_document->metaData(QPdfDocument::MetaDataField::Keywords).toString();
    if (raw.trimmed().isEmpty())
        return {};
    QStringList out;
    const QStringList parts = raw.split(QRegularExpression(QStringLiteral("[,;\\n]+")), Qt::SkipEmptyParts);
    for (const QString &part : parts) {
        const QString clean = part.trimmed();
        if (!clean.isEmpty() && !out.contains(clean))
            out.append(clean);
    }
    return out;
}

QVariantMap Document::permissions() const
{
    QMutexLocker locker(m_lock.get());
    const QString path = m_source.toLocalFile();
    const bool hintEncrypted = m_locked || m_wasUnlocked;
    const PdfPerms::Permissions perms = PdfPerms::inspectFile(path, hintEncrypted);
    return perms.toVariantMap(m_locked, m_wasUnlocked);
}

QVariantList Document::moreInfo(int page) const
{
    QMutexLocker locker(m_lock.get());
    const QString path = m_source.toLocalFile();
    const bool open = !m_locked && !m_failed && m_document->pageCount() > 0;
    const auto row = [](const QString &label, const QString &value) {
        return QVariant(QVariantList{label, value.isEmpty() ? QStringLiteral("-") : value});
    };
    const auto group = [](const QString &title, const QVariantList &rows) {
        return QVariantMap{{QStringLiteral("title"), title}, {QStringLiteral("rows"), rows}};
    };

    QString version;
    bool linearized = false;
    bool encrypted = m_locked || m_wasUnlocked;
    QFile file(path);
    if (QFileInfo(path).isFile() && file.open(QIODevice::ReadOnly)) {
        const QByteArray head = file.read(2048);
        const int at = head.indexOf("%PDF-");
        if (at >= 0)
            version = QString::fromLatin1(head.mid(at + 5, 3)).trimmed();
        linearized = head.contains("/Linearized");
        if (!encrypted && !file.isSequential() && file.size() > 0) {
            const qint64 tailStart = qMax<qint64>(0, file.size() - 65536);
            file.seek(tailStart);
            const QByteArray tail = file.read(65536);
            encrypted = tail.contains("/Encrypt");
        }
    }

    auto trDoc = [](const char *s) { return QCoreApplication::translate("Ambrosia", s); };
    QVariantList pdfRows;
    pdfRows.append(row(trDoc("PDF Version"), version));
    pdfRows.append(row(trDoc("Pages"), open ? QLocale().toString(m_document->pageCount()) : QString()));
    if (open && page >= 0 && page < m_document->pageCount()) {
        const QSizeF pts = m_document->pagePointSize(page);
        if (std::isfinite(pts.width()) && std::isfinite(pts.height()) && pts.width() > 0 && pts.height() > 0 && pts.width() <= 1e6 && pts.height() <= 1e6)
            pdfRows.append(row(trDoc("Page Points"), trDoc("%1 × %2 pt").arg(qRound(pts.width())).arg(qRound(pts.height()))));
    }
    pdfRows.append(row(trDoc("Linearized"), linearized ? trDoc("Yes") : trDoc("No")));
    pdfRows.append(row(trDoc("Outline Items"), QLocale().toString(m_outline.size())));
    pdfRows.append(row(trDoc("Links on Page"), open ? QLocale().toString(linksOn(page).size()) : QStringLiteral("0")));

    const PdfPerms::Permissions perms = PdfPerms::inspectFile(path, m_locked || m_wasUnlocked);
    QVariantList secRows;
    secRows.append(row(trDoc("Encrypted"), (encrypted || perms.encrypted) ? trDoc("Yes") : trDoc("No")));
    secRows.append(row(trDoc("Password Required"), (m_locked || m_wasUnlocked) ? trDoc("Yes") : trDoc("No")));
    secRows.append(row(trDoc("Printing"), PdfPerms::Permissions::labelFor(encrypted || perms.encrypted, m_locked, perms.known, perms.allowPrinting)));
    secRows.append(row(trDoc("Copying Text"), PdfPerms::Permissions::labelFor(encrypted || perms.encrypted, m_locked, perms.known, perms.allowCopying)));

    return {
        group(QStringLiteral("PDF"), pdfRows),
        group(trDoc("Security"), secRows),
    };
}

void Document::setFind(const QString &text)
{
    if (text == m_find)
        return;
    m_find = text;
    m_matches.clear();
    m_firstOnPage.clear();
    m_searched = 0;
    ++m_matchRevision;
    m_search->setSearchString(text);
    if (text.isEmpty() || pageCount() == 0)
        m_searchTimer.stop();
    else
        m_searchTimer.start();
    Q_EMIT findChanged();
    Q_EMIT matchesChanged();
}

void Document::searchMore()
{
    // A few milliseconds' worth of pages at a time, so typing and scrolling
    // carry on while a long document is gone through.
    QElapsedTimer spent;
    spent.start();
    static constexpr int kMaxSearchMatches = 20000;
    {
        QMutexLocker locker(m_lock.get());
        const int pages = pageCount();
        while (m_searched < pages && m_matches.size() < kMaxSearchMatches && spent.elapsed() < 10) {
            const QList<QPdfLink> found = m_search->resultsOnPage(m_searched);
            m_firstOnPage.append(found.isEmpty() ? -1 : int(m_matches.size()));
            for (const QPdfLink &link : found) {
                if (m_matches.size() >= kMaxSearchMatches)
                    break;
                QString before = link.contextBefore().simplified();
                if (before.size() > 44)
                    before = QStringLiteral("…") + before.right(43).trimmed();
                QString after = link.contextAfter().simplified();
                if (after.size() > 72)
                    after = after.left(71).trimmed() + QStringLiteral("…");
                m_matches.append({m_searched, link.rectangles(), before, after});
            }
            ++m_searched;
        }
        if (m_searched >= pages || m_matches.size() >= kMaxSearchMatches)
            m_searchTimer.stop();
    }
    ++m_matchRevision;
    Q_EMIT matchesChanged();
}

QVariantList Document::matchSummaries() const
{
    QVariantList out;
    out.reserve(m_matches.size());
    for (int i = 0; i < m_matches.size(); ++i) {
        const Match &m = m_matches.at(i);
        out.append(QVariantMap{
            {QStringLiteral("index"), i},
            {QStringLiteral("page"), m.page},
            {QStringLiteral("before"), m.before},
            {QStringLiteral("term"), m_find},
            {QStringLiteral("after"), m.after},
        });
    }
    return out;
}

QVariantList Document::matchesOn(int page) const
{
    QVariantList rects;
    if (page < 0 || page >= m_firstOnPage.size() || m_firstOnPage.at(page) < 0)
        return rects;
    for (int i = m_firstOnPage.at(page); i < m_matches.size() && m_matches.at(i).page == page; ++i) {
        for (const QRectF &rect : m_matches.at(i).rects) {
            rects.append(QVariantMap{
                {QStringLiteral("match"), i},
                {QStringLiteral("x"), rect.x()},
                {QStringLiteral("y"), rect.y()},
                {QStringLiteral("width"), rect.width()},
                {QStringLiteral("height"), rect.height()},
            });
        }
    }
    return rects;
}

QVariantMap Document::match(int index) const
{
    if (index < 0 || index >= m_matches.size())
        return {};
    const Match &match = m_matches.at(index);
    const QRectF first = match.rects.isEmpty() ? QRectF() : match.rects.first();
    return {
        {QStringLiteral("page"), match.page},
        {QStringLiteral("x"), first.x()},
        {QStringLiteral("y"), first.y()},
    };
}

int Document::matchFrom(int page) const
{
    for (int at = qMax(0, page); at < m_firstOnPage.size(); ++at) {
        if (m_firstOnPage.at(at) >= 0)
            return m_firstOnPage.at(at);
    }
    return m_matches.isEmpty() ? -1 : 0;
}

QVariantMap Document::packed(const QPdfSelection &selection)
{
    QVariantList rects;
    const QList<QPolygonF> bounds = selection.bounds();
    for (const QPolygonF &polygon : bounds) {
        const QRectF rect = polygon.boundingRect();
        rects.append(QVariantMap{
            {QStringLiteral("x"), rect.x()},
            {QStringLiteral("y"), rect.y()},
            {QStringLiteral("width"), rect.width()},
            {QStringLiteral("height"), rect.height()},
        });
    }
    return {
        {QStringLiteral("text"), selection.text()},
        {QStringLiteral("rects"), rects},
    };
}

QPointF Document::onText(int page, QPointF point) const
{
    auto found = m_lines.constFind(page);
    if (found == m_lines.constEnd()) {
        QList<QRectF> lines;
        const QList<QPolygonF> bounds = m_document->getAllText(page).bounds();
        for (const QPolygonF &polygon : bounds) {
            const QRectF rect = polygon.boundingRect();
            if (rect.width() > 0 && rect.height() > 0)
                lines.append(rect);
        }
        found = m_lines.insert(page, lines);
    }
    // The line nearest in height (the one the point is beside, if any),
    // then the nearest place along it.
    const QRectF *nearest = nullptr;
    qreal least = 0;
    for (const QRectF &line : *found) {
        const qreal above = line.top() - point.y(), below = point.y() - line.bottom();
        const qreal across = qMax(qMax(line.left() - point.x(), point.x() - line.right()), qreal(0));
        const qreal distance = qMax(qMax(above, below), qreal(0)) * 1000 + across;
        if (!nearest || distance < least) {
            nearest = &line;
            least = distance;
        }
    }
    if (!nearest)
        return point;
    const qreal x = nearest->width() > 1.0
        ? qBound(nearest->left() + 0.5, point.x(), nearest->right() - 0.5)
        : nearest->center().x();
    return QPointF(x, nearest->center().y());
}

QVariantMap Document::select(int page, QPointF from, QPointF to) const
{
    if (!std::isfinite(from.x()) || !std::isfinite(from.y()) || !std::isfinite(to.x()) || !std::isfinite(to.y()))
        return {};
    QMutexLocker locker(m_lock.get());
    if (page < 0 || page >= pageCount())
        return {};
    // PDFium selects between two letters: a drag that begins or ends off
    // the text takes the nearest line's, as a Mac's does.
    return packed(m_document->getSelection(page, onText(page, from), onText(page, to)));
}

QVariantList Document::linksOn(int page) const
{
    QMutexLocker locker(m_lock.get());
    if (page < 0 || page >= pageCount())
        return {};
    const auto known = m_links.constFind(page);
    if (known != m_links.constEnd())
        return *known;
    QVariantList links;
    QPdfLinkModel model;
    model.setDocument(m_document.get());
    model.setPage(page);
    for (int row = 0; row < model.rowCount({}); ++row) {
        const QModelIndex index = model.index(row, 0);
        const QRectF where = model.data(index, int(QPdfLinkModel::Role::Rectangle)).toRectF();
        QUrl url = model.data(index, int(QPdfLinkModel::Role::Url)).toUrl();
        if (!url.isEmpty()) {
            const QString scheme = url.scheme().toLower();
            if (scheme != QLatin1String("http") && scheme != QLatin1String("https")
                && scheme != QLatin1String("mailto") && scheme != QLatin1String("tel")
                && scheme != QLatin1String("geo")) {
                url = QUrl();
            }
        }
        const int to = url.isEmpty() ? model.data(index, int(QPdfLinkModel::Role::Page)).toInt() : -1;
        if (where.isEmpty() || (to < 0 && url.isEmpty()))
            continue;
        links.append(QVariantMap{
            {QStringLiteral("x"), where.x()},
            {QStringLiteral("y"), where.y()},
            {QStringLiteral("width"), where.width()},
            {QStringLiteral("height"), where.height()},
            {QStringLiteral("page"), to},
            {QStringLiteral("top"), model.data(index, int(QPdfLinkModel::Role::Location)).toPointF().y()},
            {QStringLiteral("url"), url},
        });
    }
    m_links.insert(page, links);
    return links;
}

QVariantMap Document::selectAll(int page) const
{
    QMutexLocker locker(m_lock.get());
    if (page < 0 || page >= pageCount())
        return {};
    return packed(m_document->getAllText(page));
}

QString Document::allText() const
{
    QMutexLocker locker(m_lock.get());
    static constexpr qsizetype kMaxAllTextChars = 32 << 20;
    QString text;
    const int pages = pageCount();
    for (int page = 0; page < pages && text.size() < kMaxAllTextChars; ++page) {
        const QString on = m_document->getAllText(page).text();
        if (on.isEmpty())
            continue;
        if (!text.isEmpty())
            text += QLatin1Char('\n');
        text += on.left(kMaxAllTextChars - text.size());
    }
    return text;
}

QString Document::pageLabel(int page) const
{
    QMutexLocker locker(m_lock.get());
    const int count = pageCount();
    if (page < 0 || page >= count)
        return QString();
    const QString label = m_document->pageLabel(page).trimmed();
    return label.isEmpty() ? QString::number(page + 1) : label;
}

int Document::pageIndexForLabel(const QString &query) const
{
    const QString clean = query.trimmed();
    if (clean.isEmpty())
        return -1;
    QMutexLocker locker(m_lock.get());
    const int count = pageCount();
    if (count <= 0)
        return -1;
    for (int i = 0; i < count; ++i) {
        const QString label = m_document->pageLabel(i).trimmed();
        if (!label.isEmpty() && label.compare(clean, Qt::CaseInsensitive) == 0)
            return i;
    }
    bool ok = false;
    const int num = clean.toInt(&ok);
    if (ok && num >= 1 && num <= count)
        return num - 1;
    return -1;
}
