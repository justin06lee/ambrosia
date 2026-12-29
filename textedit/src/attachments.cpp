#include "attachments.h"
#include "docx.h"
#include "editor.h"
#include "../../kit/docmeta.h"
#include "tables.h"

#include <QAbstractTextDocumentLayout>
#include <QBuffer>
#include <QClipboard>
#include <QCryptographicHash>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QHash>
#include <QIcon>
#include <QImageReader>
#include <QMimeData>
#include <QMimeDatabase>
#include <QPaintDevice>
#if __has_include(<QPdfDocument>)
#include <QPdfDocument>
#define TEXTEDIT_HAS_PDF 1
#endif
#include <QPainter>
#include <QProcess>
#include <QRandomGenerator>
#include <QSaveFile>
#include <QSet>
#include <QTemporaryDir>
#include <QTextBlock>
#include <QTextCursor>
#include <QTextDocument>
#include <QTextDocumentFragment>
#include <QTextLayout>
#include <QTextList>
#include <QTextTable>

#include <cmath>

namespace
{
// No file larger than this is taken in.
const qint64 largestFile = 512ll * 1024 * 1024;
// What a copy with attachments in it says of itself on the clipboard:
// which copy it was. The text itself stays here.
const QString ourMime = QStringLiteral("application/x-ambrosia-textedit-copy");
// Any other file's icon is this large, as a Mac's TextEdit draws one.
const qreal iconSide = 32;

QHash<QString, Attachments::Kept> &store()
{
    static QHash<QString, Attachments::Kept> kept;
    return kept;
}
QList<QString> &storeOrder()
{
    static QList<QString> order;
    return order;
}
qint64 &storeBytes()
{
    static qint64 bytes = 0;
    return bytes;
}
void evictStoreIfNeeded()
{
    constexpr int kMaxEntries = 256;
    constexpr qint64 kMaxBytes = 256ll * 1024 * 1024;
    auto &st = store();
    auto &order = storeOrder();
    auto &total = storeBytes();
    while ((st.size() > kMaxEntries || total > kMaxBytes) && !order.isEmpty()) {
        const QString oldest = order.takeFirst();
        const auto it = st.find(oldest);
        if (it != st.end()) {
            total = qMax<qint64>(0, total - it.value().bytes.size());
            st.erase(it);
        }
    }
}

// The last copy with attachments or a table's cells (what other programs
// are given of either says less than there is), its mark on the
// clipboard, and whether it has a table's cells.
QTextDocumentFragment &copied()
{
    static QTextDocumentFragment fragment;
    return fragment;
}
bool &copiedCells()
{
    static bool cells = false;
    return cells;
}
QByteArray &copiedMark()
{
    static QByteArray mark;
    return mark;
}

// A picture's size in points: a point to a pixel, unless its file says
// how many pixels there are to the inch (a screen's picture at twice the
// dots is half as large), as Cocoa reads one.
QSizeF pointsOf(const QImage &image)
{
    static const int unsaid = QImage(1, 1, QImage::Format_RGB32).dotsPerMeterX();
    const int perMeter = image.dotsPerMeterX();
    qreal scale = 1;
    if (perMeter > 0 && perMeter != unsaid) {
        const qreal perInch = perMeter * 0.0254;
        if (perInch < 71 || perInch > 73)
            scale = 72 / perInch;
    }
    return QSizeF(qRound(image.width() * scale * 100) / 100.0, qRound(image.height() * scale * 100) / 100.0);
}

// A PDF is a picture too, as Cocoa has it: its first page, on white, a
// point of the page two dots here.
QImage pdfPage(const QByteArray &bytes)
{
#ifndef TEXTEDIT_HAS_PDF
    Q_UNUSED(bytes);
    return {};
#else
    if (!bytes.startsWith("%PDF"))
        return {};
    QByteArray copy = bytes;
    QBuffer buffer(&copy);
    buffer.open(QIODevice::ReadOnly);
    QPdfDocument document;
    document.load(&buffer);
    if (document.status() != QPdfDocument::Status::Ready || document.pageCount() < 1)
        return {};
    const QSizeF points = document.pagePointSize(0);
    if (!std::isfinite(points.width()) || !std::isfinite(points.height())
        || points.width() < 1 || points.height() < 1 || points.width() > 4000 || points.height() > 4000)
        return {};
    QSize targetPx = (points * 2).toSize();
    if (targetPx.width() > 2400 || targetPx.height() > 2400)
        targetPx = targetPx.scaled(2400, 2400, Qt::KeepAspectRatio);
    const QImage page = document.render(0, targetPx);
    if (page.isNull())
        return {};
    QImage image(page.size(), QImage::Format_RGB32);
    if (image.isNull())
        return {};
    image.fill(Qt::white);
    QPainter(&image).drawImage(0, 0, page);
    image.setDotsPerMeterX(qRound(144 / 0.0254));
    image.setDotsPerMeterY(qRound(144 / 0.0254));
    return image;
#endif
}

QImage decoded(const QByteArray &bytes)
{
    const QImage page = pdfPage(bytes);
    if (!page.isNull())
        return page;
    QByteArray copy = bytes;
    QBuffer buffer(&copy);
    buffer.open(QIODevice::ReadOnly);
    QImageReader reader(&buffer);
    reader.setDecideFormatFromContent(true);
    reader.setAutoTransform(true);
    const QByteArray format = reader.format().toLower();
    // (A drawing is a file here, not a picture.)
    if (!reader.canRead() || format.isEmpty() || format == "pdf" || format.startsWith("svg"))
        return {};
    const QSize imgSize = reader.size();
    if (imgSize.isValid() && (imgSize.width() > 16384 || imgSize.height() > 16384
                              || qint64(imgSize.width()) * imgSize.height() > 100'000'000LL))
        return {};
    return reader.read();
}

QHash<QString, QImage> &images()
{
    static QHash<QString, QImage> read;
    return read;
}
}

