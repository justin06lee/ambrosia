#include "app.h"
#include "../../kit/clock.h"
#include "../../kit/highlight.h"
#include "../../kit/share.h"
#include "../../kit/titlebar.h"
#include "shadow.h"

#include "../../kit/kwin_compat.h"

#include <QClipboard>
#include <QDate>
#include <QDateTime>
#include <QDesktopServices>
#include <QFile>
#include <QFileInfo>
#include <QFont>
#include <QFontMetricsF>
#include <QGuiApplication>
#include <QLocale>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPalette>
#include <QPdfWriter>
#include <QQmlEngine>
#include <QSaveFile>
#include <QStringDecoder>
#include <QStyleHints>
#include <QTimer>
#include <QUuid>

#include <cmath>
#include <cstdio>

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    kitWatchPalette(this, [this] { emit appearanceChanged(); });
    kitWatchHighlight(this, [this] { emit appearanceChanged(); });
    kitWatchClock(this, [this] { emit clockChanged(); });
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

bool App::dayFirst() const
{
    return kitDayFirst();
}

QString App::shortDate(const QString &day) const
{
    const QDate date = QDate::fromString(day, Qt::ISODate);
    return date.isValid() ? kitFormatShortDate(date) : day;
}

void App::copyText(const QString &text)
{
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

QString App::clipboardText() const
{
    const QClipboard *cb = QGuiApplication::clipboard();
    return cb ? cb->text() : QString();
}

void App::openUrl(const QString &url) const
{
    const QString trimmed = url.trimmed();
    if (trimmed.isEmpty())
        return;
    const QUrl parsed = QUrl::fromUserInput(trimmed);
    static const QStringList allowed = {
        QStringLiteral("http"), QStringLiteral("https"), QStringLiteral("mailto"),
        QStringLiteral("tel"), QStringLiteral("webcal"), QStringLiteral("geo"),
    };
    if (parsed.isValid() && allowed.contains(parsed.scheme().toLower()))
        QDesktopServices::openUrl(parsed);
}

bool App::makePrintPdf(const QVariantMap &model, const QUrl &target, const QSizeF &paper) const
{
    const QString dest = target.isLocalFile() ? target.toLocalFile()
        : (target.scheme().isEmpty() ? target.toString() : QString());
    if (dest.isEmpty())
        return false;

    const QSizeF pagePts = (std::isfinite(paper.width()) && std::isfinite(paper.height())
                            && paper.width() > 72 && paper.height() > 72
                            && paper.width() <= 14400 && paper.height() <= 14400)
        ? paper : QSizeF(612.0, 792.0);
    const QString tmpDest = dest + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    {
    QPdfWriter writer(tmpDest);
    writer.setResolution(72);
    const QString title = model.value(QStringLiteral("title"), QStringLiteral("Reminders")).toString();
    writer.setTitle(title);
    writer.setCreator(QStringLiteral("Ambrosia Reminders"));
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
    const qreal margin = 32.0;
    const QRectF body(margin, margin, W - margin * 2.0, H - margin * 2.0);
    const QColor accent(model.value(QStringLiteral("color"), QStringLiteral("#007aff")).toString());
    const QString printedAt = kitFormatShortDateTime(QDateTime::currentDateTime());

    int pageNum = 1;
    auto drawHeaderFooter = [&](int num) {
        painter.fillRect(QRectF(0, 0, W, H), Qt::white);
        painter.setFont(makeFont(18.0, QFont::Bold));
        painter.setPen(accent.isValid() ? accent : QColor(QStringLiteral("#007aff")));
        painter.drawText(QRectF(body.left(), body.top(), body.width() - 100.0, 26.0),
                         Qt::AlignLeft | Qt::AlignVCenter, title);

        painter.setFont(makeFont(9.0));
        painter.setPen(QColor(QStringLiteral("#777777")));
        painter.drawText(QRectF(body.right() - 100.0, body.top(), 100.0, 26.0),
                         Qt::AlignRight | Qt::AlignVCenter,
                         num > 1 ? QStringLiteral("Page %1").arg(num) : QStringLiteral("Reminders"));

        painter.setPen(QPen(QColor(QStringLiteral("#dcdcdc")), 0.6));
        painter.drawLine(QPointF(body.left(), body.top() + 30.0), QPointF(body.right(), body.top() + 30.0));

        painter.setFont(makeFont(8.0));
        painter.setPen(QColor(QStringLiteral("#888888")));
        painter.drawText(QRectF(body.left(), H - margin + 6.0, body.width(), 14.0),
                         Qt::AlignRight | Qt::AlignVCenter,
                         QStringLiteral("Printed %1").arg(printedAt));
    };

    drawHeaderFooter(pageNum);
    qreal y = body.top() + 40.0;

    auto ensureSpace = [&](qreal needed) {
        if (y + needed > body.bottom() - 8.0) {
            writer.newPage();
            ++pageNum;
            drawHeaderFooter(pageNum);
            y = body.top() + 40.0;
        }
    };

    const QVariantList sections = model.value(QStringLiteral("sections")).toList();
    bool drewAny = false;
    for (const QVariant &secVar : sections) {
        const QVariantMap sec = secVar.toMap();
        const QString heading = sec.value(QStringLiteral("heading")).toString();
        const QVariantList items = sec.value(QStringLiteral("items")).toList();
        if (items.isEmpty())
            continue;
        drewAny = true;

        if (!heading.isEmpty()) {
            ensureSpace(44.0);
            const QColor secColor(sec.value(QStringLiteral("color"), QStringLiteral("#222222")).toString());
            painter.setFont(makeFont(11.0, QFont::Bold));
            painter.setPen(secColor.isValid() ? secColor : QColor(QStringLiteral("#222222")));
            painter.drawText(QRectF(body.left(), y, body.width(), 18.0),
                             Qt::AlignLeft | Qt::AlignVCenter, heading);
            y += 22.0;
        }

        for (const QVariant &itVar : items) {
            const QVariantMap it = itVar.toMap();
            const QString itemTitle = it.value(QStringLiteral("title")).toString();
            const QString note = it.value(QStringLiteral("note")).toString();
            const QString info = it.value(QStringLiteral("info")).toString();
            const QString tags = it.value(QStringLiteral("tags")).toString();
            const bool completed = it.value(QStringLiteral("completed")).toBool();
            const bool flagged = it.value(QStringLiteral("flagged")).toBool();
            const bool late = it.value(QStringLiteral("late")).toBool();
            const int priority = it.value(QStringLiteral("priority")).toInt();
            const int depth = it.value(QStringLiteral("depth")).toInt();
            const QColor itemColor(it.value(QStringLiteral("color"), QStringLiteral("#007aff")).toString());

            const QString meta = (!info.isEmpty() && !tags.isEmpty()) ? (info + QStringLiteral("  ") + tags) : (info + tags);
            const qreal rowH = 18.0 + (note.isEmpty() ? 0.0 : 13.0) + (meta.isEmpty() ? 0.0 : 13.0) + 6.0;
            ensureSpace(rowH);

            const qreal indent = depth > 0 ? 22.0 : 0.0;
            const qreal cx = body.left() + indent;

            // Circular checkbox
            const QRectF circle(cx + 2.0, y + 2.5, 11.0, 11.0);
            if (completed) {
                painter.setBrush(itemColor.isValid() ? itemColor : QColor(QStringLiteral("#007aff")));
                painter.setPen(Qt::NoPen);
                painter.drawEllipse(circle);
                painter.setBrush(Qt::NoBrush);
                painter.setPen(QPen(Qt::white, 1.4, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
                painter.drawLine(QPointF(circle.left() + 3.0, circle.top() + 5.8),
                                 QPointF(circle.left() + 5.0, circle.top() + 7.8));
                painter.drawLine(QPointF(circle.left() + 5.0, circle.top() + 7.8),
                                 QPointF(circle.left() + 8.3, circle.top() + 3.6));
            } else {
                painter.setBrush(Qt::NoBrush);
                painter.setPen(QPen(QColor(QStringLiteral("#8e8e93")), 1.0));
                painter.drawEllipse(circle);
            }

            // Priority prefix + title
            QString prefix;
            if (priority >= 1 && priority <= 4) prefix = QStringLiteral("!!! ");
            else if (priority == 5) prefix = QStringLiteral("!! ");
            else if (priority >= 6 && priority <= 9) prefix = QStringLiteral("! ");

            const qreal tx = cx + 20.0;
            const qreal tw = body.right() - tx - (flagged ? 20.0 : 4.0);
            QFont titleFont = makeFont(10.0, QFont::Medium);
            if (completed)
                titleFont.setStrikeOut(true);
            painter.setFont(titleFont);
            const QFontMetricsF tfm(titleFont);
            qreal titleOffset = 0.0;
            if (!prefix.isEmpty()) {
                painter.setPen(itemColor.isValid() ? itemColor : QColor(QStringLiteral("#007aff")));
                painter.drawText(QRectF(tx, y, 24.0, 16.0), Qt::AlignLeft | Qt::AlignVCenter, prefix);
                titleOffset = tfm.horizontalAdvance(prefix);
            }
            painter.setPen(completed ? QColor(QStringLiteral("#8e8e93")) : QColor(QStringLiteral("#111111")));
            painter.drawText(QRectF(tx + titleOffset, y, qMax(20.0, tw - titleOffset), 16.0),
                             Qt::AlignLeft | Qt::AlignVCenter,
                             tfm.elidedText(itemTitle, Qt::ElideRight, qMax(20.0, tw - titleOffset)));

            // Flag badge
            if (flagged) {
                painter.setFont(makeFont(9.5, QFont::Bold));
                painter.setPen(QColor(QStringLiteral("#ff9500")));
                painter.drawText(QRectF(body.right() - 16.0, y, 16.0, 16.0), Qt::AlignCenter, QStringLiteral("⚑"));
            }

            qreal subY = y + 16.0;
            if (!note.isEmpty()) {
                const QFont nf = makeFont(8.5);
                const QFontMetricsF nfm(nf);
                painter.setFont(nf);
                painter.setPen(QColor(QStringLiteral("#666666")));
                painter.drawText(QRectF(tx, subY, tw, 13.0), Qt::AlignLeft | Qt::AlignVCenter,
                                 nfm.elidedText(note, Qt::ElideRight, tw));
                subY += 13.0;
            }
            if (!meta.isEmpty()) {
                const QFont mf = makeFont(8.2);
                const QFontMetricsF mfm(mf);
                painter.setFont(mf);
                painter.setPen(late ? QColor(QStringLiteral("#ff3b30")) : QColor(QStringLiteral("#888888")));
                painter.drawText(QRectF(tx, subY, tw, 13.0), Qt::AlignLeft | Qt::AlignVCenter,
                                 mfm.elidedText(meta, Qt::ElideRight, tw));
                subY += 13.0;
            }

            // Hairline row separator
            painter.setPen(QPen(QColor(QStringLiteral("#ececec")), 0.5));
            painter.drawLine(QPointF(tx, y + rowH - 2.0), QPointF(body.right(), y + rowH - 2.0));
            y += rowH;
        }
        y += 8.0;
    }

    if (!drewAny) {
        painter.setFont(makeFont(11.0));
        painter.setPen(QColor(QStringLiteral("#888888")));
        painter.drawText(QRectF(body.left(), y + 10.0, body.width(), 24.0),
                         Qt::AlignLeft | Qt::AlignVCenter, QStringLiteral("No Reminders"));
    }
    painter.end();
    }
    if (std::rename(QFile::encodeName(tmpDest).constData(), QFile::encodeName(dest).constData()) != 0) {
        QFile::remove(tmpDest);
        return false;
    }
    return true;
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || offscreen())
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("Reminders: KWin took no shadow for the window");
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

void App::Show(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
}

void App::OpenFiles(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
    QList<QUrl> urls;
    for (const QString &path : files) {
        if (!path.isEmpty())
            urls.append(QUrl::fromLocalFile(path));
    }
    if (!urls.isEmpty())
        Q_EMIT filesGiven(urls);
}

QList<QUrl> App::takeFiles()
{
    QList<QUrl> urls;
    for (const QString &path : std::as_const(m_options.files)) {
        if (!path.isEmpty())
            urls.append(QUrl::fromLocalFile(path));
    }
    m_options.files.clear();
    return urls;
}

void App::OpenNew(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
    Q_EMIT newReminderRequested();
}

bool App::takeNewReminder()
{
    const bool v = m_options.newReminder;
    m_options.newReminder = false;
    return v;
}

QVariantMap App::readIcsFile(const QUrl &url) const
{
    const QString path = url.isLocalFile() ? url.toLocalFile() : url.toString();
    const QFileInfo info(path);
    const QString displayName = info.fileName().isEmpty() ? path : info.fileName();
    constexpr qint64 maxBytes = 16 * 1024 * 1024;
    if (path.isEmpty() || !info.isFile())
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("The file “%1” could not be read.").arg(displayName)}};
    if (info.size() == 0)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("The file “%1” is empty and contains no reminders.").arg(displayName)}};
    if (info.size() > maxBytes)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("The file “%1” is too large for Reminders to read.").arg(displayName)}};
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("The file “%1” could not be read.").arg(displayName)}};
    const QByteArray raw = file.read(maxBytes + 1);
    if (raw.size() > maxBytes)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("The file “%1” is too large for Reminders to read.").arg(displayName)}};
    const auto marked = QStringConverter::encodingForData(raw);
    const bool isWideBom = marked.has_value()
        && (*marked == QStringConverter::Utf16 || *marked == QStringConverter::Utf16LE
            || *marked == QStringConverter::Utf16BE || *marked == QStringConverter::Utf32
            || *marked == QStringConverter::Utf32LE || *marked == QStringConverter::Utf32BE);
    if (raw.contains('\0') && !isWideBom)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("“%1” isn’t a valid reminders file.").arg(displayName)}};
    QStringDecoder decoder(marked.value_or(QStringConverter::Utf8));
    QString text = decoder.decode(raw);
    if (decoder.hasError()) {
        if (isWideBom)
            return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("“%1” isn’t a valid reminders file.").arg(displayName)}};
        text = QString::fromLatin1(raw);
    }
    if (text.contains(QChar(0)))
        return {{QStringLiteral("ok"), false}, {QStringLiteral("name"), displayName}, {QStringLiteral("error"), QStringLiteral("“%1” isn’t a valid reminders file.").arg(displayName)}};
    return {
        {QStringLiteral("ok"), true},
        {QStringLiteral("name"), info.completeBaseName()},
        {QStringLiteral("text"), text},
    };
}

bool App::writeIcsFile(const QUrl &url, const QString &text) const
{
    const QString path = url.isLocalFile() ? url.toLocalFile() : url.toString();
    if (path.isEmpty())
        return false;
    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text))
        return false;
    const QByteArray bytes = text.toUtf8();
    if (file.write(bytes) != bytes.size()) {
        file.cancelWriting();
        return false;
    }
    return file.commit();
}

void App::shareText(const QString &target, const QString &title, const QString &body) const
{
    kitShareText(target, title, body);
}
