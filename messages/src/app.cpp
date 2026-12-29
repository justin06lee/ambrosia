#include "app.h"
#include "../../kit/clock.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"
#include "shadow.h"
#include "../../kit/placing.h"

#include "../../kit/kwin_compat.h"

#include <QClipboard>
#include <QCoreApplication>
#include <QDateTime>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFont>
#include <QFontMetricsF>
#include <QGuiApplication>
#include <QImage>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPalette>
#include <QPdfWriter>
#include <QProcess>
#include <QQuickWindow>
#include <QSaveFile>
#include <QStandardPaths>
#include <QStyleHints>
#include <QTimer>
#include <QUrl>
#include <QUrlQuery>
#include <QUuid>
#include <QVariantMap>

#include <cmath>
#include <cstdio>

App *App::s_instance = nullptr;

App::App(const Options &options, QObject *parent)
    : QObject(parent)
    , m_options(options)
{
    s_instance = this;
    updateDark();
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::updateDark);
    kitWatchPalette(this, [this] { updateDark(); emit accentChanged(); });
    kitWatchHighlight(this, [this] { emit accentChanged(); });
    kitWatchClock(this, [this] { emit clockChanged(); });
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

QString App::version() const
{
    return QStringLiteral(MESSAGES_VERSION);
}

bool App::offscreen() const
{
    return QGuiApplication::platformName() == QLatin1String("offscreen");
}

void App::updateDark()
{
    bool next = false;
    if (m_options.appearance == QLatin1String("dark"))
        next = true;
    else if (m_options.appearance == QLatin1String("light"))
        next = false;
    else
        next = QGuiApplication::styleHints()->colorScheme() == Qt::ColorScheme::Dark;
    if (next != m_dark) {
        m_dark = next;
        Q_EMIT darkChanged();
    }
}

void App::decorate(QQuickWindow *window, int radius)
{
    MessagesShadow::install(window, radius);
}

void App::shown(QQuickWindow *window)
{
    if (!window) return;
    if (!m_options.grab.isEmpty()) {
        QTimer::singleShot(kitGrabDelayMs(320), window, [this, window] {
            finishGrab(window, m_options.grab);
        });
    }
}

void App::activate(QQuickWindow *window)
{
    if (!window) return;
    if (window->visibility() == QWindow::Minimized)
        window->showNormal();
    window->show();
    window->raise();
    window->requestActivate();
    KWindowSystem::activateWindow(window);
}

void App::finishGrab(QQuickWindow *window, const QString &path)
{
    if (!window) return;
    const QImage img = window->grabWindow();
    img.save(path);
    QCoreApplication::quit();
}

void App::copyText(const QString &text)
{
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

void App::openUrl(const QString &url)
{
    const QUrl parsed = QUrl::fromUserInput(url.trimmed());
    const QString scheme = parsed.scheme().toLower();
    if (parsed.isValid()
        && (scheme == QLatin1String("http") || scheme == QLatin1String("https")
            || scheme == QLatin1String("mailto") || scheme == QLatin1String("tel")
            || scheme == QLatin1String("sms") || scheme == QLatin1String("facetime")
            || scheme == QLatin1String("maps") || scheme == QLatin1String("geo"))) {
        QDesktopServices::openUrl(parsed);
    }
}

void App::openSettings(const QString &pane) const
{
    const QString clean = pane.trimmed();
    const QStringList args = (!clean.isEmpty() && !clean.startsWith(QLatin1Char('-')))
        ? QStringList{QStringLiteral("--pane"), clean}
        : QStringList{};
    if (!QProcess::startDetached(QStringLiteral("ambrosia-settings"), args))
        qWarning("Messages: couldn't open System Settings");
}

void App::playSendSound() const
{
    QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"),
                            {QStringLiteral("message-sent-email")});
}

