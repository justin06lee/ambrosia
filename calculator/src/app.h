#pragma once

#include "../../kit/speech.h"

#include <QColor>
#include <QObject>
#include <QPointer>
#include <QQuickWindow>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class QNetworkAccessManager;

class QQmlEngine;
class QJSEngine;

// What the window can't do from QML: its shadow (KWin draws it), the
// clipboard, a picture of itself for checking (--grab), and what money is
// worth for View ▸ Convert: the European Central Bank's daily list of how
// many of each currency a euro buys, fetched when a currency is being
// converted and the list kept is more than six hours old, and kept in
// ~/.cache/ambrosia/calculator-rates.json for the next launch.
class App : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Calculator")
    // Draw the window as the one in front (for grabs, where none is).
    Q_PROPERTY(bool active READ active CONSTANT)
    Q_PROPERTY(bool dark READ dark NOTIFY appearanceChanged)
    Q_PROPERTY(QColor accent READ accent NOTIFY appearanceChanged)
    Q_PROPERTY(QString highlightColor READ highlightColor NOTIFY appearanceChanged)
    Q_PROPERTY(bool differentiateWithoutColor READ differentiateWithoutColor NOTIFY appearanceChanged)
    Q_PROPERTY(bool reduceMotion READ reduceMotion NOTIFY appearanceChanged)
    Q_PROPERTY(bool increaseContrast READ increaseContrast NOTIFY appearanceChanged)
    Q_PROPERTY(bool showBorders READ showBorders NOTIFY appearanceChanged)
    Q_PROPERTY(bool reduceTransparency READ reduceTransparency NOTIFY appearanceChanged)
    // Keys to press as it opens ("2+3×4="), for grabs.
    Q_PROPERTY(QString keys READ keys CONSTANT)
    // { "USD": 1.08, … }: how many of each a euro buys; empty until known.
    Q_PROPERTY(QVariantMap rates READ rates NOTIFY ratesChanged)
    // When they were fetched (milliseconds since 1970; 0: never).
    Q_PROPERTY(double ratesAt READ ratesAt NOTIFY ratesChanged)
    // The money of where the machine says it is ("USD").
    Q_PROPERTY(QString currency READ currency CONSTANT)
    // Region preferences from ~/.config/ambrosia/settings.json (with QLocale fallback).
    Q_PROPERTY(QString regionTemperature READ regionTemperature CONSTANT)
    Q_PROPERTY(QString regionMeasurement READ regionMeasurement CONSTANT)

public:
    struct Options {
        QString grab;        // save the window to this PNG once shown, then quit
        QString keys;
        bool active = false;
    };

    explicit App(const Options &options);
    ~App() override;
    static App *create(QQmlEngine *, QJSEngine *);

    bool active() const { return m_options.active; }
    bool dark() const;
    QColor accent() const;
    QString highlightColor() const;
    bool differentiateWithoutColor() const;
    bool reduceMotion() const;
    bool increaseContrast() const;
    bool showBorders() const;
    bool reduceTransparency() const;
    Q_INVOKABLE void titleBarDoubleClick(QQuickWindow *window) const;
    QString keys() const { return m_options.keys; }

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    Q_INVOKABLE void shown(QQuickWindow *window);
    Q_INVOKABLE void copy(const QString &text);
    Q_INVOKABLE QString clipboard() const;
    Q_INVOKABLE void saveText(const QString &suggestedName, const QString &content);
    Q_INVOKABLE bool makePrintPdf(const QString &title, const QString &content, const QUrl &target, const QSizeF &paper) const;
    Q_INVOKABLE void speak(const QString &text);
    Q_INVOKABLE void stopSpeaking();

    QVariantMap rates() const { return m_rates; }
    double ratesAt() const { return m_ratesAt; }
    QString currency() const;
    QString regionTemperature() const;
    QString regionMeasurement() const;
    // A currency is being converted: fetch the rates unless the ones
    // kept are fresh.
    Q_INVOKABLE void wantRates();

public Q_SLOTS:
    // A second launch: bring the window forward.
    Q_SCRIPTABLE void Show(const QString &token);

signals:
    void appearanceChanged();
    void ratesChanged();

private:
    void readRates();
    bool saveRates(const QVariantMap &rates);
    bool takeJsonRates(const QByteArray &json);
    bool takeRates(const QByteArray &xml);
    void fetchEcbFallback();

    static App *s_instance;
    Options m_options;
    bool m_grabbed = false;
    QPointer<QQuickWindow> m_window;
    QVariantMap m_rates;
    double m_ratesAt = 0;
    double m_askedAt = 0;
    QNetworkAccessManager *m_network = nullptr;
    KitSpeech m_speech{this, [](bool) {}};
};
