#include "app.h"
#include "shadow.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"

#include <KWindowShadow>

#include <QClipboard>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QPalette>
#include <QStyleHints>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QProcess>
#include <QQmlEngine>
#include <QSaveFile>
#include <QStandardPaths>
#include <QTimer>
#include <QXmlStreamReader>
#include <cmath>

namespace {
// Primary: open.er-api.com (160+ world ISO-4217 currencies against EUR, no key).
// Fallback: European Central Bank's daily XML reference rates.
const char *const worldRatesUrl = "https://open.er-api.com/v6/latest/EUR";
const char *const ecbRatesUrl = "https://www.ecb.europa.eu/stats/eurofxref/eurofxref-daily.xml";
constexpr double fresh = 6 * 3600 * 1000.0;
constexpr double patience = 60 * 1000.0; // between two tries that failed

QString ratesFile()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericCacheLocation) + QStringLiteral("/ambrosia/calculator-rates.json");
}
}

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    connect(qGuiApp, &QGuiApplication::paletteChanged, this, &App::appearanceChanged);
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
    if (!window || QGuiApplication::platformName() == QLatin1String("offscreen"))
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow->create())
        qWarning("Calculator: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    // Half a second later everything (the font) has been drawn.
    QTimer::singleShot(500, window, [this, window] {
        window->grabWindow().save(m_options.grab);
        QGuiApplication::quit();
    });
}

void App::copy(const QString &text)
{
    QGuiApplication::clipboard()->setText(text);
}

QString App::clipboard() const
{
    return QGuiApplication::clipboard()->text();
}

void App::stopSpeaking()
{
    if (!m_speech)
        return;
    if (m_speech->state() != QProcess::NotRunning) {
        m_speech->terminate();
        if (!m_speech->waitForFinished(250))
            m_speech->kill();
    }
    m_speech->deleteLater();
    m_speech = nullptr;
}

void App::speak(const QString &text)
{
    const QString cleaned = text.trimmed();
    if (cleaned.isEmpty())
        return;
    stopSpeaking();
    QString exe = QStandardPaths::findExecutable(QStringLiteral("spd-say"));
    QStringList args;
    if (!exe.isEmpty()) {
        args = {QStringLiteral("--"), cleaned};
    } else {
        exe = QStandardPaths::findExecutable(QStringLiteral("espeak-ng"));
        if (exe.isEmpty())
            exe = QStandardPaths::findExecutable(QStringLiteral("espeak"));
        if (exe.isEmpty())
            return;
        args = {QStringLiteral("--"), cleaned};
    }
    m_speech = new QProcess(this);
    connect(m_speech, qOverload<int, QProcess::ExitStatus>(&QProcess::finished), this, [this](int, QProcess::ExitStatus) {
        if (m_speech && m_speech->state() == QProcess::NotRunning) {
            m_speech->deleteLater();
            m_speech = nullptr;
        }
    });
    m_speech->start(exe, args);
}

QString App::currency() const
{
    return QLocale().currencySymbol(QLocale::CurrencyIsoCode);
}

void App::readRates()
{
    // AMBROSIA_RATES=/some/file.json: rates to use as they are, for trying
    // Convert where there is no network.
    const QString given = qEnvironmentVariable("AMBROSIA_RATES");
    QFile file(given.isEmpty() ? ratesFile() : given);
    if (!file.open(QIODevice::ReadOnly))
        return;
    const QJsonObject kept = QJsonDocument::fromJson(file.readAll()).object();
    m_rates = kept.value(QStringLiteral("rates")).toObject().toVariantMap();
    m_ratesAt = m_rates.isEmpty() ? 0 : kept.value(QStringLiteral("at")).toDouble();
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
        file.write(QJsonDocument(QJsonObject{{QStringLiteral("at"), m_ratesAt}, {QStringLiteral("rates"), QJsonObject::fromVariantMap(m_rates)}}).toJson(QJsonDocument::Compact));
        file.commit();
    }
    emit ratesChanged();
    return true;
}

bool App::takeJsonRates(const QByteArray &json)
{
    const QJsonObject root = QJsonDocument::fromJson(json).object();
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
        if (code.size() == 3 && ok && rate > 0)
            rates.insert(code, rate);
    }
    return saveRates(rates);
}

void App::fetchEcbFallback()
{
    if (!m_network)
        m_network = new QNetworkAccessManager(this);
    QNetworkRequest request{QUrl(QString::fromLatin1(ecbRatesUrl))};
    request.setHeader(QNetworkRequest::UserAgentHeader, QStringLiteral("ambrosia-calculator"));
    request.setTransferTimeout(15000);
    QNetworkReply *reply = m_network->get(request);
    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        reply->deleteLater();
        if (reply->error() != QNetworkReply::NoError || !takeRates(reply->readAll()))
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
    QNetworkReply *reply = m_network->get(request);
    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        reply->deleteLater();
        if (reply->error() != QNetworkReply::NoError || !takeJsonRates(reply->readAll()))
            fetchEcbFallback();
    });
}