namespace Attachments
{
QString keep(const QByteArray &bytes, const QString &name)
{
    const QString id = QString::fromLatin1(QCryptographicHash::hash(bytes, QCryptographicHash::Sha1).toHex());
    if (store().contains(id))
        return id;
    Kept kept;
    kept.bytes = bytes;
    const QImage image = decoded(bytes);
    if (!image.isNull()) {
        kept.picture = true;
        kept.points = pointsOf(image);
        if (images().size() >= 8)
            images().clear();
        images().insert(id, image);
    } else {
        kept.icon = QMimeDatabase().mimeTypeForFileNameAndData(name, bytes).iconName();
    }
    store().insert(id, kept);
    storeOrder().append(id);
    storeBytes() += kept.bytes.size();
    evictStoreIfNeeded();
    return id;
}

QString read(const QString &path)
{
    const QFileInfo info(path);
    if (!info.isFile() || info.size() > largestFile)
        return {};
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return {};
    const QByteArray bytes = file.read(largestFile + 1);
    if (bytes.size() > largestFile)
        return {};
    return keep(bytes, info.fileName());
}

QString keep(const QImage &image, const QString &name)
{
    if (image.isNull())
        return {};
    QByteArray bytes;
    QBuffer buffer(&bytes);
    buffer.open(QIODevice::WriteOnly);
    if (!image.save(&buffer, "PNG"))
        return {};
    return keep(bytes, name);
}

const Kept *kept(const QString &id)
{
    const auto found = store().constFind(id);
    return found == store().constEnd() ? nullptr : &*found;
}

QImage image(const QString &id)
{
    const auto read = images().constFind(id);
    if (read != images().constEnd())
        return *read;
    const Kept *kept = Attachments::kept(id);
    if (!kept || !kept->picture)
        return {};
    const QImage image = decoded(kept->bytes);
    if (images().size() >= 8)
        images().clear();
    images().insert(id, image);
    return image;
}

QIcon icon(const QString &name)
{
    QIcon icon = QIcon::fromTheme(name);
    if (icon.isNull())
        icon = QIcon::fromTheme(QStringLiteral("application-octet-stream"));
    if (icon.isNull())
        icon = QIcon::fromTheme(QStringLiteral("text-x-generic"));
    return icon;
}

bool is(const QTextFormat &format)
{
    return format.objectType() == Object;
}

QString idOf(const QTextFormat &format)
{
    return is(format) ? format.stringProperty(Id) : QString();
}

QString nameOf(const QTextFormat &format)
{
    return is(format) ? format.stringProperty(Name) : QString();
}

QTextCharFormat format(QTextCharFormat base, const QString &id, const QString &name)
{
    base.setObjectType(Object);
    base.setProperty(Id, id);
    base.setProperty(Name, name);
    return base;
}

QTextCharFormat bare(QTextCharFormat format)
{
    if (format.hasProperty(QTextFormat::ObjectType) || format.hasProperty(Id)) {
        format.clearProperty(QTextFormat::ObjectType);
        format.clearProperty(Id);
        format.clearProperty(Name);
    }
    return format;
}
}

