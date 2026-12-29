#include "app.h"
#include "shadow.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"

#include "../../kit/kwin_compat.h"

#include <QClipboard>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QGuiApplication>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPalette>
#include <QPdfWriter>
#include <QStyleHints>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QLocale>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QQmlEngine>
#include <QSaveFile>
#include <QStandardPaths>
#include <QTimer>
#include <QUrl>
#include <QUuid>
#include <QWindow>
#include <QXmlStreamReader>
#include <cmath>
#include <cstdio>

namespace {
// Primary: open.er-api.com (160+ world ISO-4217 currencies against EUR, no key).
// Fallback: European Central Bank's daily XML reference rates.
const char *const worldRatesUrl = "https://open.er-api.com/v6/latest/EUR";
const char *const ecbRatesUrl = "https://www.ecb.europa.eu/stats/eurofxref/eurofxref-daily.xml";
constexpr double fresh = 6 * 3600 * 1000.0;
constexpr double patience = 60 * 1000.0; // between two tries that failed

QString ratesFile()
{
    QString cache = QStandardPaths::writableLocation(QStandardPaths::GenericCacheLocation);
    if (cache.isEmpty())
        cache = QDir::homePath() + QStringLiteral("/.cache");
    return cache + QStringLiteral("/ambrosia/calculator-rates.json");
}

QJsonObject readAmbrosiaSettings()
{
    QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        cfg = QDir::homePath() + QStringLiteral("/.config");
    const QString path = cfg + QStringLiteral("/ambrosia/settings.json");
    QFile f(path);
    if (!QFileInfo(path).isFile() || !f.open(QIODevice::ReadOnly))
        return {};
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(f.read(1 << 20), &err);
    return (err.error == QJsonParseError::NoError && doc.isObject()) ? doc.object() : QJsonObject{};
}
}

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    kitWatchPalette(this, [this] { emit appearanceChanged(); });
    kitWatchHighlight(this, [this] { emit appearanceChanged(); });
    readRates();
}

bool App::dark() const
{
    return QGuiApplication::styleHints()->colorScheme() == Qt::ColorScheme::Dark;
}

QColor App::accent() const
{
    return QGuiApplication::palette().color(QPalette::Active, QPalette::Highlight);
}

QString App::highlightColor() const
{
    return kitHighlightColor();
}

bool App::differentiateWithoutColor() const
{
    return kitDifferentiateWithoutColor();
}

bool App::reduceMotion() const
{
    return kitReduceMotion();
}

bool App::increaseContrast() const
{
    return kitIncreaseContrast();
}

bool App::showBorders() const
{
    return kitShowBorders();
}

bool App::reduceTransparency() const
{
    return kitReduceTransparency();
}

void App::titleBarDoubleClick(QQuickWindow *window) const
{
    kitTitleBarDoubleClick(window, false);
}

App::~App()
{
    stopSpeaking();
}

