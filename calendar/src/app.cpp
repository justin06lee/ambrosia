#include "app.h"
#include "../../kit/clock.h"
#include "../../kit/highlight.h"
#include "../../kit/share.h"
#include "../../kit/titlebar.h"
#include "../../kit/zones.h"
#include "shadow.h"

#include "../../kit/kwin_compat.h"

#include <QClipboard>
#include <QDate>
#include <QDateTime>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QFont>
#include <QFontMetricsF>
#include <QGuiApplication>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPalette>
#include <QPdfWriter>
#include <QProcess>
#include <QQmlEngine>
#include <QRandomGenerator>
#include <QSaveFile>
#include <QStandardPaths>
#include <QStringDecoder>
#include <QStyleHints>
#include <QTimer>
#include <QUuid>

#include <cmath>
#include <cstdio>

App *App::s_instance = nullptr;

QUrl App::calendarIcon() const
{
    static const QString path = QStringLiteral("/usr/share/icons/Ambrosia/apps/scalable/org.ambrosia.calendar.svg");
    return QFileInfo::exists(path) ? QUrl::fromLocalFile(path) : QUrl();
}

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    kitWatchPalette(this, [this] { emit appearanceChanged(); });
    kitWatchHighlight(this, [this] { emit appearanceChanged(); });
    kitWatchClock(this, [this] { emit clockChanged(); });
    // Reminders' lists: where Reminders keeps them. Its directory says
    // when a list is made, renamed or removed, which is how they are
    // saved; several changes that come together are told of once.
    QString dataDir = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (dataDir.isEmpty())
        dataDir = QDir::homePath() + QStringLiteral("/.local/share");
    m_reminders = !options.reminders.isEmpty() ? options.reminders
                : options.apart ? QString()
                : dataDir + QStringLiteral("/ambrosia/reminders");
    m_settled.setSingleShot(true);
    m_settled.setInterval(250);
    connect(&m_settled, &QTimer::timeout, this, &App::remindersChanged);
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [this] {
        watchReminders();
        m_settled.start();
    });
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, this, [this] {
        watchReminders();
        m_settled.start();
    });
    watchReminders();
}

void App::watchReminders()
{
    if (m_reminders.isEmpty())
        return;
    const QString parentDir = QFileInfo(m_reminders).absolutePath();
    if (!parentDir.isEmpty() && QDir(parentDir).exists() && !m_watcher.directories().contains(parentDir))
        m_watcher.addPath(parentDir);
    if (!QDir(m_reminders).exists())
        return;
    if (!m_watcher.directories().contains(m_reminders))
        m_watcher.addPath(m_reminders);
    const QFileInfoList files = QDir(m_reminders).entryInfoList({QStringLiteral("*.ics")}, QDir::Files | QDir::Readable, QDir::Name);
    QStringList wanted;
    wanted.reserve(files.size());
    for (const QFileInfo &info : files) {
        if (info.isFile() && !info.fileName().startsWith(QLatin1Char('.')))
            wanted.append(info.absoluteFilePath());
    }
    const QStringList current = m_watcher.files();
    for (const QString &p : current) {
        if (!wanted.contains(p))
            m_watcher.removePath(p);
    }
    for (const QString &p : wanted) {
        if (!current.contains(p))
            m_watcher.addPath(p);
    }
}

App *App::create(QQmlEngine *, QJSEngine *)
{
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

QString App::highlightColor() const
{
    if (!m_options.appearance.isEmpty())
        return QStringLiteral("auto");
    return kitHighlightColor();
}

bool App::differentiateWithoutColor() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitDifferentiateWithoutColor();
}

bool App::reduceMotion() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitReduceMotion();
}

bool App::increaseContrast() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitIncreaseContrast();
}

bool App::showBorders() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitShowBorders();
}

bool App::reduceTransparency() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitReduceTransparency();
}

bool App::wallpaperTint() const
{
    return kitWallpaperTint();
}

QString App::wallpaperColor() const
{
    return kitWallpaperColor(dark());
}

void App::titleBarDoubleClick(QQuickWindow *window) const
{
    kitTitleBarDoubleClick(window);
}

void App::offerWindowMenu(int localX, int localY) const
{
    kitOfferWindowMenu(localX, localY);
}

bool App::offscreen() const
{
    return QGuiApplication::platformName() == QLatin1String("offscreen");
}

bool App::hour24() const
{
    return kitClock24();
}

int App::firstWeekday() const
{
    return kitFirstWeekday();
}

bool App::dayFirst() const
{
    return kitDayFirst();
}

QString App::shortDate(const QString &day) const
{
    const QDate date = QDate::fromString(day, Qt::ISODate);
    return date.isValid() ? kitFormatShortDate(date) : day;
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || offscreen())
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("Calendar: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    QTimer::singleShot(kitGrabDelayMs(900), window, [this, window] {
        window->grabWindow().save(m_options.grab);
        QGuiApplication::quit();
    });
}