// As large as the file says, and no wider than there is room for in its
// paragraph: what is past that isn't shown, as on a Mac.
QSizeF Editor::intrinsicSize(QTextDocument *document, int position, const QTextFormat &format)
{
    const Attachments::Kept *kept = Attachments::kept(Attachments::idOf(format));
    if (!kept)
        return QSizeF(1, 1);
    QSizeF size = (kept->picture ? kept->points : QSizeF(iconSide, iconSide)) * m_scale;
    if (document->textWidth() > 0) {
        const QTextBlock block = document->findBlock(position);
        const QTextBlockFormat paragraph = block.blockFormat();
        qreal room = document->textWidth() - 2 * document->documentMargin() - paragraph.leftMargin() - paragraph.rightMargin();
        if (const QTextList *list = block.textList())
            room -= list->format().indent() * document->indentWidth();
        if (room > 8 && size.width() > room)
            size.setWidth(room);
    }
    return QSizeF(qMax<qreal>(1, size.width()), qMax<qreal>(1, size.height()));
}

// Only on paper: in a window the text's own drawing would put one that
// begins a centered line at the line's left (Qt Quick places it by the
// line, not by where its text starts), so the window draws each itself
// where attachmentsIn() says it is.
void Editor::drawObject(QPainter *painter, const QRectF &rect, QTextDocument *, int, const QTextFormat &format)
{
    const QString id = Attachments::idOf(format);
    const Attachments::Kept *kept = Attachments::kept(id);
    if (!kept || !m_paper)
        return;
    painter->setRenderHint(QPainter::SmoothPixmapTransform);
    if (!kept->picture) {
        const QPixmap pixmap = Attachments::icon(kept->icon).pixmap(QSize(iconSide, iconSide), 4);
        if (!pixmap.isNull())
            painter->drawPixmap(rect, pixmap, QRectF(pixmap.rect()));
        return;
    }
    const QImage full = Attachments::image(id);
    if (full.isNull())
        return;
    // Its whole size here, of which `rect` is the part there is room for.
    const QSizeF whole = kept->points * m_scale;
    const qreal part = whole.width() > 0 ? qMin<qreal>(1, rect.width() / whole.width()) : 1;
    painter->drawImage(rect, full, QRectF(0, 0, full.width() * part, full.height()));
}

AttachmentImages::AttachmentImages()
    : QQuickImageProvider(QQuickImageProvider::Image)
{
}

QImage AttachmentImages::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    const Attachments::Kept *kept = Attachments::kept(id);
    QImage image;
    if (kept && kept->picture) {
        image = Attachments::image(id);
        if (!image.isNull() && requestedSize.width() > 0 && requestedSize.height() > 0
            && (requestedSize.width() < image.width() || requestedSize.height() < image.height()))
            image = image.scaled(requestedSize.boundedTo(image.size()), Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
    } else if (kept) {
        const QSize wanted = requestedSize.width() > 0 && requestedSize.height() > 0
            ? QSize(qBound(1, requestedSize.width(), 1024), qBound(1, requestedSize.height(), 1024))
            : QSize(64, 64);
        image = Attachments::icon(kept->icon).pixmap(wanted).toImage();
    }
    if (size)
        *size = image.size();
    return image;
}

