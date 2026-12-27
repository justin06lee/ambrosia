// Shared macOS Edit ▸ Speech (Start Speaking / Stop Speaking) helper for
// Ambrosia native Qt Quick apps. Uses speech-dispatcher (spd-say) or
// espeak-ng / espeak when available.
#pragma once

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QObject>
#include <QPointer>
#include <QProcess>
#include <QStandardPaths>
#include <QString>
#include <QStringList>

#include <algorithm>
#include <cmath>
#include <functional>

// Live speaking rate [0.0..1.0] (default 0.5) & volume [0.0..1.0] (default 1.0)
// from System Settings › Accessibility › Read & Speak.
inline void kitReadSpeechPrefsFrom(const QString &cfg, double &rateOut, double &volumeOut)
{
    rateOut = 0.5;
    volumeOut = 1.0;
    const QFileInfo fi(cfg);
    if (!fi.isFile() || fi.size() > (1024 * 1024))
        return;
    QFile f(cfg);
    if (!f.open(QIODevice::ReadOnly))
        return;
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(f.read(1024 * 1024), &err);
    const QJsonObject obj = (err.error == QJsonParseError::NoError && doc.isObject()) ? doc.object() : QJsonObject{};
    if (obj.contains(QLatin1String("speechRate"))) {
        const double raw = obj.value(QLatin1String("speechRate")).toDouble(0.5);
        rateOut = std::isfinite(raw) ? std::clamp(raw, 0.0, 1.0) : 0.5;
    }
    if (obj.contains(QLatin1String("speechVolume"))) {
        const double raw = obj.value(QLatin1String("speechVolume")).toDouble(1.0);
        volumeOut = std::isfinite(raw) ? std::clamp(raw, 0.0, 1.0) : 1.0;
    }
}

inline void kitReadSpeechPrefs(double &rateOut, double &volumeOut)
{
    QString cfgDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgDir.isEmpty())
        cfgDir = QDir::homePath() + QStringLiteral("/.config");
    const QString cfg = cfgDir + QStringLiteral("/ambrosia/settings.json");
    static QString s_cfg;
    static qint64 s_mtime = -2;
    static qint64 s_size = -2;
    static double s_rate = 0.5;
    static double s_volume = 1.0;
    const QFileInfo fi(cfg);
    const qint64 mt = fi.exists() ? fi.lastModified().toMSecsSinceEpoch() : -1;
    const qint64 sz = fi.exists() ? fi.size() : -1;
    if (cfg != s_cfg || mt != s_mtime || sz != s_size) {
        s_cfg = cfg;
        s_mtime = mt;
        s_size = sz;
        kitReadSpeechPrefsFrom(cfg, s_rate, s_volume);
    }
    rateOut = s_rate;
    volumeOut = s_volume;
}

inline double kitSpeechRate()
{
    double r = 0.5, v = 1.0;
    kitReadSpeechPrefs(r, v);
    return r;
}

inline double kitSpeechVolume()
{
    double r = 0.5, v = 1.0;
    kitReadSpeechPrefs(r, v);
    return v;
}

class KitSpeech
{
public:
    explicit KitSpeech(QObject *owner, std::function<void(bool)> onChanged)
        : m_owner(owner)
        , m_onChanged(std::move(onChanged))
    {
    }

    ~KitSpeech()
    {
        stop();
    }

    bool speaking() const { return m_speaking; }

    bool speak(const QString &text)
    {
        stop();
        const QString trimmed = text.trimmed();
        if (trimmed.isEmpty())
            return false;

        QString program;
        QStringList args;
        bool useStdin = false;
        m_usedSpdSay = false;
        double rate = 0.5;
        double vol = 1.0;
        kitReadSpeechPrefs(rate, vol);
        const int spdRate = std::clamp(int(std::lround((rate - 0.5) * 140.0)), -70, 70);
        const int spdVol = std::clamp(int(std::lround((vol - 0.5) * 200.0)), -100, 100);
        const int wpm = std::clamp(int(std::lround(100.0 + rate * 180.0)), 100, 280);
        const int amp = std::clamp(int(std::lround(vol * 200.0)), 0, 200);
        if (const QString p = QStandardPaths::findExecutable(QStringLiteral("spd-say")); !p.isEmpty()) {
            program = p;
            args << QStringLiteral("--wait") << QStringLiteral("-r") << QString::number(spdRate)
                 << QStringLiteral("-i") << QString::number(spdVol)
                 << QStringLiteral("--") << trimmed.left(16384);
            m_usedSpdSay = true;
        } else if (const QString p = QStandardPaths::findExecutable(QStringLiteral("espeak-ng")); !p.isEmpty()) {
            program = p;
            args << QStringLiteral("-s") << QString::number(wpm) << QStringLiteral("-a") << QString::number(amp) << QStringLiteral("--stdin");
            useStdin = true;
        } else if (const QString p = QStandardPaths::findExecutable(QStringLiteral("espeak")); !p.isEmpty()) {
            program = p;
            args << QStringLiteral("-s") << QString::number(wpm) << QStringLiteral("-a") << QString::number(amp) << QStringLiteral("--stdin");
            useStdin = true;
        } else if (const QString p = QStandardPaths::findExecutable(QStringLiteral("say")); !p.isEmpty()) {
            program = p;
            args << QStringLiteral("-r") << QString::number(wpm) << QStringLiteral("-f") << QStringLiteral("-");
            useStdin = true;
        } else {
            return false;
        }

        auto *proc = new QProcess(m_owner);
        m_proc = proc;
        setSpeaking(true);
        QObject::connect(proc, &QProcess::finished, m_owner, [this, proc](int, QProcess::ExitStatus) {
            if (m_proc == proc) {
                m_proc = nullptr;
                setSpeaking(false);
            }
            proc->deleteLater();
        });
        QObject::connect(proc, &QProcess::errorOccurred, m_owner, [this, proc](QProcess::ProcessError err) {
            if (err != QProcess::FailedToStart)
                return;
            if (m_proc == proc) {
                m_proc = nullptr;
                setSpeaking(false);
            }
            proc->deleteLater();
        });
        proc->start(program, args);
        if (useStdin) {
            proc->write(trimmed.left(65536).toUtf8());
            proc->closeWriteChannel();
        }
        return true;
    }

    void stop()
    {
        if (m_usedSpdSay) {
            m_usedSpdSay = false;
            if (const QString p = QStandardPaths::findExecutable(QStringLiteral("spd-say")); !p.isEmpty())
                QProcess::startDetached(p, {QStringLiteral("--cancel")});
        }
        if (QProcess *proc = m_proc) {
            m_proc = nullptr;
            proc->disconnect(m_owner);
            if (proc->state() != QProcess::NotRunning) {
                proc->terminate();
                if (!proc->waitForFinished(250)) {
                    proc->kill();
                    proc->waitForFinished(150);
                }
            }
            proc->deleteLater();
        }
        setSpeaking(false);
    }

private:
    void setSpeaking(bool on)
    {
        if (on == m_speaking)
            return;
        m_speaking = on;
        if (m_onChanged)
            m_onChanged(on);
    }

    QObject *m_owner = nullptr;
    std::function<void(bool)> m_onChanged;
    QPointer<QProcess> m_proc;
    bool m_speaking = false;
    bool m_usedSpdSay = false;
};
