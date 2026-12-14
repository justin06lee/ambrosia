#include "app.h"
#include "../../kit/placing.h"
#include "../../kit/recents.h"
#include "../../kit/resume.h"
#include "../../kit/alert.h"
#include "edits.h"
#include "info.h"
#include "shadow.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QBuffer>
#include <QClipboard>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImageReader>
#include <QImageWriter>
#include <QPdfDocument>
#include <QSaveFile>
#include <QMimeDatabase>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPainterPath>
#include <QPdfWriter>
#include <QPalette>
#include <QProcess>
#include <QQmlEngine>
#include <QStandardPaths>
#include <QStyleHints>
#include <QThreadPool>
#include <QTimer>
#include <QTransform>

#include <cmath>
#include <cstdio>

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    connect(qGuiApp, &QGuiApplication::paletteChanged, this, &App::appearanceChanged);
}

App *App::create(QQmlEngine *engine, QJSEngine *)
{
    // Kept for what is raised from here (the alert of a failed export).
    s_instance->m_engine = engine;
    return s_instance;
}

bool App::dark() const
{
    if (!m_options.appearance.isEmpty())
        return m_options.appearance == QLatin1String("dark");
    return QGuiApplication::styleHints()->colorScheme() == Qt::ColorScheme::Dark;
}

QColor App::accent() const
{
    if (!m_options.appearance.isEmpty())
        return {};
    return QGuiApplication::palette().color(QPalette::Active, QPalette::Highlight);
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || QGuiApplication::platformName() == QLatin1String("offscreen"))
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow->create())
        qWarning("Preview: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    // A second and a half later the pages have been drawn (they are drawn
    // off the main thread) and a search has gone through them.
    QTimer::singleShot(1500, window, [this, window] {
        window->grabWindow().save(m_options.grab);
        QGuiApplication::quit();
    });
}

void App::activate(QQuickWindow *window)
{
    if (window->visibility() == QWindow::Minimized)
        window->showNormal();
    KWindowSystem::activateWindow(window);
}

void App::copy(const QString &text)
{
    QGuiApplication::clipboard()->setText(text);
}

void App::copyPicture(const QUrl &file, int quarterTurns, const QRectF &part)
{
    QImage picture = Edits::read(file.toLocalFile());
    if (picture.isNull())
        return;
    if (quarterTurns % 4 != 0)
        picture = picture.transformed(QTransform().rotate(90 * (quarterTurns % 4)));
    const QRect chosen = part.toAlignedRect().intersected(picture.rect());
    if (!part.isEmpty() && !chosen.isEmpty())
        picture = picture.copy(chosen);
    QGuiApplication::clipboard()->setImage(picture);
}

// One of Tools' changes: the picture as it stands, turned as it shows,
// changed, and kept as the changed one.
bool App::change(const QUrl &file, int quarterTurns, const std::function<QImage(const QImage &)> &how)
{
    const QString path = file.toLocalFile();
    QImage picture = Edits::read(path);
    if (picture.isNull())
        return false;
    if (quarterTurns % 4 != 0)
        picture = picture.transformed(QTransform().rotate(90 * (quarterTurns % 4)));
    const QImage changed = how(picture);
    if (changed.isNull())
        return false;
    Edits::set(path, changed);
    ++m_revision;
    Q_EMIT pictureChanged();
    return true;
}

bool App::crop(const QUrl &file, int quarterTurns, const QRectF &part)
{
    return change(file, quarterTurns, [&](const QImage &picture) {
        const QRect chosen = part.toAlignedRect().intersected(picture.rect());
        return chosen.isEmpty() ? QImage() : picture.copy(chosen);
    });
}