bool Editor::attachments() const
{
    const QTextDocument *document = text_();
    if (!document)
        return false;
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next())
        for (auto it = block.begin(); !it.atEnd(); ++it)
            if (Attachments::is(it.fragment().charFormat()))
                return true;
    return false;
}

QVariantList Editor::attachmentsIn(int start, int end) const
{
    QTextDocument *document = text_();
    QVariantList found;
    if (!document)
        return found;
    const int maxPos = qMax(0, document->characterCount() - 1);
    start = qBound(0, start, maxPos);
    end = qBound(start, end, maxPos);
    if (start >= end)
        return found;
    // (Laid out to its end first: this is asked as the text changes.)
    document->documentLayout()->documentSize();
    for (QTextBlock block = document->findBlock(start); block.isValid() && block.position() < end; block = block.next()) {
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextFragment fragment = it.fragment();
            const QTextCharFormat format = fragment.charFormat();
            if (!Attachments::is(format))
                continue;
            const int from = qMax(fragment.position(), start), to = qMin(fragment.position() + fragment.length(), end);
            const QTextLayout *layout = block.layout();
            // (Where the document has the block: inside a table its own
            // layout only knows its place in the cell.)
            const QPointF origin = document->documentLayout()->blockBoundingRect(block).topLeft();
            for (int at = from; at < to; ++at) {
                const QSizeF size = const_cast<Editor *>(this)->intrinsicSize(document, at, format);
                // It stands on its line's baseline.
                const int offset = at - block.position();
                const QTextLine line = layout ? layout->lineForTextPosition(offset) : QTextLine();
                if (!line.isValid())
                    continue;
                const Attachments::Kept *kept = Attachments::kept(Attachments::idOf(format));
                const qreal x = origin.x() + line.cursorToX(offset);
                QVariantMap one{{QStringLiteral("at"), at}, {QStringLiteral("id"), Attachments::idOf(format)},
                                // As wide as it is when nothing of it is cut off.
                                {QStringLiteral("whole"), kept && kept->picture ? kept->points.width() * m_scale : size.width()},
                                {QStringLiteral("x"), x},
                                {QStringLiteral("y"), origin.y() + line.y() + line.ascent() - size.height()},
                                {QStringLiteral("width"), size.width()}, {QStringLiteral("height"), size.height()},
                                {QStringLiteral("gap"), 0}};
                // The first thing on a line that doesn't begin at its left
                // (centered, or at the right): the text's own drawing
                // takes it to be at the line's left, and colors from there
                // when it is selected. How far left of it that is, and the
                // line's top and height: the window covers it.
                const qreal left = origin.x() + line.position().x();
                if (offset == line.textStart() && x - left > 0.5) {
                    one[QStringLiteral("gap")] = x - left;
                    one[QStringLiteral("lineY")] = origin.y() + line.y();
                    one[QStringLiteral("lineHeight")] = line.height();
                }
                found << one;
            }
        }
    }
    return found;
}

