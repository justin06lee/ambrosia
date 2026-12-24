// What was open when the session ended is open again at the next login,
// as on a Mac that logs back in with "Reopen windows" on. Plasma starts
// the apps that were open again (its own doing: plasma-fallback-session-
// restore); what each had open is the app's to bring back, and these are
// the pieces: whether a window is being closed because the session is
// ending, and a file per app of the windows so closed
// (~/.local/state/ambrosia/<app>-windows.json: { "windows": [[url, ...],
// ...] }, each window the documents it showed).
//
//     closing a window:   if (kitKeeping()) kitKeepWindow("textedit", { url });
//     starting:           for (const QStringList &window : kitTakeKept("textedit")) ...
//
// A window the user closes is asked about the same way and gets a no, so
// it is not kept; nor is any when the user logs out with "Reopen windows
// when logging back in" off (kitReopens). The file is taken (read and removed) by the app's next
// start, whenever that is.
#pragma once

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSaveFile>
#include <QSettings>
#include <QStandardPaths>
#include <QStringList>
#include <QUrl>

// Whether a log out, restart or shut down is under way: Plasma's session
// manager says so from before it has the windows closed (seen: 0.4 s
// before). No session manager, or no answer in 300 ms, is a no.
inline bool kitLeaving()
{
    QDBusConnection bus = QDBusConnection::sessionBus();
    if (!bus.isConnected())
        return false;
    QDBusMessage ask = QDBusMessage::createMethodCall(QStringLiteral("org.kde.ksmserver"), QStringLiteral("/KSMServer"),
                                                      QStringLiteral("org.kde.KSMServerInterface"), QStringLiteral("isShuttingDown"));
    ask.setAutoStartService(false);
    const QDBusMessage answer = bus.call(ask, QDBus::Block, 300);
    return answer.type() == QDBusMessage::ReplyMessage && answer.arguments().value(0).toBool();
}

// Whether what is open now is to be open again after the next login: the
// shell's "Reopen windows when logging back in", which is Plasma's
// setting (ksmserverrc's loginMode: emptySession says no, and Plasma
// then starts none of the apps that were open either).
inline bool kitReopens()
{
    // KConfig's file as an INI: QSettings reads [General]'s keys bare.
    QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        cfg = QDir::homePath() + QStringLiteral("/.config");
    const QSettings plasma(cfg + QStringLiteral("/ksmserverrc"), QSettings::IniFormat);
    return plasma.value(QStringLiteral("loginMode")).toString() != QLatin1String("emptySession");
}

// A window closing now is one to bring back: the session is on its way
// out and the user wants its windows again.
inline bool kitKeeping()
{
    return kitLeaving() && kitReopens();
}

inline QString kitKeptPath(const QString &app)
{
    if (app.isEmpty() || app.contains(u'/') || app.contains(u'\\') || app.contains(QLatin1String("..")) || app.contains(QChar(0)))
        return {};
    QString state = QStandardPaths::writableLocation(QStandardPaths::GenericStateLocation);
    if (state.isEmpty())
        state = QDir::homePath() + QStringLiteral("/.local/state");
    return state + QStringLiteral("/ambrosia/") + app + QStringLiteral("-windows.json");
}

inline QJsonArray kitKeptWindows(const QString &app)
{
    const QString path = kitKeptPath(app);
    if (path.isEmpty() || !QFileInfo(path).isFile())
        return {};
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly) || file.size() > (4 << 20))
        return {};
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(file.read(4 << 20), &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject())
        return {};
    return doc.object().value(QLatin1String("windows")).toArray();
}

// One more window to open next time: the documents it shows (URLs).
inline void kitKeepWindow(const QString &app, const QStringList &files)
{
    const QString path = kitKeptPath(app);
    if (path.isEmpty() || files.isEmpty())
        return;
    QJsonArray windows = kitKeptWindows(app);
    if (windows.size() >= 64)
        return;
    windows.append(QJsonArray::fromStringList(files));
    QDir().mkpath(QFileInfo(path).path());
    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly))
        return;
    const QByteArray payload = QJsonDocument(QJsonObject{{QStringLiteral("windows"), windows}}).toJson();
    if (file.write(payload) != payload.size()) {
        file.cancelWriting();
        return;
    }
    file.commit();
}

// The windows kept, and the file gone: each the documents that are still
// there (a window left with none is left out).
inline QList<QStringList> kitTakeKept(const QString &app)
{
    const QString path = kitKeptPath(app);
    if (path.isEmpty())
        return {};
    QList<QStringList> windows;
    const QJsonArray kept = kitKeptWindows(app);
    QFile::remove(path);
    for (const QJsonValue &each : kept) {
        QStringList files;
        const QJsonArray all = each.toArray();
        for (const QJsonValue &file : all) {
            const QUrl url(file.toString());
            if (url.isValid() && (!url.isLocalFile() || QFileInfo::exists(url.toLocalFile())))
                files.append(url.toString());
        }
        if (!files.isEmpty())
            windows.append(files);
    }
    return windows;
}