void App::playReceivedSound(const QString &soundName) const
{
    const QString key = soundName.trimmed().toLower();
    if (key == QLatin1String("none") || key == QLatin1String("off"))
        return;
    bool safeKey = !key.isEmpty() && key.size() <= 48;
    for (const QChar c : key) {
        if (!(c.isLower() || c.isDigit() || c == QLatin1Char('-') || c == QLatin1Char('_'))) {
            safeKey = false;
            break;
        }
    }
    if (safeKey && key == QLatin1String("complete")) {
        QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"),
                                {QStringLiteral("complete")});
        return;
    }
    if (safeKey && key != QLatin1String("note") && key != QLatin1String("default")) {
        const QString theme = QStringLiteral("ambrosia-") + key;
        if (QFile::exists(QStringLiteral("/usr/share/sounds/%1/stereo/bell.wav").arg(theme))) {
            QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"),
                                    {QStringLiteral("bell"), theme});
            return;
        }
    }
    QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"),
                            {QStringLiteral("message-new-instant")});
}

bool App::makePrintPdf(const QString &chatTitle, const QVariantList &messages, const QUrl &target, const QSizeF &paper) const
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
    const QString title = chatTitle.trimmed().isEmpty() ? QStringLiteral("Messages Conversation") : chatTitle.trimmed();
    pdf.setTitle(title);

    QPainter painter(&pdf);
    if (!painter.isActive()) {
        QFile::remove(tmpPath);
        return false;
    }
    painter.setRenderHint(QPainter::Antialiasing, true);

    const qreal margin = 44.0;
    const QRectF area(margin, margin, pw - 2.0 * margin, ph - 2.0 * margin);
    auto makeFont = [](qreal pt, QFont::Weight w = QFont::Normal) {
        QFont f(QStringLiteral("Inter"));
        f.setPointSizeF(pt);
        f.setWeight(w);
        return f;
    };

    qreal y = area.top();
    painter.setFont(makeFont(14.0, QFont::DemiBold));
    painter.setPen(QColor(QStringLiteral("#111111")));
    painter.drawText(QRectF(area.left(), y, area.width(), 22.0), Qt::AlignLeft | Qt::AlignVCenter, title);
    painter.setFont(makeFont(9.0));
    painter.setPen(QColor(QStringLiteral("#777777")));
    painter.drawText(QRectF(area.left(), y, area.width(), 22.0), Qt::AlignRight | Qt::AlignVCenter,
                     QDateTime::currentDateTime().toString(QStringLiteral("MMM d, yyyy")));
    y += 28.0;
    painter.setPen(QPen(QColor(QStringLiteral("#d2d2d7")), 0.75));
    painter.drawLine(QPointF(area.left(), y), QPointF(area.right(), y));
    y += 14.0;

    const QFont msgFont = makeFont(10.0);
    const qreal maxBubbleW = area.width() * 0.68;
    const qreal padX = 11.0;
    const qreal padY = 7.0;

    for (const QVariant &entry : messages) {
        const QVariantMap m = entry.toMap();
        const QString text = m.value(QStringLiteral("text")).toString().trimmed();
        if (text.isEmpty())
            continue;
        const bool fromMe = m.value(QStringLiteral("isFromMe")).toBool();
        const bool blue = m.value(QStringLiteral("service"), QStringLiteral("iMessage")).toString() == QLatin1String("iMessage");

        painter.setFont(msgFont);
        const QRectF textBounds = painter.boundingRect(QRectF(0, 0, maxBubbleW - 2.0 * padX, 4000.0),
                                                       Qt::AlignLeft | Qt::TextWordWrap, text);
        const qreal bw = qMin(maxBubbleW, textBounds.width() + 2.0 * padX + 2.0);
        const qreal bh = textBounds.height() + 2.0 * padY;
        if (y + bh > area.bottom() && y > area.top() + 30.0) {
            pdf.newPage();
            y = area.top();
        }
        const qreal bx = fromMe ? (area.right() - bw) : area.left();
        const QRectF bubble(bx, y, bw, bh);
        const QColor fill = fromMe
            ? QColor(blue ? QStringLiteral("#007aff") : QStringLiteral("#34c759"))
            : QColor(QStringLiteral("#e9e9eb"));
        painter.setPen(Qt::NoPen);
        painter.setBrush(fill);
        painter.drawRoundedRect(bubble, 12.0, 12.0);

        painter.setPen(fromMe ? Qt::white : QColor(QStringLiteral("#111111")));
        painter.drawText(bubble.adjusted(padX, padY, -padX, -padY), Qt::AlignLeft | Qt::TextWordWrap, text);
        y += bh + 6.0;
    }
    painter.end();
    }
    if (std::rename(QFile::encodeName(tmpPath).constData(), QFile::encodeName(path).constData()) != 0) {
        QFile::remove(tmpPath);
        return false;
    }
    return true;
}