// Two clicks on a file in the text open it, as on a Mac. What opens is a
// copy under the file's name, in a folder of the program's that goes
// when it quits: the document may not have been saved anywhere yet.
bool Editor::openAttachment(int at) const
{
    QTextDocument *document = text_();
    if (!document || at < 0 || at >= document->characterCount() - 1)
        return false;
    QTextCursor cursor(document);
    cursor.setPosition(at + 1);
    const QTextCharFormat format = cursor.charFormat();
    const QString id = Attachments::idOf(format);
    const Attachments::Kept *kept = Attachments::is(format) ? Attachments::kept(id) : nullptr;
    if (!kept)
        return false;
    static QTemporaryDir folder;
    QString name = names().value(id, Attachments::nameOf(format));
    name.remove(QChar(0));
    name.replace(QLatin1Char('/'), QLatin1Char(':'));
    name.replace(QLatin1Char('\\'), QLatin1Char(':'));
    if (name.isEmpty() || name == QLatin1String(".") || name == QLatin1String("..") || name.startsWith(QLatin1Char('.')))
        name = QStringLiteral("Attachment") + (name.startsWith(QLatin1Char('.')) ? name : QString());
    const QString inside = folder.path() + QLatin1Char('/') + id.left(12);
    if (!folder.isValid() || name.isEmpty() || !QDir().mkpath(inside))
        return false;
    const QString outPath = inside + QLatin1Char('/') + name;
    if (!QFile::exists(outPath)) {
        QSaveFile sf(outPath);
        if (!sf.open(QIODevice::WriteOnly))
            return false;
        if (sf.write(kept->bytes) != kept->bytes.size()) {
            sf.cancelWriting();
            return false;
        }
        if (!sf.commit())
            return false;
    }
    return QProcess::startDetached(QStringLiteral("xdg-open"),
        {QUrl::fromLocalFile(QFileInfo(outPath).absoluteFilePath()).toString()});
}

QHash<QString, QString> Editor::names() const
{
    QHash<QString, QString> named;
    const QTextDocument *document = text_();
    if (!document)
        return named;
    // (The text's own file is in the folder too.)
    QSet<QString> taken{QStringLiteral("txt.rtf")};
    for (QTextBlock block = document->begin(); block.isValid(); block = block.next()) {
        for (auto it = block.begin(); !it.atEnd(); ++it) {
            const QTextCharFormat format = it.fragment().charFormat();
            const QString id = Attachments::idOf(format);
            if (id.isEmpty() || named.contains(id))
                continue;
            QString name = Attachments::nameOf(format).remove(QChar(0)).replace(QLatin1Char('/'), QLatin1Char(':')).replace(QLatin1Char('\\'), QLatin1Char(':'));
            if (name.isEmpty() || name.startsWith(QLatin1Char('.')))
                name = QStringLiteral("Attachment") + name;
            const int dot = name.lastIndexOf(QLatin1Char('.'));
            const QString stem = dot > 0 ? name.left(dot) : name, suffix = dot > 0 ? name.mid(dot) : QString();
            for (int n = 1; taken.contains(name.toLower()) && n < 10000; ++n)
                name = stem + QLatin1Char(' ') + QString::number(n) + suffix;
            taken.insert(name.toLower());
            named.insert(id, name);
        }
    }
    return named;
}

QString Editor::writePackage(const QUrl &to, const QString &rtf) const
{
    const QString rawTarget = to.toLocalFile();
    if (!text_() || rawTarget.isEmpty())
        return QStringLiteral("It can only be saved in a folder of this computer.");
    const QString target = DocMeta::resolveSaveTarget(rawTarget);
    if (DocMeta::isLocked(target) || (QFileInfo(target).isDir() && DocMeta::isLocked(target + QStringLiteral("/TXT.rtf"))))
        return QStringLiteral("The file is locked. Unlock it before saving.");
    const QFileInfo info(target);
    const QDir parent = info.dir();
    // Made whole under a name of its own beside where it goes.
    QString making;
    for (int tries = 0; tries < 20 && making.isEmpty(); ++tries) {
        const QString name = QStringLiteral(".%1.%2").arg(info.fileName(), QString::number(QRandomGenerator::global()->generate(), 36));
        if (parent.mkdir(name))
            making = parent.filePath(name);
    }
    if (making.isEmpty())
        return QStringLiteral("The folder “%1” can’t be written in.").arg(parent.dirName());
    const auto put = [&making](const QString &name, const QByteArray &bytes) {
        QFile file(making + QLatin1Char('/') + name);
        if (!file.open(QIODevice::WriteOnly) || file.write(bytes) != bytes.size() || !file.flush()
            || (file.handle() >= 0 && ::fsync(file.handle()) != 0))
            return file.errorString().isEmpty() ? QStringLiteral("The file “%1” couldn’t be written.").arg(name) : file.errorString();
        return QString();
    };
    QString failure = put(QStringLiteral("TXT.rtf"), rtf.toLatin1());
    const QHash<QString, QString> named = names();
    for (auto it = named.constBegin(); it != named.constEnd() && failure.isEmpty(); ++it)
        if (const Attachments::Kept *kept = Attachments::kept(it.key()))
            failure = put(it.value(), kept->bytes);
    if (failure.isEmpty()) {
        // What was there steps aside until the new one is in its place (rollback-safe for dirs, files & symlinks).
        QString old;
        const bool existedDir = info.isDir() && !info.isSymLink();
        if (existedDir || info.exists() || info.isSymLink()) {
            old = making + QStringLiteral(".old");
            if (!QDir().rename(target, old))
                failure = QStringLiteral("“%1” couldn’t be replaced.").arg(info.fileName());
        }
        if (failure.isEmpty() && !QDir().rename(making, target)) {
            failure = QStringLiteral("“%1” couldn’t be put in the folder “%2”.").arg(info.fileName(), parent.dirName());
            if (!old.isEmpty())
                QDir().rename(old, target);
        }
        if (failure.isEmpty() && !old.isEmpty()) {
            if (existedDir)
                QDir(old).removeRecursively();
            else
                QFile::remove(old);
        }
        if (failure.isEmpty())
            DocMeta::fsyncParentDir(target);
    }
    if (!failure.isEmpty())
        QDir(making).removeRecursively();
    return failure;
}