App *App::create(QQmlEngine *, QJSEngine *)
{
    QQmlEngine::setObjectOwnership(s_instance, QQmlEngine::CppOwnership);
    return s_instance;
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (window)
        m_window = window;
    if (!window || QGuiApplication::platformName() == QLatin1String("offscreen"))
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("Calculator: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (window)
        m_window = window;
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    // Half a second later everything (the font) has been drawn.
    QTimer::singleShot(kitGrabDelayMs(500), window, [this, window] {
        window->grabWindow().save(m_options.grab);
        QGuiApplication::quit();
    });
}

void App::Show(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    QWindow *win = m_window.data();
    if (!win) {
        const auto tops = QGuiApplication::topLevelWindows();
        if (!tops.isEmpty())
            win = tops.constFirst();
    }
    if (!win)
        return;
    if (win->visibility() == QWindow::Minimized)
        win->showNormal();
    win->show();
    win->raise();
    win->requestActivate();
    KWindowSystem::activateWindow(win);
}

void App::copy(const QString &text)
{
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

QString App::clipboard() const
{
    const QClipboard *cb = QGuiApplication::clipboard();
    return cb ? cb->text() : QString();
}

void App::saveText(const QString &suggestedName, const QString &content)
{
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    const QString base = docs.isEmpty() ? QDir::homePath() : docs;
    QString name = suggestedName.trimmed().isEmpty()
        ? QStringLiteral("Calculator History.txt")
        : suggestedName.trimmed();
    name.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char('\\'), QLatin1Char('-'));
    name.remove(QChar(0));
    if (name == QLatin1String(".") || name == QLatin1String(".."))
        name = QStringLiteral("Calculator History.txt");
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Save History"),
        QDir(base).filePath(name),
        QStringLiteral("Plain Text (*.txt);;All Files (*)"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    dialog->setFileMode(QFileDialog::AnyFile);
    dialog->setDefaultSuffix(QStringLiteral("txt"));
    dialog->setLabelText(QFileDialog::Accept, QStringLiteral("Save"));
    dialog->winId();
    if (QWindow *parent = QGuiApplication::focusWindow(); parent && dialog->windowHandle())
        dialog->windowHandle()->setTransientParent(parent);
    connect(dialog, &QFileDialog::fileSelected, this, [content](const QString &path) {
        if (path.isEmpty())
            return;
        QSaveFile out(path);
        if (out.open(QIODevice::WriteOnly | QIODevice::Text)) {
            const QByteArray bytes = content.toUtf8();
            if (out.write(bytes) == bytes.size())
                out.commit();
            else
                out.cancelWriting();
        }
    });
    dialog->open();
}

void App::stopSpeaking()
{
    m_speech.stop();
}

bool App::makePrintPdf(const QString &title, const QString &content, const QUrl &target, const QSizeF &paper) const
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
        const QString heading = title.trimmed().isEmpty() ? QStringLiteral("Calculator Tape") : title.trimmed();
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

        const qreal margin = 48.0;
        const QRectF area(margin, margin, pw - 2.0 * margin, ph - 2.0 * margin);
        qreal y = area.top();

        painter.setFont(makeFont(QStringLiteral("Inter"), 14.0, QFont::DemiBold));
        painter.setPen(QColor(QStringLiteral("#111111")));
        painter.drawText(QRectF(area.left(), y, area.width() - 100.0, 20.0), Qt::AlignLeft | Qt::AlignVCenter, heading);
        painter.setFont(makeFont(QStringLiteral("Inter"), 9.0));
        painter.setPen(QColor(QStringLiteral("#6e6e73")));
        painter.drawText(QRectF(area.left(), y, area.width(), 20.0), Qt::AlignRight | Qt::AlignVCenter,
                         QDateTime::currentDateTime().toString(QStringLiteral("MMM d, yyyy")));
        y += 24.0;
        painter.setPen(QPen(QColor(QStringLiteral("#d2d2d7")), 0.75));
        painter.drawLine(QPointF(area.left(), y), QPointF(area.right(), y));
        y += 14.0;

        const QFont bodyFont = makeFont(QStringLiteral("Inter"), 10.5);
        const QFont headingFont = makeFont(QStringLiteral("Inter"), 10.5, QFont::DemiBold);
        QString normalized = content;
        normalized.replace(QStringLiteral("\r\n"), QStringLiteral("\n"));
        const QStringList lines = normalized.split(QLatin1Char('\n'));

        for (const QString &line : lines) {
            if (line.trimmed().isEmpty()) {
                y += 8.0;
                continue;
            }
            const bool isSection = !line.startsWith(QLatin1Char(' ')) && !line.contains(QLatin1Char('='));
            painter.setFont(isSection ? headingFont : bodyFont);
            painter.setPen(isSection ? QColor(QStringLiteral("#111111")) : QColor(QStringLiteral("#222222")));
            const QRectF bounds = painter.boundingRect(QRectF(0, 0, area.width(), 4000.0),
                                                       Qt::AlignLeft | Qt::TextWordWrap, line);
            const qreal lh = qMax<qreal>(15.0, bounds.height() + 3.0);
            if (y + lh > area.bottom() && y > area.top() + 30.0) {
                pdf.newPage();
                y = area.top();
            }
            painter.drawText(QRectF(area.left(), y, area.width(), lh), Qt::AlignLeft | Qt::TextWordWrap, line);
            y += lh + 1.5;
        }
        painter.end();
    }

    if (std::rename(QFile::encodeName(tmpPath).constData(), QFile::encodeName(path).constData()) != 0) {
        QFile::remove(tmpPath);
        return false;
    }
    return true;
}

void App::speak(const QString &text)
{
    m_speech.speak(text);
}

QString App::currency() const
{
    return QLocale().currencySymbol(QLocale::CurrencyIsoCode);
}

QString App::regionTemperature() const
{
    const QString saved = readAmbrosiaSettings().value(QStringLiteral("regionTemperature")).toString().trimmed().toLower();
    if (saved == QLatin1String("celsius") || saved == QLatin1String("fahrenheit"))
        return saved;
    return QLocale().measurementSystem() == QLocale::ImperialUSSystem
        ? QStringLiteral("fahrenheit")
        : QStringLiteral("celsius");
}

QString App::regionMeasurement() const
{
    const QString saved = readAmbrosiaSettings().value(QStringLiteral("regionMeasurement")).toString().trimmed().toLower();
    if (saved == QLatin1String("metric") || saved == QLatin1String("us") || saved == QLatin1String("uk"))
        return saved;
    switch (QLocale().measurementSystem()) {
    case QLocale::ImperialUSSystem:
        return QStringLiteral("us");
    case QLocale::ImperialUKSystem:
        return QStringLiteral("uk");
    default:
        return QStringLiteral("metric");
    }
}

