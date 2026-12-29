#pragma once

#include "../../kit/clock.h"
#include "../../kit/prefs_sync.h"
#include "../../kit/speech.h"

#include <QColor>
#include <QObject>
#include <QQmlEngine>
#include <QQuickWindow>
#include <QSizeF>
#include <QStringList>
#include <QUrl>
#include <QVariantMap>

class App : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Mail")

    Q_PROPERTY(QString version READ version CONSTANT)
    Q_PROPERTY(bool dark READ dark NOTIFY darkChanged)
    Q_PROPERTY(QColor accent READ accent NOTIFY accentChanged)
    Q_PROPERTY(QString highlightColor READ highlightColor NOTIFY accentChanged)
    Q_PROPERTY(bool differentiateWithoutColor READ differentiateWithoutColor NOTIFY accentChanged)
    Q_PROPERTY(bool reduceMotion READ reduceMotion NOTIFY accentChanged)
    Q_PROPERTY(bool increaseContrast READ increaseContrast NOTIFY accentChanged)
    Q_PROPERTY(bool showBorders READ showBorders NOTIFY accentChanged)
    Q_PROPERTY(bool reduceTransparency READ reduceTransparency NOTIFY accentChanged)
    Q_PROPERTY(QString focusMode READ focusMode NOTIFY focusModeChanged)
    Q_PROPERTY(QStringList customFocusModes READ customFocusModes NOTIFY customFocusModesChanged)
    Q_PROPERTY(bool active READ active CONSTANT)
    Q_PROPERTY(bool offscreen READ offscreen CONSTANT)
    Q_PROPERTY(QString grab READ grab CONSTANT)
    Q_PROPERTY(QString initialMailto READ initialMailto CONSTANT)
    Q_PROPERTY(QStringList initialAttachments READ initialAttachments CONSTANT)
    Q_PROPERTY(bool speaking READ speaking NOTIFY speakingChanged)
    Q_PROPERTY(bool hour24 READ hour24 NOTIFY clockChanged)
    Q_PROPERTY(QString configDir READ configDir CONSTANT)

public:
    struct Options {
        QString appearance;
        QString grab;
        bool active = false;
        QString mailto;
        QStringList attachments;
    };

    explicit App(const Options &options, QObject *parent = nullptr);
    static App *create(QQmlEngine *, QJSEngine *) {
        QJSEngine::setObjectOwnership(s_instance, QJSEngine::CppOwnership);
        return s_instance;
    }

    QString version() const;
    QString configDir() const;
    bool offscreen() const;
    bool dark() const { return m_dark; }
    QColor accent() const;
    QString highlightColor() const;
    bool differentiateWithoutColor() const;
    bool reduceMotion() const;
    bool increaseContrast() const;
    bool showBorders() const;
    bool reduceTransparency() const;
    QString focusMode() const;
    QStringList customFocusModes() const;
    Q_INVOKABLE bool openExternalUrl(const QString &url) const;
    Q_INVOKABLE void titleBarDoubleClick(QQuickWindow *window) const;
    Q_INVOKABLE void offerWindowMenu(int localX, int localY) const;
    bool active() const { return m_options.active; }
    QString grab() const { return m_options.grab; }
    QString initialMailto() const { return m_options.mailto; }
    QStringList initialAttachments() const { return m_options.attachments; }

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    Q_INVOKABLE void shown(QQuickWindow *window);
    Q_INVOKABLE void activate(QQuickWindow *window);
    Q_INVOKABLE bool makePrintPdf(const QVariantMap &msg, const QUrl &target, const QSizeF &paper) const;
    Q_INVOKABLE bool saveTextFile(const QUrl &url, const QString &text) const;
    Q_INVOKABLE void copyText(const QString &text) const;
    // Message ▸ Remind Me: writes a real VTODO into Ambrosia Reminders (.ics).
    Q_INVOKABLE bool scheduleReminder(const QString &subject, const QString &sender, const QString &dueIso) const;
    Q_INVOKABLE void chooseImportMail(QQuickWindow *parent);
    Q_INVOKABLE void chooseAttachments(QQuickWindow *parent);
    Q_INVOKABLE void chooseDownloadsFolder(QQuickWindow *parent, const QString &current = QString());
    Q_INVOKABLE bool openAttachment(const QString &path) const;
    Q_INVOKABLE void saveAttachment(QQuickWindow *parent, const QString &sourcePath, const QString &suggestedName, const QString &defaultDir = QString());
    Q_INVOKABLE void saveAllAttachments(QQuickWindow *parent, const QVariantList &attachments, const QString &defaultDir = QString());
    Q_INVOKABLE void playNewMailSound(const QString &soundName) const;
    Q_INVOKABLE void revealAttachment(const QString &path) const;
    Q_INVOKABLE void chooseExportMailbox(QQuickWindow *parent, const QString &suggestedName, const QString &mboxContent);
    Q_INVOKABLE bool isMailFileArg(const QString &arg) const;
    Q_INVOKABLE QString mailFilePath(const QString &arg) const;
    Q_INVOKABLE QVariantMap parseMailto(const QString &raw) const;
    bool speaking() const { return m_speech.speaking(); }
    bool hour24() const { return kitClock24(); }
    Q_INVOKABLE bool speak(const QString &text) { return m_speech.speak(text); }
    Q_INVOKABLE void stopSpeaking() { m_speech.stop(); }
    Q_INVOKABLE bool verifyConfKey(const QUrl &location, const QString &category, const QString &key, const QString &expected) const {
        return kitVerifyConfKey(location, category, key, expected);
    }

public Q_SLOTS:
    Q_SCRIPTABLE void Show(const QString &mailto, const QString &token);
    Q_SCRIPTABLE void ShowWithAttachments(const QString &mailto, const QStringList &attachments, const QString &token);

Q_SIGNALS:
    void clockChanged();
    void darkChanged();
    void focusModeChanged();
    void customFocusModesChanged();
    void accentChanged();
    void raiseRequested();
    void composeMailto(const QString &mailto);
    void composeWithAttachments(const QString &mailto, const QStringList &attachments);
    void importFileRequested(const QString &path);
    void importFilesChosen(const QStringList &paths);
    void attachmentsChosen(const QStringList &paths);
    void downloadsFolderChosen(const QString &path);
    void speakingChanged();

private:
    void updateDark();
    static App *s_instance;
    Options m_options;
    bool m_dark = false;
    QString m_focusMode;
    QStringList m_customFocusModes;
    KitSpeech m_speech{this, [this](bool) { Q_EMIT speakingChanged(); }};
};