QString Editor::writeDocx(const QUrl &to, const QVariantMap &written) const
{
    if (!text_())
        return QStringLiteral("There is no document to save.");
    // Each picture docx.mjs named, by the name model() gave it.
    const QHash<QString, QString> named = names();
    QList<std::pair<QString, QByteArray>> files;
    const QVariantList media = written.value(QStringLiteral("media")).toList();
    for (const QVariant &item : media) {
        const QVariantMap one = item.toMap();
        const QString id = named.key(one.value(QStringLiteral("name")).toString());
        if (const Attachments::Kept *kept = id.isEmpty() ? nullptr : Attachments::kept(id))
            files.append({one.value(QStringLiteral("path")).toString(), kept->bytes});
    }
    return Docx::write(to.toLocalFile(), written.value(QStringLiteral("parts")).toMap(), files);
}

void Editor::put(const QStringList &ids, const QStringList &names)
{
    QTextDocument *document = text_();
    if (!document || ids.isEmpty())
        return;
    const int maxPos = qMax(0, document->characterCount() - 1);
    const int start = qBound(0, m_start, maxPos);
    const int end = qBound(start, m_end, maxPos);
    const QTextCharFormat base = charFormat();
    m_pendingAt = -1;
    QTextCursor cursor(document);
    cursor.setPosition(start);
    cursor.setPosition(end, QTextCursor::KeepAnchor);
    cursor.beginEditBlock();
    cursor.removeSelectedText();
    for (int i = 0; i < ids.size(); ++i)
        cursor.insertText(QString(QChar::ObjectReplacementCharacter), Attachments::format(base, ids.at(i), names.value(i)));
    cursor.endEditBlock();
}

int Editor::attach(const QStringList &files)
{
    if (m_readOnly)
        return {};
    QStringList ids, names;
    for (const QString &file : files) {
        const QString path = file.startsWith(QLatin1String("file:")) ? QUrl(file).toLocalFile() : file;
        const QString id = Attachments::read(path);
        if (id.isEmpty())
            continue;
        ids << id;
        names << QFileInfo(path).fileName();
    }
    put(ids, names);
    return ids.size();
}

bool Editor::pasteable() const
{
    const QClipboard *cb = QGuiApplication::clipboard();
    const QMimeData *data = cb ? cb->mimeData() : nullptr;
    if (!data)
        return false;
    if (data->hasFormat(ourMime) && data->data(ourMime) == copiedMark())
        return true;
    if (data->hasUrls()) {
        const QList<QUrl> urls = data->urls();
        for (const QUrl &url : urls)
            if (url.isLocalFile())
                return true;
    }
    return data->hasImage();
}

