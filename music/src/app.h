#pragma once

#include <QColor>
#include <QObject>
#include <QQmlEngine>
#include <QQuickWindow>
#include <QStringList>

class App : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Music")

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
    Q_PROPERTY(QString userName READ userName CONSTANT)
    Q_PROPERTY(QString userInitials READ userInitials CONSTANT)

public:
    struct Options {
        QString appearance;
        QString grab;
        bool active = false;
        QStringList files;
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
    QString userName() const { return m_userName; }
    QString userInitials() const { return m_userInitials; }

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    Q_INVOKABLE void shown(QQuickWindow *window);
    Q_INVOKABLE void activate(QQuickWindow *window);
    Q_INVOKABLE void chooseFiles();
    Q_INVOKABLE void chooseMediaFolder(QQuickWindow *parent = nullptr, const QString &current = QString());
    Q_INVOKABLE void chooseImportPlaylist();
    Q_INVOKABLE void chooseExportPlaylist(const QString &suggestedName);
    Q_INVOKABLE void finishGrab(QQuickWindow *window, const QString &path);
    Q_INVOKABLE QString formatTime(qint64 ms) const;
    Q_INVOKABLE bool makePrintPdf(const QString &title, int mode, const QString &theme, const QVariantList &tracks, const QUrl &target, const QSizeF &paper) const;
    Q_INVOKABLE void revealInFiles(const QString &path) const;
    Q_INVOKABLE void copyText(const QString &text) const;
    Q_INVOKABLE void notifySong(const QString &title, const QString &artist, const QString &album) const;

public Q_SLOTS:
    Q_SCRIPTABLE void Show(const QStringList &files, const QString &token);

Q_SIGNALS:
    void darkChanged();
    void accentChanged();
    void raiseRequested();
    void filesChosen(const QStringList &files);
    void mediaFolderChosen(const QString &displayPath, const QString &absPath);
    void importPlaylistChosen(const QString &path);
    void exportPlaylistChosen(const QString &path);

private:
    void updateDark();
    static App *s_instance;
    Options m_options;
    bool m_dark = false;
    bool m_choosing = false;
    QString m_userName;
    QString m_userInitials;
};