bool App::resize(const QUrl &file, int quarterTurns, int width, int height)
{
    if (width < 1 || height < 1 || width > 30000 || height > 30000)
        return false;
    return change(file, quarterTurns, [&](const QImage &picture) {
        QImage sized = picture.scaled(width, height, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
        sized.setDotsPerMeterX(picture.dotsPerMeterX());
        sized.setDotsPerMeterY(picture.dotsPerMeterY());
        return sized;
    });
}

bool App::flip(const QUrl &file, int quarterTurns, bool sideways)
{
    return change(file, quarterTurns, [&](const QImage &picture) {
        return picture.transformed(QTransform().scale(sideways ? -1 : 1, sideways ? 1 : -1));
    });
}

bool App::draw(const QUrl &file, int quarterTurns, const QVariantList &marks, const QString &family)
{
    if (marks.isEmpty())
        return false;
    return change(file, quarterTurns, [&](const QImage &picture) {
        // (A painter needs a picture of whole colors: one of a palette,
        // or of grays alone, becomes one.)
        QImage drawn = picture.convertToFormat(picture.hasAlphaChannel() ? QImage::Format_ARGB32_Premultiplied : QImage::Format_RGB32);
        drawn.setDotsPerMeterX(picture.dotsPerMeterX());
        drawn.setDotsPerMeterY(picture.dotsPerMeterY());
        QPainter painter(&drawn);
        painter.setRenderHints(QPainter::Antialiasing | QPainter::TextAntialiasing | QPainter::SmoothPixmapTransform);
        for (const QVariant &each : marks) {
            const QVariantMap mark = each.toMap();
            const QString kind = mark.value(QStringLiteral("kind")).toString();
            const QColor color(mark.value(QStringLiteral("color")).toString());
            const qreal width = mark.value(QStringLiteral("width")).toDouble();
            const auto number = [&mark](const char *key) { return mark.value(QLatin1String(key)).toDouble(); };
            painter.setPen(QPen(color, width, Qt::SolidLine, Qt::RoundCap, kind == QLatin1String("rect") ? Qt::MiterJoin : Qt::RoundJoin));
            painter.setBrush(Qt::NoBrush);
            if (kind == QLatin1String("line")) {
                painter.drawLine(QPointF(number("x1"), number("y1")), QPointF(number("x2"), number("y2")));
            } else if (kind == QLatin1String("arrow")) {
                // markup.mjs head(): the head as long as four widths and
                // six more, the line stopping inside it.
                const QPointF from(number("x1"), number("y1")), tip(number("x2"), number("y2"));
                const qreal length = qMax(1.0, std::hypot(tip.x() - from.x(), tip.y() - from.y()));
                const QPointF unit = (tip - from) / length;
                const qreal reach = qMin(width * 4 + 6, length), half = reach * 0.45;
                const QPointF back = tip - unit * reach, across(-unit.y(), unit.x());
                painter.drawLine(from, tip - unit * reach * 0.8);
                painter.setPen(Qt::NoPen);
                painter.setBrush(color);
                painter.drawPolygon(QPolygonF({tip, back + across * half, back - across * half}));
            } else if (kind == QLatin1String("rect") || kind == QLatin1String("round") || kind == QLatin1String("oval")) {
                const QRectF box(number("x"), number("y"), number("w"), number("h"));
                const QString fill = mark.value(QStringLiteral("fill")).toString();
                if (!fill.isEmpty())
                    painter.setBrush(QColor(fill));
                if (kind == QLatin1String("oval")) {
                    painter.drawEllipse(box);
                } else if (kind == QLatin1String("round")) {
                    const qreal radius = qMin(box.width(), box.height()) * 0.2;
                    painter.drawRoundedRect(box, radius, radius);
                } else {
                    painter.drawRect(box);
                }
            } else if (kind == QLatin1String("sketch")) {
                // Through its points' midpoints, as markup.mjs outline().
                const QVariantList points = mark.value(QStringLiteral("points")).toList();
                const auto at = [&points](int n) { return QPointF(points.value(2 * n).toDouble(), points.value(2 * n + 1).toDouble()); };
                const int count = points.size() / 2;
                if (count < 1)
                    continue;
                QPainterPath path(at(0));
                if (count == 1)
                    path.lineTo(at(0) + QPointF(0.01, 0));
                for (int n = 1; n + 1 < count; ++n)
                    path.quadTo(at(n), (at(n) + at(n + 1)) / 2);
                if (count > 1)
                    path.lineTo(at(count - 1));
                painter.drawPath(path);
            } else if (kind == QLatin1String("text")) {
                QFont font(family);
                font.setPixelSize(qMax(1, qRound(number("size"))));
                painter.setFont(font);
                QTextOption wrap;
                wrap.setWrapMode(QTextOption::WrapAtWordBoundaryOrAnywhere);
                painter.drawText(QRectF(number("x"), number("y"), number("w"), 1e6), mark.value(QStringLiteral("text")).toString(), wrap);
            }
        }
        painter.end();
        return drawn;
    });
}

bool App::edited(const QUrl &file) const
{
    return Edits::has(file.toLocalFile());
}

QUrl App::shownAs(const QUrl &file) const
{
    return file.isLocalFile() ? Edits::shownAs(file.toLocalFile()) : file;
}

bool App::undo(const QUrl &file)
{
    if (!Edits::undo(file.toLocalFile()))
        return false;
    ++m_revision;
    Q_EMIT pictureChanged();
    return true;
}

void App::revert(const QUrl &file)
{
    Edits::drop(file.toLocalFile());
    ++m_revision;
    Q_EMIT pictureChanged();
}

bool App::save(const QUrl &file, int quarterTurns)
{
    const QString path = file.toLocalFile();
    const int turns = ((quarterTurns % 4) + 4) % 4;
    const bool changed = Edits::has(path);
    if (!changed && turns == 0)
        return true;
    auto fail = [&](const QString &why) {
        const QString heading = QStringLiteral("The document “%1” could not be saved.").arg(QFileInfo(path).fileName());
        if (!kitAlert(m_engine, QStringLiteral("Preview"), {{QStringLiteral("icon"), QStringLiteral("org.ambrosia.preview")}, {QStringLiteral("heading"), heading}, {QStringLiteral("detail"), why}}))
            qWarning("Preview: %s %s", qPrintable(heading), qPrintable(why));
        return false;
    };
    auto done = [&] {
        Edits::drop(path);
        Edits::touch(path);
        ++m_revision;
        Q_EMIT pictureChanged();
        return true;
    };
    QImageReader kind(path);
    const QByteArray format = kind.format();
    const QFileInfo info(path);
    // A JPEG that was only turned: its compressed blocks turned as they
    // are, nothing unpacked and the camera's notes kept. Not one a camera
    // marked mirrored (the turn would go the other way), nor one whose
    // sides aren't whole blocks (jpegtran says no: -perfect).
    if (!changed && format == "jpeg" && !(kind.transformation() & (QImageIOHandler::TransformationMirror | QImageIOHandler::TransformationFlip))) {
        const QString made = info.absolutePath() + QStringLiteral("/.") + info.fileName() + QStringLiteral(".turning");
        QFile::remove(made);
        const bool turned = QProcess::execute(QStringLiteral("jpegtran"), {QStringLiteral("-rotate"), QString::number(90 * turns), QStringLiteral("-copy"), QStringLiteral("all"),
                                                                           QStringLiteral("-perfect"), QStringLiteral("-outfile"), made, path}) == 0
            && QFileInfo(made).size() > 0;
        if (turned) {
            QFile::setPermissions(made, QFile::permissions(path));
            if (::rename(QFile::encodeName(made).constData(), QFile::encodeName(path).constData()) == 0)
                return done();
        }
        QFile::remove(made);
    }
    if (!QImageWriter::supportedImageFormats().contains(format))
        return fail(QStringLiteral("Preview can’t write this kind of file. Choose File ▸ Export… to save it as another kind."));
    QString why;
    QImage picture = Edits::read(path, &why);
    if (picture.isNull())
        return fail(why);
    if (turns != 0)
        picture = picture.transformed(QTransform().rotate(90 * turns));
    QSaveFile out(path);
    if (!out.open(QIODevice::WriteOnly))
        return fail(out.errorString());
    QImageWriter writer(&out, format);
    if (format == "jpeg")
        writer.setQuality(92);
    if (!writer.write(picture)) {
        const QString said = writer.errorString();
        out.cancelWriting();
        return fail(said);
    }
    if (!out.commit())
        return fail(out.errorString());
    return done();
}

bool App::isPdf(const QUrl &file) const
{
    return QMimeDatabase().mimeTypeForFile(file.toLocalFile()).inherits(QStringLiteral("application/pdf"));
}

bool App::picturesPdf(const QVariantList &files, const QUrl &target, const QSizeF &paper) const
{
    if (files.isEmpty() || paper.isEmpty())
        return false;
    const bool sideways = paper.width() > paper.height();
    QPdfWriter writer(target.toLocalFile());
    writer.setCreator(QStringLiteral("Preview"));
    writer.setResolution(300);
    writer.setPageSize(QPageSize(sideways ? paper.transposed() : paper, QPageSize::Point, QString(), QPageSize::ExactMatch));
    writer.setPageOrientation(sideways ? QPageLayout::Landscape : QPageLayout::Portrait);
    writer.setPageMargins(QMarginsF(18, 18, 18, 18), QPageLayout::Point);
    QPainter painter;
    bool first = true;
    for (const QVariant &each : files) {
        const QImage picture = Edits::read(each.toUrl().toLocalFile());
        if (picture.isNull())
            continue;
        if (first) {
            if (!painter.begin(&writer))
                return false;
            painter.setRenderHint(QPainter::SmoothPixmapTransform);
        } else {
            writer.newPage();
        }
        first = false;
        const QRectF page(0, 0, writer.width(), writer.height());
        const QSizeF fitted = QSizeF(picture.size()).scaled(page.size(), Qt::KeepAspectRatio);
        painter.drawImage(QRectF(QPointF((page.width() - fitted.width()) / 2, (page.height() - fitted.height()) / 2), fitted), picture);
    }
    if (first)
        return false;
    painter.end();
    return true;
}

QStringList App::exportFormats() const
{
    QStringList formats;
    const QList<QByteArray> known = QImageWriter::supportedImageFormats();
    for (const char *format : {"jpeg", "png", "tiff"}) {
        if (known.contains(format))
            formats << QString::fromLatin1(format);
    }
    return formats;
}

namespace {
// What Export writes: the picture as it is shown, or the PDF's page drawn
// at `dpi` to the inch. Null with the reason in `why`.
QImage exportPicture(const QString &from, bool fromPdf, int page, int quarterTurns, int dpi, QString *why)
{
    QImage picture;
    if (fromPdf) {
        QPdfDocument document;
        if (document.load(from) != QPdfDocument::Error::None || page < 0 || page >= document.pageCount()) {
            *why = QStringLiteral("The PDF couldn’t be read.");
            return {};
        }
        const QSizeF points = document.pagePointSize(page);
        const QSize pixels = (points * dpi / 72.0).toSize();
        const QImage drawn = document.render(page, pixels);
        if (drawn.isNull()) {
            *why = QStringLiteral("The page couldn’t be drawn.");
            return {};
        }
        // A page is paper: white under what it leaves bare.
        picture = QImage(pixels, QImage::Format_RGB32);
        picture.fill(Qt::white);
        QPainter painter(&picture);
        painter.drawImage(0, 0, drawn);
        painter.end();
        picture.setDotsPerMeterX(qRound(dpi / 0.0254));
        picture.setDotsPerMeterY(qRound(dpi / 0.0254));
    } else {
        picture = Edits::read(from, why);
        if (picture.isNull())
            return {};
    }
    if (quarterTurns % 4 != 0)
        picture = picture.transformed(QTransform().rotate(90 * (quarterTurns % 4)));
    return picture;
}

// The picture written as a jpeg, png or tiff, by what the Export sheet
// chose: `quality` (0 to 1, a JPEG's), `alpha` (false: a PNG or TIFF with
// nothing see-through) and `compression` ("lzw", a TIFF's).
bool writePicture(QIODevice *to, QImage picture, const QString &format, const QVariantMap &options, QString *why)
{
    const bool flat = format == QLatin1String("jpeg") || !options.value(QStringLiteral("alpha"), true).toBool();
    if (flat && picture.hasAlphaChannel()) {
        // No see-through: white under it, as a Mac's.
        QImage ground(picture.size(), QImage::Format_RGB32);
        ground.fill(Qt::white);
        QPainter painter(&ground);
        painter.drawImage(0, 0, picture);
        painter.end();
        ground.setDotsPerMeterX(picture.dotsPerMeterX());
        ground.setDotsPerMeterY(picture.dotsPerMeterY());
        picture = ground;
    }
    QImageWriter writer(to, format.toLatin1());
    if (format == QLatin1String("jpeg"))
        writer.setQuality(qBound(0, qRound(options.value(QStringLiteral("quality"), 0.85).toDouble() * 100), 100));
    else if (format == QLatin1String("tiff"))
        writer.setCompression(options.value(QStringLiteral("compression")).toString() == QLatin1String("lzw") ? 1 : 0);
    if (!writer.write(picture)) {
        *why = writer.errorString();
        return false;
    }
    return true;
}

int exportDpi(const QVariantMap &options)
{
    return qBound(18, options.value(QStringLiteral("resolution"), 150).toInt(), 1200);
}
}

bool App::exportAs(const QUrl &source, int page, int quarterTurns, const QUrl &target, const QString &format, const QVariantMap &options)
{
    const QString from = source.toLocalFile(), to = target.toLocalFile();
    auto fail = [&](const QString &why) {
        const QString heading = QStringLiteral("The document “%1” could not be exported.").arg(QFileInfo(from).fileName());
        if (!kitAlert(m_engine, QStringLiteral("Preview"), {{QStringLiteral("icon"), QStringLiteral("org.ambrosia.preview")}, {QStringLiteral("heading"), heading}, {QStringLiteral("detail"), why}}))
            qWarning("Preview: %s %s", qPrintable(heading), qPrintable(why));
        return false;
    };
    const bool fromPdf = isPdf(source);
    if (fromPdf && format == QLatin1String("pdf")) {
        if (QFileInfo(from) == QFileInfo(to))
            return true;
        QFile::remove(to);
        return QFile::copy(from, to) ? true : fail(QStringLiteral("The file couldn’t be written there."));
    }
    QString why;
    const QImage picture = exportPicture(from, fromPdf, page, quarterTurns, exportDpi(options), &why);
    if (picture.isNull())
        return fail(why);

    if (format == QLatin1String("pdf")) {
        // One page the picture's own size: a point a pixel unless the
        // picture says how many it has to the inch.
        const qreal dpi = picture.dotsPerMeterX() > 0 ? picture.dotsPerMeterX() * 0.0254 : 72.0;
        const qreal scale = dpi > 20 && dpi < 2400 ? 72.0 / dpi : 1.0;
        const QSizeF points = QSizeF(picture.size()) * scale;
        QPdfWriter writer(to);
        writer.setCreator(QStringLiteral("Preview"));
        writer.setResolution(300);
        writer.setPageSize(QPageSize(points, QPageSize::Point, QString(), QPageSize::ExactMatch));
        writer.setPageMargins(QMarginsF(0, 0, 0, 0), QPageLayout::Point);
        QPainter painter;
        if (!painter.begin(&writer))
            return fail(QStringLiteral("The file couldn’t be written there."));
        painter.setRenderHint(QPainter::SmoothPixmapTransform);
        painter.drawImage(QRectF(0, 0, writer.width(), writer.height()), picture);
        painter.end();
        return true;
    }
    QSaveFile file(to);
    if (!file.open(QIODevice::WriteOnly))
        return fail(file.errorString());
    if (!writePicture(&file, picture, format, options, &why)) {
        file.cancelWriting();
        return fail(why);
    }
    return file.commit() ? true : fail(file.errorString());
}

bool App::hasAlpha(const QUrl &file) const
{
    if (Edits::has(file.toLocalFile()))
        return Edits::read(file.toLocalFile()).hasAlphaChannel();
    QImageReader reader(file.toLocalFile());
    const QImage::Format format = reader.imageFormat();
    if (format != QImage::Format_Invalid)
        return QImage(1, 1, format).hasAlphaChannel();
    // A kind that can't say without being read.
    return reader.read().hasAlphaChannel();
}

// The size Export's file would have: the picture is read (or the page
// drawn) once for the sheet and kept while only the choices change, and
// written into memory on another thread; the newest asking is the one
// that is answered for.
int App::measureExport(const QUrl &source, int page, int quarterTurns, const QString &format, const QVariantMap &options)
{
    const int asked = ++m_measure;
    if (format == QLatin1String("pdf"))
        return asked;
    const QString from = source.toLocalFile();
    const bool fromPdf = isPdf(source);
    const int dpi = exportDpi(options);
    const QString key = QStringLiteral("%1|%2|%3|%4|%5").arg(from).arg(page).arg(quarterTurns).arg(fromPdf ? dpi : 0).arg(Edits::revision(from));
    auto held = m_measured;
    QThreadPool::globalInstance()->start([this, asked, from, fromPdf, page, quarterTurns, dpi, key, format, options, held]() {
        QImage picture;
        {
            QMutexLocker lock(&held->lock);
            // Asked again while this one waited: nothing to work out.
            if (asked != m_measure.load())
                return;
            if (held->key != key) {
                QString why;
                held->picture = exportPicture(from, fromPdf, page, quarterTurns, dpi, &why);
                held->key = key;
            }
            picture = held->picture;
        }
        qint64 bytes = -1;
        if (!picture.isNull()) {
            QBuffer buffer;
            buffer.open(QIODevice::WriteOnly);
            QString why;
            if (writePicture(&buffer, picture, format, options, &why))
                bytes = buffer.size();
        }
        QMetaObject::invokeMethod(this, [this, asked, bytes]() {
            if (asked == m_measure)
                Q_EMIT exportMeasured(asked, bytes);
        }, Qt::QueuedConnection);
    });
    return asked;
}

void App::forgetExport()
{
    ++m_measure;
    auto held = m_measured;
    QThreadPool::globalInstance()->start([held]() {
        QMutexLocker lock(&held->lock);
        held->picture = QImage();
        held->key.clear();
    });
}

QSize App::imageSize(const QUrl &file) const
{
    if (Edits::has(file.toLocalFile()))
        return Edits::read(file.toLocalFile()).size();
    QImageReader reader(file.toLocalFile());
    reader.setAutoTransform(true);
    QSize size = reader.size();
    if (!size.isValid()) {
        // A format that can't say without being read.
        size = reader.read().size();
        return size;
    }
    if (reader.transformation() & QImageIOHandler::TransformationRotate90)
        size.transpose();
    return size;
}

QVariantList App::info(const QUrl &file) const
{
    return Info::picture(file.toLocalFile());
}

QVariantList App::moreInfo(const QUrl &file) const
{
    return Info::pictureMore(file.toLocalFile());
}

QString App::name(const QUrl &file) const
{
    return file.fileName();
}

QString App::frameFor(const QString &file) const
{
    return file.isEmpty() || !m_options.grab.isEmpty() ? QString() : kitFrameName(file);
}

bool App::leaving() const
{
    return m_options.grab.isEmpty() && kitKeeping();
}

void App::keep(const QStringList &files) const
{
    kitKeepWindow(QStringLiteral("preview"), files);
}

QVariantList App::takeKept() const
{
    QVariantList windows;
    if (!m_options.grab.isEmpty())
        return windows;
    const QList<QStringList> kept = kitTakeKept(QStringLiteral("preview"));
    for (const QStringList &files : kept)
        windows.append(QVariant(files));
    return windows;
}

QVariantList App::recents() const
{
    return kitRecentRows(QStringLiteral("preview"));
}

// (The first of them ends up first in the menu; ten are kept.)
void App::noteRecent(const QStringList &files)
{
    if (!m_options.grab.isEmpty())
        return;
    for (int i = qMin<int>(files.size(), 10) - 1; i >= 0; --i)
        kitNoteRecent(QStringLiteral("preview"), QUrl(files.at(i)));
    Q_EMIT recentsChanged();
}

void App::clearRecents()
{
    kitClearRecents(QStringLiteral("preview"));
    Q_EMIT recentsChanged();
}

void App::chooseFiles()
{
    if (m_choosing)
        return;
    m_choosing = true;
    QStringList patterns{QStringLiteral("*.pdf")};
    const QList<QByteArray> formats = QImageReader::supportedImageFormats();
    for (const QByteArray &format : formats) {
        if (format != "pdf")
            patterns << QStringLiteral("*.") + QString::fromLatin1(format);
    }
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Open"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setNameFilter(QStringLiteral("Pictures and PDFs (%1)").arg(patterns.join(QLatin1Char(' '))));
    const QStringList pictures = QStandardPaths::standardLocations(QStandardPaths::PicturesLocation);
    if (!pictures.isEmpty())
        dialog->setDirectory(pictures.first());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        m_choosing = false;
        QStringList chosen;
        if (result == QDialog::Accepted) {
            const QList<QUrl> urls = dialog->selectedUrls();
            for (const QUrl &url : urls)
                chosen << url.toString();
        }
        if (chosen.isEmpty())
            Q_EMIT chooseCancelled();
        else
            Q_EMIT openRequested(chosen);
    });
    dialog->open();
}