void App::activate(QQuickWindow *window)
{
    if (!window)
        return;
    if (window->visibility() == QWindow::Minimized)
        window->showNormal();
    window->show();
    window->raise();
    window->requestActivate();
    KWindowSystem::activateWindow(window);
}

QVariantMap App::readFile(const QUrl &file) const
{
    const QString path = file.isLocalFile() ? file.toLocalFile()
        : (file.scheme().isEmpty() ? file.toString() : QString());
    const QFileInfo info(path);
    const QString displayName = info.fileName().isEmpty() ? path : info.fileName();
    if (path.isEmpty() || !info.isFile())
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("The file “%1” could not be read.").arg(displayName)}};
    constexpr qint64 maxBytes = 16 * 1024 * 1024;
    if (info.size() == 0)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("The file “%1” is empty. No events have been added to your Calendar.").arg(displayName)}};
    if (info.size() > maxBytes)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("The file “%1” is too large for Calendar to read.").arg(displayName)}};
    QFile source(path);
    if (!source.open(QIODevice::ReadOnly))
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("The file “%1” could not be read.").arg(displayName)}};
    const QByteArray raw = source.read(maxBytes + 1);
    if (raw.size() > maxBytes)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("The file “%1” is too large for Calendar to read.").arg(displayName)}};
    const auto marked = QStringConverter::encodingForData(raw);
    const bool isWideBom = marked.has_value()
        && (*marked == QStringConverter::Utf16 || *marked == QStringConverter::Utf16LE
            || *marked == QStringConverter::Utf16BE || *marked == QStringConverter::Utf32
            || *marked == QStringConverter::Utf32LE || *marked == QStringConverter::Utf32BE);
    if (raw.contains('\0') && !isWideBom)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("“%1” isn’t a valid calendar file. No events have been added to your Calendar.").arg(displayName)}};
    QStringDecoder decoder(marked.value_or(QStringConverter::Utf8));
    QString text = decoder.decode(raw);
    if (decoder.hasError()) {
        if (isWideBom)
            return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("“%1” isn’t a valid calendar file. No events have been added to your Calendar.").arg(displayName)}};
        text = QString::fromLatin1(raw);
    }
    if (text.contains(QChar(0)))
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("“%1” isn’t a valid calendar file. No events have been added to your Calendar.").arg(displayName)}};
    return {{QStringLiteral("ok"), true}, {QStringLiteral("name"), info.completeBaseName()}, {QStringLiteral("text"), text}};
}

void App::exportTo(QQuickWindow *window, const QString &name, const QString &text)
{
    // (A name with nothing in it that a file's can't have.)
    QString plain = name.trimmed();
    plain.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char('\\'), QLatin1Char('-')).replace(QLatin1Char(':'), QLatin1Char('-'));
    if (plain.isEmpty())
        plain = QStringLiteral("Calendar");
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Export"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    dialog->setFileMode(QFileDialog::AnyFile);
    dialog->setNameFilter(QStringLiteral("Calendar files (*.ics)"));
    dialog->setDefaultSuffix(QStringLiteral("ics"));
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    dialog->setDirectory(docs.isEmpty() ? QDir::homePath() : docs);
    dialog->selectFile(plain + QStringLiteral(".ics"));
    connect(dialog, &QFileDialog::fileSelected, this, [this, text](const QString &path) {
        if (!writeFile(path, text))
            Q_EMIT exportFailed();
    });
    // Over the window it is asked from.
    if (window) {
        dialog->winId();
        if (QWindow *handle = dialog->windowHandle())
            handle->setTransientParent(window);
    }
    dialog->open();
}

bool App::writeFile(const QString &path, const QString &text) const
{
    if (path.isEmpty())
        return false;
    QSaveFile target(path);
    if (!target.open(QIODevice::WriteOnly))
        return false;
    const QByteArray bytes = text.toUtf8();
    if (target.write(bytes) != bytes.size()) {
        target.cancelWriting();
        return false;
    }
    return target.commit();
}

void App::exportArchive(QQuickWindow *window, const QString &name, const QVariantList &calendars)
{
    QString plain = name.trimmed();
    plain.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char('\\'), QLatin1Char('-')).replace(QLatin1Char(':'), QLatin1Char('-'));
    if (plain.isEmpty())
        plain = QStringLiteral("Calendar ") + QDate::currentDate().toString(Qt::ISODate);
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Export Calendar Archive"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    dialog->setFileMode(QFileDialog::AnyFile);
    dialog->setNameFilter(QStringLiteral("Calendar Archive (*.icbu)"));
    dialog->setDefaultSuffix(QStringLiteral("icbu"));
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    dialog->setDirectory(docs.isEmpty() ? QDir::homePath() : docs);
    dialog->selectFile(plain + QStringLiteral(".icbu"));
    connect(dialog, &QFileDialog::fileSelected, this, [this, calendars](const QString &path) {
        if (!writeArchive(path, calendars))
            Q_EMIT exportFailed();
    });
    if (window) {
        dialog->winId();
        if (QWindow *handle = dialog->windowHandle())
            handle->setTransientParent(window);
    }
    dialog->open();
}