void App::Show(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT raiseRequested();
}

void App::OpenNew(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT raiseRequested();
    Q_EMIT newMessageRequested();
}

void App::OpenUrl(const QString &url, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT raiseRequested();
    if (!url.isEmpty())
        Q_EMIT openUrlRequested(url);
}

bool App::takeNewMessage()
{
    const bool v = m_options.newMessage;
    m_options.newMessage = false;
    return v;
}

QString App::takeInitialUrl()
{
    const QString u = m_options.initialUrl;
    m_options.initialUrl.clear();
    return u;
}

QVariantMap App::parseMessageUrl(const QString &raw) const
{
    QVariantMap out;
    const QUrl parsed = QUrl::fromUserInput(raw.trimmed());
    const QString scheme = parsed.scheme().toLower();
    if (scheme != QLatin1String("sms") && scheme != QLatin1String("imessage"))
        return out;
    const QUrlQuery query(parsed);
    QString recipient = query.queryItemValue(QStringLiteral("addresses"), QUrl::FullyDecoded).trimmed();
    if (recipient.isEmpty())
        recipient = query.queryItemValue(QStringLiteral("recipient"), QUrl::FullyDecoded).trimmed();
    if (recipient.isEmpty()) {
        // sms:+15551234567 or imessage://alice@icloud.com
        const QString userInfo = parsed.userInfo(QUrl::FullyDecoded);
        const QString host = parsed.host(QUrl::FullyDecoded);
        if (!userInfo.isEmpty() && !host.isEmpty()) {
            recipient = userInfo + QLatin1Char('@') + host;
        } else if (!host.isEmpty() && host.compare(QLatin1String("open"), Qt::CaseInsensitive) != 0) {
            recipient = host;
        } else {
            QString path = parsed.path(QUrl::FullyDecoded);
            while (path.startsWith(QLatin1Char('/')))
                path.remove(0, 1);
            if (path.compare(QLatin1String("open"), Qt::CaseInsensitive) != 0)
                recipient = path;
        }
    }
    const QString body = query.queryItemValue(QStringLiteral("body"), QUrl::FullyDecoded);
    out.insert(QStringLiteral("to"), recipient.trimmed());
    out.insert(QStringLiteral("body"), body);
    return out;
}

bool App::saveTextFile(const QUrl &url, const QString &text) const
{
    const QString path = url.isLocalFile() ? url.toLocalFile() : url.toString();
    if (path.isEmpty())
        return false;
    QSaveFile out(path);
    if (!out.open(QIODevice::WriteOnly | QIODevice::Text))
        return false;
    const QByteArray payload = text.toUtf8();
    if (out.write(payload) != payload.size()) {
        out.cancelWriting();
        return false;
    }
    return out.commit();
}

void App::chooseAttachment(QQuickWindow *parent)
{
    auto *dialog = new QFileDialog();
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setWindowTitle(QStringLiteral("Send File"));
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setNameFilter(QStringLiteral("All Files (*)"));
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    dialog->setDirectory(docs.isEmpty() ? QDir::homePath() : docs);
    dialog->winId();
    if (parent && dialog->windowHandle())
        dialog->windowHandle()->setTransientParent(parent);
    connect(dialog, &QFileDialog::filesSelected, this, [this](const QStringList &files) {
        if (!files.isEmpty())
            Q_EMIT attachmentsChosen(files);
    });
    dialog->open();
}
