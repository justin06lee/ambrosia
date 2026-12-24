#include "app.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"
#include "shadow.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QClipboard>
#include <QDateTime>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDir>
#include <QFile>
#include <QFont>
#include <QGuiApplication>
#include <QMarginsF>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPalette>
#include <QPdfWriter>
#include <QQmlEngine>
#include <QSaveFile>
#include <QStyleHints>
#include <QTimer>
#include <QUrl>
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
}

App::~App()
{
    clearDockIcon();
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

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || QGuiApplication::platformName() == QLatin1String("offscreen"))
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("Activity Monitor: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window, bool inspector)
{
    if (m_options.grab.isEmpty() || m_grabbed || inspector != (m_options.inspect >= 0))
        return;
    m_grabbed = true;
    // After the second reading (a second in), so the rates are there.
    QTimer::singleShot(1800, window, [this, window] {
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

void App::copy(const QString &text)
{
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

bool App::saveTextFile(const QUrl &url, const QString &text)
{
    const QString path = url.isLocalFile() ? url.toLocalFile() : url.toString();
    if (path.isEmpty())
        return false;
    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text))
        return false;
    const QByteArray payload = text.toUtf8();
    if (file.write(payload) != payload.size()) {
        file.cancelWriting();
        return false;
    }
    return file.commit();
}

bool App::makePrintPdf(const QString &title, const QString &subtitle, const QStringList &headers, const QVariantList &rows, const QUrl &target, const QSizeF &paper) const
{
    const QString path = target.isLocalFile() ? target.toLocalFile() : target.toString();
    if (path.isEmpty())
        return false;

    const qreal pw = (std::isfinite(paper.width()) && paper.width() > 72 && paper.width() <= 14400) ? paper.width() : 612.0;
    const qreal ph = (std::isfinite(paper.height()) && paper.height() > 72 && paper.height() <= 14400) ? paper.height() : 792.0;
    const QString tmpPath = path + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);

    {
        QPdfWriter pdf(tmpPath);
        pdf.setResolution(72);
        pdf.setPageSize(QPageSize(QSizeF(pw, ph), QPageSize::Point));
        pdf.setPageMargins(QMarginsF(0, 0, 0, 0), QPageLayout::Point);
        const QString heading = title.trimmed().isEmpty() ? QStringLiteral("Activity Monitor") : title.trimmed();
        pdf.setTitle(heading);

        QPainter painter(&pdf);
        if (!painter.isActive()) {
            QFile::remove(tmpPath);
            return false;
        }
        painter.setRenderHint(QPainter::Antialiasing, true);

        auto makeFont = [](const QString &fam, qreal pt, QFont::Weight w = QFont::Normal) {
            QFont f(fam);
            f.setPointSizeF(pt);
            f.setWeight(w);
            return f;
        };

        const qreal margin = 40.0;
        const QRectF area(margin, margin, pw - 2.0 * margin, ph - 2.0 * margin);
        const int colCount = qMax(1, headers.size());
        QList<qreal> colWidths;
        colWidths.reserve(colCount);
        if (colCount == 1) {
            colWidths << area.width();
        } else {
            const qreal nameW = qMin<qreal>(area.width() * 0.34, 210.0);
            const qreal otherW = (area.width() - nameW) / qreal(colCount - 1);
            colWidths << nameW;
            for (int c = 1; c < colCount; ++c)
                colWidths << otherW;
        }

        const QFont titleFont = makeFont(QStringLiteral("Inter"), 13.0, QFont::DemiBold);
        const QFont subFont = makeFont(QStringLiteral("Inter"), 8.5);
        const QFont headerFont = makeFont(QStringLiteral("Inter"), 8.0, QFont::DemiBold);
        const QFont rowFont = makeFont(QStringLiteral("Inter"), 8.0);
        const QString stamp = QDateTime::currentDateTime().toString(QStringLiteral("MMM d, yyyy HH:mm"));

        auto drawTableHeader = [&](qreal &y, bool fullBanner) {
            if (fullBanner) {
                painter.setFont(titleFont);
                painter.setPen(QColor(QStringLiteral("#111111")));
                painter.drawText(QRectF(area.left(), y, area.width() - 120.0, 18.0), Qt::AlignLeft | Qt::AlignVCenter, heading);
                painter.setFont(subFont);
                painter.setPen(QColor(QStringLiteral("#6e6e73")));
                painter.drawText(QRectF(area.left(), y, area.width(), 18.0), Qt::AlignRight | Qt::AlignVCenter, stamp);
                y += 18.0;
                if (!subtitle.trimmed().isEmpty()) {
                    painter.setFont(subFont);
                    painter.setPen(QColor(QStringLiteral("#6e6e73")));
                    painter.drawText(QRectF(area.left(), y, area.width(), 14.0), Qt::AlignLeft | Qt::AlignVCenter, subtitle.trimmed());
                    y += 16.0;
                } else {
                    y += 4.0;
                }
            }
            const qreal hdrH = 18.0;
            painter.fillRect(QRectF(area.left(), y, area.width(), hdrH), QColor(QStringLiteral("#f2f2f7")));
            painter.setPen(QPen(QColor(QStringLiteral("#d2d2d7")), 0.75));
            painter.drawLine(QPointF(area.left(), y + hdrH), QPointF(area.right(), y + hdrH));
            painter.setFont(headerFont);
            painter.setPen(QColor(QStringLiteral("#3a3a3c")));
            qreal x = area.left();
            for (int c = 0; c < headers.size(); ++c) {
                const qreal w = colWidths[c];
                const Qt::Alignment align = (c == 0) ? (Qt::AlignLeft | Qt::AlignVCenter) : (Qt::AlignRight | Qt::AlignVCenter);
                const QString label = painter.fontMetrics().elidedText(headers[c], Qt::ElideRight, int(qMax<qreal>(8.0, w - 8.0)));
                painter.drawText(QRectF(x + 4.0, y, w - 8.0, hdrH), align, label);
                x += w;
            }
            y += hdrH + 2.0;
        };

        qreal y = area.top();
        drawTableHeader(y, true);

        const qreal rowH = 15.0;
        painter.setFont(rowFont);
        for (int r = 0; r < rows.size(); ++r) {
            if (y + rowH > area.bottom()) {
                pdf.newPage();
                y = area.top();
                drawTableHeader(y, false);
                painter.setFont(rowFont);
            }
            if ((r % 2) == 1)
                painter.fillRect(QRectF(area.left(), y, area.width(), rowH), QColor(QStringLiteral("#fafafa")));
            const QStringList cells = rows[r].toStringList();
            painter.setPen(QColor(QStringLiteral("#1d1d1f")));
            qreal x = area.left();
            for (int c = 0; c < colCount; ++c) {
                const qreal w = colWidths[c];
                const QString val = c < cells.size() ? cells[c] : QString();
                const Qt::Alignment align = (c == 0) ? (Qt::AlignLeft | Qt::AlignVCenter) : (Qt::AlignRight | Qt::AlignVCenter);
                const QString elided = painter.fontMetrics().elidedText(val, Qt::ElideRight, int(qMax<qreal>(8.0, w - 8.0)));
                painter.drawText(QRectF(x + 4.0, y, w - 8.0, rowH), align, elided);
                x += w;
            }
            y += rowH;
        }
        painter.end();
    }

    if (std::rename(QFile::encodeName(tmpPath).constData(), QFile::encodeName(path).constData()) != 0) {
        QFile::remove(tmpPath);
        return false;
    }
    return true;
}

void App::reveal(const QString &path)
{
    if (path.isEmpty())
        return;
    QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.FileManager1"), QStringLiteral("/org/freedesktop/FileManager1"),
                                                       QStringLiteral("org.freedesktop.FileManager1"), QStringLiteral("ShowItems"));
    call << QStringList{QUrl::fromLocalFile(path).toString()} << QString();
    QDBusConnection::sessionBus().asyncCall(call);
}

void App::Show(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
}

void App::SetDockIcon(const QString &mode)
{
    Q_EMIT dockIconRequested(mode);
}

static QString dockIconFilePath()
{
    const QString runtime = qEnvironmentVariable("XDG_RUNTIME_DIR");
    if (runtime.isEmpty())
        return {};
    return QDir(runtime).filePath(QStringLiteral("ambrosia-activity-dock.json"));
}

void App::updateDockIcon(const QString &json)
{
    if (!m_options.grab.isEmpty())
        return;
    const QString path = dockIconFilePath();
    if (path.isEmpty())
        return;
    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text))
        return;
    const QByteArray payload = json.toUtf8();
    if (file.write(payload) != payload.size()) {
        file.cancelWriting();
        return;
    }
    file.commit();
}

void App::clearDockIcon()
{
    const QString path = dockIconFilePath();
    if (!path.isEmpty())
        QFile::remove(path);
}