bool App::writeArchive(const QString &path, const QVariantList &calendars) const
{
    if (path.isEmpty())
        return false;
    QString bundle = path;
    if (!bundle.endsWith(QStringLiteral(".icbu"), Qt::CaseInsensitive))
        bundle += QStringLiteral(".icbu");
    const QFileInfo bundleInfo(bundle);
    const QDir parent = bundleInfo.dir();
    if (!parent.exists() && !QDir().mkpath(parent.absolutePath()))
        return false;
    // Stage into a sibling temp bundle and swap atomically so an existing backup
    // is never destroyed if writing fails halfway.
    QString staging;
    for (int tries = 0; tries < 20 && staging.isEmpty(); ++tries) {
        const QString name = QStringLiteral(".%1.%2.tmp").arg(bundleInfo.fileName(), QString::number(QRandomGenerator::global()->generate(), 36));
        if (parent.mkdir(name))
            staging = parent.filePath(name);
    }
    if (staging.isEmpty())
        return false;
    auto cleanup = [&staging] { QDir(staging).removeRecursively(); };
    const QString calDirPath = staging + QStringLiteral("/Calendars");
    if (!QDir().mkpath(calDirPath)) {
        cleanup();
        return false;
    }

    QJsonArray manifestCals;
    int written = 0;
    for (int i = 0; i < calendars.size(); ++i) {
        const QVariantMap entry = calendars.at(i).toMap();
        QString id = entry.value(QStringLiteral("id")).toString().trimmed();
        id.remove(QChar(0));
        id.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char('\\'), QLatin1Char('-')).replace(QLatin1Char(':'), QLatin1Char('-'));
        if (id.isEmpty() || id.startsWith(QLatin1Char('.')))
            id = QStringLiteral("calendar-%1").arg(i + 1);
        const QString fileName = id + QStringLiteral(".ics");
        const QString text = entry.value(QStringLiteral("text")).toString();
        if (!writeFile(calDirPath + QLatin1Char('/') + fileName, text)) {
            cleanup();
            return false;
        }
        QJsonObject obj;
        obj.insert(QStringLiteral("id"), id);
        obj.insert(QStringLiteral("name"), entry.value(QStringLiteral("name")).toString());
        obj.insert(QStringLiteral("color"), entry.value(QStringLiteral("color")).toString());
        obj.insert(QStringLiteral("file"), QStringLiteral("Calendars/") + fileName);
        manifestCals.append(obj);
        ++written;
    }

    const QString createdIso = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);
    const QString plist = QStringLiteral(
        "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        "<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n"
        "<plist version=\"1.0\">\n"
        "<dict>\n"
        "\t<key>CalendarArchiveVersion</key>\n"
        "\t<integer>1</integer>\n"
        "\t<key>CreatedDate</key>\n"
        "\t<date>%1</date>\n"
        "\t<key>Generator</key>\n"
        "\t<string>Ambrosia Calendar</string>\n"
        "\t<key>CalendarCount</key>\n"
        "\t<integer>%2</integer>\n"
        "</dict>\n"
        "</plist>\n").arg(createdIso).arg(written);
    if (!writeFile(staging + QStringLiteral("/Info.plist"), plist)) {
        cleanup();
        return false;
    }

    QJsonObject manifest;
    manifest.insert(QStringLiteral("version"), 1);
    manifest.insert(QStringLiteral("created"), createdIso);
    manifest.insert(QStringLiteral("generator"), QStringLiteral("Ambrosia Calendar"));
    manifest.insert(QStringLiteral("calendars"), manifestCals);
    if (!writeFile(staging + QStringLiteral("/manifest.json"),
                   QString::fromUtf8(QJsonDocument(manifest).toJson(QJsonDocument::Indented)))) {
        cleanup();
        return false;
    }

    QString backup;
    if (bundleInfo.exists() || bundleInfo.isSymLink()) {
        backup = staging + QStringLiteral(".old");
        if (!QDir().rename(bundle, backup)) {
            cleanup();
            return false;
        }
    }
    if (!QDir().rename(staging, bundle)) {
        if (!backup.isEmpty())
            QDir().rename(backup, bundle);
        cleanup();
        return false;
    }
    if (!backup.isEmpty())
        QDir(backup).removeRecursively();
    return true;
}

QVariantList App::readArchive(const QUrl &dir) const
{
    QVariantList result;
    const QString base = dir.isLocalFile() ? dir.toLocalFile() : dir.toString();
    if (base.isEmpty())
        return result;
    const QDir calsDir(QDir(base).exists(QStringLiteral("Calendars")) ? (base + QStringLiteral("/Calendars")) : base);
    const QFileInfoList files = calsDir.entryInfoList({QStringLiteral("*.ics")}, QDir::Files | QDir::Readable, QDir::Name);
    for (const QFileInfo &info : files) {
        const QVariantMap item = readFile(QUrl::fromLocalFile(info.absoluteFilePath()));
        if (!item.isEmpty())
            result.append(item);
    }
    return result;
}