QString App::relocate(const QUrl &from, const QUrl &to) const
{
    const QString src = from.isLocalFile() ? from.toLocalFile() : from.toString();
    const QString dst = to.isLocalFile() ? to.toLocalFile() : to.toString();
    if (src.isEmpty() || dst.isEmpty())
        return QStringLiteral("Invalid path.");
    if (QDir::cleanPath(src) == QDir::cleanPath(dst))
        return {};
    const QFileInfo srcInfo(src);
    if (!srcInfo.exists())
        return QStringLiteral("The original file could not be found.");
    if (QFileInfo::exists(dst) && !QFile::remove(dst))
        return QStringLiteral("Could not replace existing file.");
    if (QFile::rename(src, dst))
        return {};
    if (srcInfo.isFile() && QFile::copy(src, dst)) {
        QFile::remove(src);
        return {};
    }
    return QStringLiteral("The document could not be moved or renamed.");
}

QStringList App::urls(const QStringList &arguments)
{
    QStringList urls;
    for (const QString &argument : arguments) {
        const QUrl given(argument);
        if (given.isValid() && !given.scheme().isEmpty() && given.scheme().size() > 1)
            urls << given.toString();
        else
            urls << QUrl::fromLocalFile(QFileInfo(argument).absoluteFilePath()).toString();
    }
    return urls;
}

void App::Open(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    if (files.isEmpty())
        chooseFiles();
    else
        Q_EMIT openRequested(files);
}
