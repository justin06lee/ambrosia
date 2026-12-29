#pragma once

#include "../../kit/clock.h"
#include "../../kit/prefs_sync.h"
#include "../../kit/speech.h"

#include <QColor>
#include <QObject>
#include <QQmlEngine>
#include <QQuickWindow>
#include <QSizeF>
#include <QUrl>
#include <QVariantList>

class App : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Messages")

    Q_PROPERTY(QString version READ version CONSTANT)
    Q_PROPERTY(bool dark READ dark NOTIFY darkChanged)
    Q_PROPERTY(QColor accent READ accent NOTIFY accentChanged)
    Q_PROPERTY(QString highlightColor READ highlightColor NOTIFY accentChanged)
    Q_PROPERTY(bool differentiateWithoutColor READ differentiateWithoutColor NOTIFY accentChanged)
    Q_PROPERTY(bool reduceMotion READ reduceMotion NOTIFY accentChanged)
    Q_PROPERTY(bool increaseContrast READ increaseContrast NOTIFY accentChanged)
    Q_PROPERTY(bool showBorders READ showBorders NOTIFY accentChanged)
    Q_PROPERTY(bool reduceTransparency READ reduceTransparency NOTIFY accentChanged)
    Q_PROPERTY(bool active READ active CONSTANT)
    Q_PROPERTY(bool offscreen READ offscreen CONSTANT)
    Q_PROPERTY(QString grab READ grab CONSTANT)
    Q_PROPERTY(bool speaking READ speaking NOTIFY speakingChanged)
    Q_PROPERTY(bool hour24 READ hour24 NOTIFY clockChanged)

public:
    struct Options {
        QString appearance;
        QString grab;
        bool active = false;
        bool newMessage = false;
        QString initialUrl;
    };

    explicit App(const Options &options, QObject *parent = nullptr);
    static App *create(QQmlEngine *, QJSEngine *) {
        QJSEngine::setObjectOwnership(s_instance, QJSEngine::CppOwnership);
        return s_instance;
    }

    QString version() const;
    bool offscreen() const;
    bool dark() const { return m_dark; }
    QColor accent() const;
    QString highlightColor() const;
    bool differentiateWithoutColor() const;
    bool reduceMotion() const;
    bool increaseContrast() const;
    bool showBorders() const;
    bool reduceTransparency() const;
    Q_INVOKABLE void titleBarDoubleClick(QQuickWindow *window) const;
    Q_INVOKABLE void offerWindowMenu(int localX, int localY) const;
    bool active() const { return m_options.active; }
    QString grab() const { return m_options.grab; }

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    Q_INVOKABLE void shown(QQuickWindow *window);
    Q_INVOKABLE void activate(QQuickWindow *window);
    Q_INVOKABLE void finishGrab(QQuickWindow *window, const QString &path);
    Q_INVOKABLE void copyText(const QString &text);
    Q_INVOKABLE void openUrl(const QString &url);
    Q_INVOKABLE void openSettings(const QString &pane) const;
    Q_INVOKABLE bool makePrintPdf(const QString &chatTitle, const QVariantList &messages, const QUrl &target, const QSizeF &paper) const;
    Q_INVOKABLE bool saveTextFile(const QUrl &url, const QString &text) const;
    Q_INVOKABLE void chooseAttachment(QQuickWindow *parent);
    bool speaking() const { return m_speech.speaking(); }
    bool hour24() const { return kitClock24(); }
    Q_INVOKABLE bool speak(const QString &text) { return m_speech.speak(text); }
    Q_INVOKABLE void stopSpeaking() { m_speech.stop(); }
    Q_INVOKABLE bool verifyConfKey(const QUrl &location, const QString &category, const QString &key, const QString &expected) const {
        return kitVerifyConfKey(location, category, key, expected);
    }
    Q_INVOKABLE void playSendSound() const;
    Q_INVOKABLE void playReceivedSound(const QString &soundName) const;
    Q_INVOKABLE bool takeNewMessage();
    Q_INVOKABLE QString takeInitialUrl();
    Q_INVOKABLE QVariantMap parseMessageUrl(const QString &raw) const;

public Q_SLOTS:
    Q_SCRIPTABLE void Show(const QString &token);
    Q_SCRIPTABLE void OpenNew(const QString &token);
    Q_SCRIPTABLE void OpenUrl(const QString &url, const QString &token);

Q_SIGNALS:
    void clockChanged();
    void darkChanged();
    void accentChanged();
    void raiseRequested();
    void newMessageRequested();
    void openUrlRequested(const QString &url);
    void attachmentsChosen(const QStringList &paths);
    void speakingChanged();

private:
    void updateDark();
    static App *s_instance;
    Options m_options;
    bool m_dark = false;
    KitSpeech m_speech{this, [this](bool) { Q_EMIT speakingChanged(); }};
};