bool App::makePrintPdf(const QVariantMap &model, const QUrl &target, const QSizeF &paper) const
{
    const QString dest = target.isLocalFile() ? target.toLocalFile() : target.toString();
    if (dest.isEmpty())
        return false;

    const QSizeF pagePts = (std::isfinite(paper.width()) && std::isfinite(paper.height())
                            && paper.width() > 72 && paper.height() > 72
                            && paper.width() <= 14400 && paper.height() <= 14400)
        ? paper : QSizeF(612.0, 792.0);
    const QString tmpDest = dest + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    {
    QPdfWriter writer(tmpDest);
    // 72 DPI gives an exact 1:1 typographic point coordinate system where both
    // geometry and QFont point sizes match 1:1 with sharp vector PDF output.
    writer.setResolution(72);
    writer.setTitle(model.value(QStringLiteral("title"), QStringLiteral("Calendar")).toString());
    writer.setCreator(QStringLiteral("Ambrosia Calendar"));
    writer.setPageLayout(QPageLayout(QPageSize(pagePts, QPageSize::Point),
                                     QPageLayout::Portrait, QMarginsF(0, 0, 0, 0)));

    QPainter painter(&writer);
    if (!painter.isActive()) {
        QFile::remove(tmpDest);
        return false;
    }
    painter.setRenderHint(QPainter::Antialiasing, true);
    painter.setRenderHint(QPainter::TextAntialiasing, true);

    auto makeFont = [](qreal pt, QFont::Weight weight = QFont::Normal) {
        QFont f(QStringLiteral("Inter"));
        f.setPointSizeF(pt);
        f.setWeight(weight);
        return f;
    };

    const qreal W = pagePts.width();
    const qreal H = pagePts.height();
    const qreal margin = 28.0;
    const QRectF body(margin, margin, W - margin * 2.0, H - margin * 2.0);

    const QString view = model.value(QStringLiteral("view"), QStringLiteral("month")).toString();
    const QString title = model.value(QStringLiteral("title"), QStringLiteral("Calendar")).toString();
    const QString today = model.value(QStringLiteral("today")).toString();
    const QString printedAt = kitFormatShortDateTime(QDateTime::currentDateTime());

    auto drawHeaderFooter = [&](int pageNum) {
        painter.fillRect(QRectF(0, 0, W, H), Qt::white);
        painter.setFont(makeFont(18.0, QFont::Bold));
        painter.setPen(QColor(QStringLiteral("#111111")));
        painter.drawText(QRectF(body.left(), body.top(), body.width() - 120.0, 26.0),
                         Qt::AlignLeft | Qt::AlignVCenter, title);

        painter.setFont(makeFont(9.0));
        painter.setPen(QColor(QStringLiteral("#777777")));
        painter.drawText(QRectF(body.right() - 140.0, body.top(), 140.0, 26.0),
                         Qt::AlignRight | Qt::AlignVCenter,
                         pageNum > 1 ? QStringLiteral("Page %1").arg(pageNum) : QStringLiteral("Calendar"));

        painter.setPen(QPen(QColor(QStringLiteral("#d8d8d8")), 0.6));
        painter.drawLine(QPointF(body.left(), body.top() + 30.0), QPointF(body.right(), body.top() + 30.0));

        painter.setFont(makeFont(8.0));
        painter.setPen(QColor(QStringLiteral("#888888")));
        painter.drawText(QRectF(body.left(), H - margin + 6.0, body.width(), 14.0),
                         Qt::AlignRight | Qt::AlignVCenter,
                         QStringLiteral("Printed %1").arg(printedAt));
    };

    if (view == QLatin1String("month")) {
        drawHeaderFooter(1);
        const bool showWeeks = model.value(QStringLiteral("weekNumbers")).toBool();
        const QVariantList weekdays = model.value(QStringLiteral("weekdays")).toList();
        const QVariantList weeks = model.value(QStringLiteral("weeks")).toList();
        const QVariantList weekNums = model.value(QStringLiteral("weekNums")).toList();
        const QVariantMap byDay = model.value(QStringLiteral("byDay")).toMap();
        const QString focusMonth = model.value(QStringLiteral("day")).toString().left(7);

        const qreal gutterW = showWeeks ? 22.0 : 0.0;
        const qreal gridTop = body.top() + 38.0;
        const qreal wdH = 18.0;
        const qreal cellTop = gridTop + wdH;
        const qreal gridW = body.width() - gutterW;
        const qreal gridH = body.bottom() - cellTop - 8.0;
        const int rows = qMax(1, static_cast<int>(weeks.size()));
        const qreal colW = gridW / 7.0;
        const qreal rowH = gridH / rows;

        // Weekday names
        painter.setFont(makeFont(9.0, QFont::DemiBold));
        for (int c = 0; c < 7; ++c) {
            const QString wd = c < weekdays.size() ? weekdays.at(c).toString() : QString();
            painter.setPen(QColor(QStringLiteral("#555555")));
            painter.drawText(QRectF(body.left() + gutterW + c * colW, gridTop, colW - 4.0, wdH),
                             Qt::AlignRight | Qt::AlignVCenter, wd);
        }

        // Grid cells
        for (int r = 0; r < rows; ++r) {
            const QVariantList rowDays = weeks.at(r).toList();
            const qreal y = cellTop + r * rowH;

            if (showWeeks && r < weekNums.size()) {
                painter.setFont(makeFont(7.5));
                painter.setPen(QColor(QStringLiteral("#999999")));
                painter.drawText(QRectF(body.left(), y + 4.0, gutterW - 4.0, 14.0),
                                 Qt::AlignRight | Qt::AlignTop,
                                 QString::number(weekNums.at(r).toInt()));
            }

            for (int c = 0; c < 7 && c < rowDays.size(); ++c) {
                const QString iso = rowDays.at(c).toString();
                const qreal x = body.left() + gutterW + c * colW;
                const QRectF cell(x, y, colW, rowH);
                const bool inMonth = iso.startsWith(focusMonth);
                const bool isToday = iso == today;

                if (!inMonth)
                    painter.fillRect(cell, QColor(QStringLiteral("#fafafa")));
                painter.setBrush(Qt::NoBrush);
                painter.setPen(QPen(QColor(QStringLiteral("#dcdcdc")), 0.5));
                painter.drawRect(cell);

                const QDate d = QDate::fromString(iso, Qt::ISODate);
                const QString num = d.isValid() ? QString::number(d.day()) : iso.right(2);
                const QRectF badge(cell.right() - 20.0, cell.top() + 3.0, 16.0, 16.0);
                if (isToday) {
                    painter.setBrush(QColor(QStringLiteral("#ff3b30")));
                    painter.setPen(Qt::NoPen);
                    painter.drawEllipse(badge);
                    painter.setPen(Qt::white);
                } else {
                    painter.setPen(inMonth ? QColor(QStringLiteral("#222222")) : QColor(QStringLiteral("#aaaaaa")));
                }
                painter.setFont(makeFont(8.5, isToday ? QFont::Bold : QFont::Medium));
                painter.drawText(badge, Qt::AlignCenter, num);

                const QVariantList dayEvents = byDay.value(iso).toList();
                const qreal evStartY = cell.top() + 21.0;
                const qreal lineH = 11.5;
                const int maxLines = qMax(0, static_cast<int>((cell.height() - 24.0) / lineH));
                const QFont evFont = makeFont(7.2);
                const QFontMetricsF fm(evFont);
                painter.setFont(evFont);

                for (int i = 0; i < dayEvents.size() && i < maxLines; ++i) {
                    const qreal ey = evStartY + i * lineH;
                    if (i == maxLines - 1 && dayEvents.size() > maxLines) {
                        painter.setPen(QColor(QStringLiteral("#777777")));
                        painter.drawText(QRectF(cell.left() + 4.0, ey, cell.width() - 8.0, lineH),
                                         Qt::AlignLeft | Qt::AlignVCenter,
                                         QStringLiteral("+%1 more").arg(dayEvents.size() - i));
                        break;
                    }
                    const QVariantMap ev = dayEvents.at(i).toMap();
                    const QColor col(ev.value(QStringLiteral("color"), QStringLiteral("#007aff")).toString());
                    const bool allDay = ev.value(QStringLiteral("allDay")).toBool();
                    const QString label = (allDay ? QString() : (ev.value(QStringLiteral("time")).toString() + QLatin1Char(' ')))
                                        + ev.value(QStringLiteral("title")).toString();
                    if (allDay) {
                        QColor pill = col;
                        pill.setAlpha(45);
                        painter.setBrush(pill);
                        painter.setPen(Qt::NoPen);
                        painter.drawRoundedRect(QRectF(cell.left() + 2.5, ey + 0.5, cell.width() - 5.0, lineH - 1.5), 2.5, 2.5);
                        painter.setPen(col.darker(150));
                        painter.drawText(QRectF(cell.left() + 5.0, ey, cell.width() - 10.0, lineH),
                                         Qt::AlignLeft | Qt::AlignVCenter,
                                         fm.elidedText(label, Qt::ElideRight, cell.width() - 10.0));
                    } else {
                        painter.setBrush(col);
                        painter.setPen(Qt::NoPen);
                        painter.drawEllipse(QRectF(cell.left() + 4.0, ey + 3.5, 4.0, 4.0));
                        painter.setPen(QColor(QStringLiteral("#222222")));
                        painter.drawText(QRectF(cell.left() + 10.5, ey, cell.width() - 13.0, lineH),
                                         Qt::AlignLeft | Qt::AlignVCenter,
                                         fm.elidedText(label, Qt::ElideRight, cell.width() - 13.0));
                    }
                }
            }
        }
    } else if (view == QLatin1String("year")) {
        drawHeaderFooter(1);
        const int year = model.value(QStringLiteral("year")).toInt();
        const int firstWd = model.value(QStringLiteral("firstWeekday")).toInt();
        const QVariantMap busy = model.value(QStringLiteral("busy")).toMap();
        const qreal gridTop = body.top() + 42.0;
        const qreal cols = 3.0;
        const qreal rows = 4.0;
        const qreal gapX = 18.0;
        const qreal gapY = 16.0;
        const qreal mW = (body.width() - gapX * (cols - 1)) / cols;
        const qreal mH = (body.bottom() - gridTop - gapY * (rows - 1) - 8.0) / rows;
        const QStringList wdInitials = {
            QStringLiteral("S"), QStringLiteral("M"), QStringLiteral("T"),
            QStringLiteral("W"), QStringLiteral("T"), QStringLiteral("F"), QStringLiteral("S")
        };

        for (int mo = 1; mo <= 12; ++mo) {
            const int r = (mo - 1) / 3;
            const int c = (mo - 1) % 3;
            const qreal mx = body.left() + c * (mW + gapX);
            const qreal my = gridTop + r * (mH + gapY);

            painter.setFont(makeFont(10.0, QFont::Bold));
            painter.setPen(QColor(QStringLiteral("#ff3b30")));
            painter.drawText(QRectF(mx, my, mW, 15.0), Qt::AlignLeft | Qt::AlignVCenter, QLocale().monthName(mo));

            const qreal cellW = mW / 7.0;
            const qreal cellH = (mH - 28.0) / 6.0;
            painter.setFont(makeFont(7.0, QFont::DemiBold));
            painter.setPen(QColor(QStringLiteral("#888888")));
            for (int w = 0; w < 7; ++w) {
                painter.drawText(QRectF(mx + w * cellW, my + 15.0, cellW, 11.0),
                                 Qt::AlignCenter, wdInitials.at((firstWd + w) % 7));
            }

            const QDate first(year, mo, 1);
            const int offset = ((first.dayOfWeek() % 7) - firstWd + 7) % 7;
            const int days = first.daysInMonth();
            for (int d = 1; d <= days; ++d) {
                const int idx = offset + d - 1;
                const int dr = idx / 7;
                const int dc = idx % 7;
                const QDate cur(year, mo, d);
                const QString iso = cur.toString(Qt::ISODate);
                const QRectF cr(mx + dc * cellW, my + 27.0 + dr * cellH, cellW, cellH);
                const bool isToday = iso == today;
                if (isToday) {
                    const qreal s = qMin(cellW, cellH) - 1.0;
                    painter.setBrush(QColor(QStringLiteral("#ff3b30")));
                    painter.setPen(Qt::NoPen);
                    painter.drawEllipse(QRectF(cr.center().x() - s / 2.0, cr.center().y() - s / 2.0, s, s));
                    painter.setPen(Qt::white);
                } else if (busy.contains(iso)) {
                    painter.setBrush(QColor(QStringLiteral("#eef4ff")));
                    painter.setPen(Qt::NoPen);
                    painter.drawRoundedRect(cr.adjusted(1.5, 1.0, -1.5, -1.0), 3.0, 3.0);
                    painter.setPen(QColor(QStringLiteral("#111111")));
                } else {
                    painter.setPen(QColor(QStringLiteral("#333333")));
                }
                painter.setFont(makeFont(7.5, (isToday || busy.contains(iso)) ? QFont::Bold : QFont::Normal));
                painter.drawText(cr, Qt::AlignCenter, QString::number(d));
            }
        }
    } else {

    // Day or Week schedule/agenda view with automatic pagination
    int pageNum = 1;
    drawHeaderFooter(pageNum);
    qreal y = body.top() + 42.0;
    const QVariantList sections = model.value(QStringLiteral("sections")).toList();
    if (sections.isEmpty()) {
        painter.setFont(makeFont(11.0));
        painter.setPen(QColor(QStringLiteral("#777777")));
        painter.drawText(QRectF(body.left(), y + 12.0, body.width(), 24.0),
                         Qt::AlignLeft | Qt::AlignVCenter, QStringLiteral("No events in this period."));
    } else {

    auto ensureSpace = [&](qreal needed) {
        if (y + needed > body.bottom() - 10.0) {
            writer.newPage();
            ++pageNum;
            drawHeaderFooter(pageNum);
            y = body.top() + 42.0;
        }
    };

    for (const QVariant &secVar : sections) {
        const QVariantMap sec = secVar.toMap();
        const QVariantList items = sec.value(QStringLiteral("events")).toList();
        ensureSpace(26.0 + (items.isEmpty() ? 18.0 : 34.0));

        painter.setFont(makeFont(11.0, QFont::Bold));
        painter.setPen(QColor(QStringLiteral("#111111")));
        painter.drawText(QRectF(body.left(), y, body.width(), 18.0),
                         Qt::AlignLeft | Qt::AlignVCenter, sec.value(QStringLiteral("heading")).toString());
        y += 20.0;
        painter.setPen(QPen(QColor(QStringLiteral("#e4e4e4")), 0.6));
        painter.drawLine(QPointF(body.left(), y), QPointF(body.right(), y));
        y += 6.0;

        if (items.isEmpty()) {
            painter.setFont(makeFont(9.5));
            painter.setPen(QColor(QStringLiteral("#888888")));
            painter.drawText(QRectF(body.left() + 8.0, y, body.width() - 8.0, 16.0),
                             Qt::AlignLeft | Qt::AlignVCenter, QStringLiteral("No events"));
            y += 22.0;
            continue;
        }

        for (const QVariant &evVar : items) {
            const QVariantMap ev = evVar.toMap();
            const QString loc = ev.value(QStringLiteral("location")).toString();
            const qreal rowH = loc.isEmpty() ? 22.0 : 34.0;
            ensureSpace(rowH + 4.0);

            const QColor col(ev.value(QStringLiteral("color"), QStringLiteral("#007aff")).toString());
            painter.setBrush(col);
            painter.setPen(Qt::NoPen);
            painter.drawRoundedRect(QRectF(body.left() + 2.0, y + 2.0, 3.0, rowH - 5.0), 1.5, 1.5);

            painter.setFont(makeFont(9.0, QFont::Medium));
            painter.setPen(QColor(QStringLiteral("#555555")));
            painter.drawText(QRectF(body.left() + 12.0, y, 110.0, 16.0),
                             Qt::AlignLeft | Qt::AlignVCenter, ev.value(QStringLiteral("timeRange")).toString());

            painter.setFont(makeFont(10.0, QFont::DemiBold));
            painter.setPen(QColor(QStringLiteral("#111111")));
            painter.drawText(QRectF(body.left() + 128.0, y, body.width() - 220.0, 16.0),
                             Qt::AlignLeft | Qt::AlignVCenter, ev.value(QStringLiteral("title")).toString());

            painter.setFont(makeFont(8.5));
            painter.setPen(QColor(QStringLiteral("#777777")));
            painter.drawText(QRectF(body.right() - 90.0, y, 90.0, 16.0),
                             Qt::AlignRight | Qt::AlignVCenter, ev.value(QStringLiteral("calendar")).toString());

            if (!loc.isEmpty()) {
                painter.setFont(makeFont(8.5));
                painter.setPen(QColor(QStringLiteral("#666666")));
                painter.drawText(QRectF(body.left() + 128.0, y + 15.0, body.width() - 136.0, 14.0),
                                 Qt::AlignLeft | Qt::AlignVCenter, loc);
            }
            y += rowH + 4.0;
        }
        y += 8.0;
    }
    }
    }
    painter.end();
    }
    if (std::rename(QFile::encodeName(tmpDest).constData(), QFile::encodeName(dest).constData()) != 0) {
        QFile::remove(tmpDest);
        return false;
    }
    return true;
}