bool Editor::copy() const
{
    QTextDocument *document = text_();
    if (!document || m_start == m_end)
        return false;
    const int maxPos = qMax(0, document->characterCount() - 1);
    const int start = qBound(0, m_start, maxPos);
    const int end = qBound(start, m_end, maxPos);
    if (start == end)
        return false;
    const QVariantList held = attachmentsIn(start, end);
    QTextCursor cursor(document);
    cursor.setPosition(start);
    cursor.setPosition(end, QTextCursor::KeepAnchor);
    // Cells of a table, or a whole table among other text: copied as
    // cells, with their looks.
    bool cells = cursor.hasComplexSelection();
    const QList<QTextTable *> tables = Tables::all(document);
    for (const QTextTable *table : tables)
        cells = cells || (table->firstPosition() >= start && table->lastPosition() < end);
    if (held.isEmpty() && !cells)
        return false;
    const QTextDocumentFragment fragment(cursor);
    auto *data = new QMimeData;
    const QString text = fragment.toPlainText().remove(QChar::ObjectReplacementCharacter);
    if (!text.isEmpty()) {
        data->setText(text);
        data->setHtml(fragment.toHtml());
    }
    // A picture by itself is a picture to other programs too.
    if (end - start == 1) {
        const QImage image = Attachments::image(Attachments::idOf(cursor.charFormat()));
        if (!image.isNull())
            data->setImageData(image);
    }
    copied() = fragment;
    copiedCells() = cells;
    copiedMark() = QByteArray::number(QRandomGenerator::global()->generate64());
    data->setData(ourMime, copiedMark());
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setMimeData(data);
    else
        delete data;
    return true;
}

bool Editor::paste()
{
    if (m_readOnly)
        return {};
    QTextDocument *document = text_();
    const QClipboard *cb = QGuiApplication::clipboard();
    const QMimeData *data = cb ? cb->mimeData() : nullptr;
    if (!document || !data)
        return false;
    if (data->hasFormat(ourMime) && data->data(ourMime) == copiedMark() && !copied().isEmpty()) {
        const int maxPos = qMax(0, document->characterCount() - 1);
        const int start = qBound(0, m_start, maxPos);
        const int end = qBound(start, m_end, maxPos);
        m_pendingAt = -1;
        QTextCursor cursor(document);
        cursor.setPosition(start);
        cursor.setPosition(end, QTextCursor::KeepAnchor);
        // Cells go in as a table of their own; in a table (we have none
        // inside another) as their words.
        if (copiedCells() && (Tables::at(document, start) || Tables::at(document, end))) {
            cursor.insertText(copied().toPlainText().remove(QChar::ObjectReplacementCharacter));
            return true;
        }
        cursor.insertFragment(copied());
        // Their table shares the text's width among its columns anew.
        // (Qt knows of a table put in this way once the change is over:
        // so after it, as one step to undo with it.)
        if (copiedCells()) {
            cursor.joinPreviousEditBlock();
            const QList<QTextTable *> tables = Tables::all(document);
            for (QTextTable *table : tables)
                Tables::shape(table, Tables::room(document));
            cursor.endEditBlock();
        }
        return true;
    }
    // Files copied in a file manager.
    if (data->hasUrls()) {
        QStringList files;
        const QList<QUrl> urls = data->urls();
        for (const QUrl &url : urls)
            if (url.isLocalFile())
                files << url.toLocalFile();
        if (!files.isEmpty() && files.size() == urls.size() && attach(files) > 0)
            return true;
    }
    // A picture itself (not the one some programs send along with text
    // that says the same).
    if (data->hasImage() && (!data->hasText() || (data->hasHtml() && data->html().contains(QLatin1String("<img"), Qt::CaseInsensitive)))) {
        const QString name = QStringLiteral("Pasted Graphic.png");
        const QString id = Attachments::keep(qvariant_cast<QImage>(data->imageData()), name);
        if (!id.isEmpty()) {
            put({id}, {name});
            return true;
        }
    }
    return false;
}