void App::readRates()
{
    // AMBROSIA_RATES=/some/file.json: rates to use as they are, for trying
    // Convert where there is no network.
    const QString given = qEnvironmentVariable("AMBROSIA_RATES");
    const QString path = given.isEmpty() ? ratesFile() : given;
    QFile file(path);
    if (!QFileInfo(path).isFile() || !file.open(QIODevice::ReadOnly) || file.size() > (4 << 20))
        return;
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(file.read(4 << 20), &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject())
        return;
    const QJsonObject kept = doc.object();
    m_rates = kept.value(QStringLiteral("rates")).toObject().toVariantMap();
    const double at = kept.value(QStringLiteral("at")).toDouble(0.0);
    m_ratesAt = (!m_rates.isEmpty() && std::isfinite(at) && at > 0.0) ? at : 0.0;
}

bool App::saveRates(const QVariantMap &rates)
{
    if (rates.isEmpty())
        return false;
    m_rates = rates;
    m_ratesAt = double(QDateTime::currentMSecsSinceEpoch());
    QDir().mkpath(QFileInfo(ratesFile()).path());
    QSaveFile file(ratesFile());
    if (file.open(QIODevice::WriteOnly)) {
        const QByteArray payload = QJsonDocument(QJsonObject{{QStringLiteral("at"), m_ratesAt}, {QStringLiteral("rates"), QJsonObject::fromVariantMap(m_rates)}}).toJson(QJsonDocument::Compact);
        if (file.write(payload) == payload.size())
            file.commit();
        else
            file.cancelWriting();
    }
    emit ratesChanged();
    return true;
}

bool App::takeJsonRates(const QByteArray &json)
{
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(json, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject())
        return false;
    const QJsonObject root = doc.object();
    const QJsonObject raw = root.value(QStringLiteral("rates")).toObject();
    if (raw.isEmpty())
        return false;
    QVariantMap rates;
    for (auto it = raw.constBegin(); it != raw.constEnd(); ++it) {
        const QString code = it.key().trimmed().toUpper();
        const double rate = it.value().toDouble(0.0);
        if (code.size() == 3 && rate > 0.0 && std::isfinite(rate))
            rates.insert(code, rate);
    }
    if (!rates.isEmpty())
        rates.insert(QStringLiteral("EUR"), 1.0);
    return saveRates(rates);
}

bool App::takeRates(const QByteArray &xml)
{
    QVariantMap rates;
    QXmlStreamReader reader(xml);
    while (!reader.atEnd()) {
        if (reader.readNext() != QXmlStreamReader::StartElement || reader.name() != QLatin1String("Cube"))
            continue;
        const auto attributes = reader.attributes();
        const QString code = attributes.value(QLatin1String("currency")).toString();
        bool ok = false;
        const double rate = attributes.value(QLatin1String("rate")).toDouble(&ok);
        if (code.size() == 3 && ok && rate > 0 && std::isfinite(rate))
            rates.insert(code, rate);
    }
    if (!rates.isEmpty())
        rates.insert(QStringLiteral("EUR"), 1.0);
    return saveRates(rates);
}

void App::fetchEcbFallback()
{
    if (!m_network)
        m_network = new QNetworkAccessManager(this);
    QNetworkRequest request{QUrl(QString::fromLatin1(ecbRatesUrl))};
    request.setHeader(QNetworkRequest::UserAgentHeader, QStringLiteral("ambrosia-calculator"));
    request.setTransferTimeout(15000);
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);
    request.setMaximumRedirectsAllowed(3);
    QNetworkReply *reply = m_network->get(request);
    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        reply->deleteLater();
        if (reply->error() != QNetworkReply::NoError || !takeRates(reply->read(4 << 20)))
            qWarning("Calculator: no currency rates (%s)", qPrintable(reply->errorString()));
    });
}

void App::wantRates()
{
    const double now = double(QDateTime::currentMSecsSinceEpoch());
    if (!qEnvironmentVariableIsEmpty("AMBROSIA_RATES") || (m_ratesAt > 0 && now - m_ratesAt < fresh) || now - m_askedAt < patience)
        return;
    m_askedAt = now;
    if (!m_network)
        m_network = new QNetworkAccessManager(this);
    QNetworkRequest request{QUrl(QString::fromLatin1(worldRatesUrl))};
    request.setHeader(QNetworkRequest::UserAgentHeader, QStringLiteral("ambrosia-calculator"));
    request.setTransferTimeout(15000);
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);
    request.setMaximumRedirectsAllowed(3);
    QNetworkReply *reply = m_network->get(request);
    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        reply->deleteLater();
        if (reply->error() != QNetworkReply::NoError || !takeJsonRates(reply->read(4 << 20)))
            fetchEcbFallback();
    });
}