QString App::zoneHere() const
{
    return kitZoneHere();
}

double App::zoneOffset(const QString &name, double at) const
{
    return kitZoneOffset(name, at);
}

QVariantList App::reminderFiles() const
{
    QVariantList lists;
    if (m_reminders.isEmpty())
        return lists;
    const QFileInfoList files = QDir(m_reminders).entryInfoList({QStringLiteral("*.ics")}, QDir::Files | QDir::Readable, QDir::Name);
    for (const QFileInfo &info : files) {
        // (Sixteen megabytes: as Reminders' own largest.)
        if (!info.isFile() || info.size() > 16 * 1024 * 1024 || info.fileName().startsWith(QLatin1Char('.')))
            continue;
        QFile source(info.absoluteFilePath());
        if (!source.open(QIODevice::ReadOnly))
            continue;
        const QByteArray raw = source.read(16 * 1024 * 1024 + 1);
        if (raw.size() > 16 * 1024 * 1024)
            continue;
        lists.append(QVariantMap{
            {QStringLiteral("id"), info.completeBaseName()},
            {QStringLiteral("text"), QString::fromUtf8(raw)},
            {QStringLiteral("stamp"), info.lastModified().toMSecsSinceEpoch()},
        });
    }
    return lists;
}

bool App::writeReminders(const QString &id, const QString &text)
{
    // Safe single-component list name inside the Reminders data directory.
    if (m_reminders.isEmpty() || id.isEmpty() || id.contains(QLatin1Char('/')) || id.contains(QLatin1Char('\\')) || id.startsWith(QLatin1Char('.')) || text.isEmpty())
        return false;
    QDir dir(m_reminders);
    if (!dir.exists() && !dir.mkpath(QStringLiteral(".")))
        return false;
    if (!m_watcher.directories().contains(m_reminders))
        m_watcher.addPath(m_reminders);
    const QString path = m_reminders + QLatin1Char('/') + id + QStringLiteral(".ics");
    // Whole or not at all, as Reminders writes one.
    QSaveFile target(path);
    if (!target.open(QIODevice::WriteOnly))
        return false;
    const QByteArray bytes = text.toUtf8();
    if (target.write(bytes) != bytes.size()) {
        target.cancelWriting();
        return false;
    }
    return target.commit();
}

void App::openReminders() const
{
    if (!QProcess::startDetached(QStringLiteral("ambrosia-reminders"), {}))
        qWarning("Calendar: couldn’t open Reminders");
}

void App::openSettings(const QString &pane) const
{
    const QString clean = pane.trimmed();
    const QStringList args = (!clean.isEmpty() && !clean.startsWith(QLatin1Char('-')))
        ? QStringList{QStringLiteral("--pane"), clean}
        : QStringList{};
    if (!QProcess::startDetached(QStringLiteral("ambrosia-settings"), args))
        qWarning("Calendar: couldn’t open System Settings");
}

void App::openUrl(const QString &raw) const
{
    const QString trimmed = raw.trimmed();
    if (trimmed.isEmpty())
        return;
    const QUrl target = QUrl::fromUserInput(trimmed);
    static const QStringList allowed = {
        QStringLiteral("http"), QStringLiteral("https"), QStringLiteral("mailto"),
        QStringLiteral("tel"), QStringLiteral("webcal"), QStringLiteral("caldav"), QStringLiteral("geo"),
    };
    if (target.isValid() && allowed.contains(target.scheme().toLower()))
        QDesktopServices::openUrl(target);
}

void App::copyText(const QString &text) const
{
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

QString App::pasteText() const
{
    if (const QClipboard *cb = QGuiApplication::clipboard())
        return cb->text();
    return {};
}

QStringList App::contactVcards() const
{
    QStringList out;
    QString dataRoot = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (dataRoot.isEmpty())
        dataRoot = QDir::homePath() + QStringLiteral("/.local/share");
    const QStringList singleFiles = {
        dataRoot + QStringLiteral("/ambrosia/birthdays.vcf"),
        dataRoot + QStringLiteral("/ambrosia/contacts.vcf"),
    };
    auto slurpVcf = [&](const QString &path) {
        const QFileInfo fi(path);
        QFile f(path);
        if (fi.isFile() && fi.size() <= 4 * 1024 * 1024 && f.open(QIODevice::ReadOnly)) {
            const QByteArray raw = f.read(4 * 1024 * 1024 + 1);
            if (raw.size() <= 4 * 1024 * 1024)
                out.append(QString::fromUtf8(raw));
        }
    };
    for (const QString &path : singleFiles) {
        if (QFileInfo::exists(path))
            slurpVcf(path);
    }
    const QStringList dirs = {
        dataRoot + QStringLiteral("/ambrosia/contacts"),
        dataRoot + QStringLiteral("/contacts"),
        dataRoot + QStringLiteral("/kpeoplevcard"),
        dataRoot + QStringLiteral("/evolution/addressbook/system"),
    };
    int loadedFiles = 0;
    for (const QString &dirPath : dirs) {
        const QDir dir(dirPath);
        if (!dir.exists())
            continue;
        const QFileInfoList files = dir.entryInfoList({QStringLiteral("*.vcf")}, QDir::Files | QDir::Readable, QDir::Name);
        for (const QFileInfo &info : files) {
            if (loadedFiles >= 2000)
                break;
            slurpVcf(info.absoluteFilePath());
            ++loadedFiles;
        }
        if (loadedFiles >= 2000)
            break;
    }
    return out;
}

QVariantList App::read(const QStringList &paths) const
{
    QVariantList files;
    for (const QString &path : paths) {
        if (path.startsWith(QLatin1String("webcal://"), Qt::CaseInsensitive)
            || path.startsWith(QLatin1String("webcals://"), Qt::CaseInsensitive)) {
            files.append(QVariantMap{{QStringLiteral("subscribeUrl"), path}});
            continue;
        }
        const QUrl u = QUrl::fromUserInput(path, QDir::currentPath(), QUrl::AssumeLocalFile);
        if (!u.isLocalFile())
            continue;
        const QVariantMap file = readFile(QUrl::fromLocalFile(QFileInfo(u.toLocalFile()).absoluteFilePath()));
        if (!file.isEmpty())
            files.append(file);
    }
    return files;
}

QVariantList App::takeFiles()
{
    const QVariantList files = read(m_options.files);
    m_options.files.clear();
    return files;
}

void App::Show(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
    const QVariantList given = read(files);
    if (!given.isEmpty())
        Q_EMIT filesGiven(given);
}

void App::OpenNew(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
    Q_EMIT newEventRequested();
}

bool App::takeNewEvent()
{
    const bool v = m_options.newEvent;
    m_options.newEvent = false;
    return v;
}

void App::Go(const QString &day)
{
    Q_EMIT dayAsked(day);
}

void App::shareText(const QString &target, const QString &title, const QString &body) const
{
    kitShareText(target, title, body);
}
