#pragma once

#include <QCoreApplication>
#include <QClipboard>
#include <QDesktopServices>
#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImage>
#include <QMimeData>
#include <QMimeDatabase>
#include <QProcess>
#include <QStandardPaths>
#include <QString>
#include <QStringList>
#include <QTemporaryFile>
#include <QUrl>
#include <QUrlQuery>

// Shared native Ambrosia Share helpers for Preview, Photos, TextEdit, and
// Notes (File ▸ Share ▸ Mail / Messages / Notes / Add to Photos).
inline QString kitShareNormalizePath(const QString &raw)
{
    const QUrl u(raw);
    const QString local = u.isLocalFile() ? u.toLocalFile() : raw;
    if (local.isEmpty())
        return {};
    return QFileInfo(local).absoluteFilePath();
}

inline void kitShareFiles(const QString &target, const QStringList &rawPaths, const QString &subject = QString())
{
    QStringList paths;
    QList<QUrl> urls;
    for (const QString &raw : rawPaths) {
        const QString local = kitShareNormalizePath(raw.trimmed());
        if (local.isEmpty())
            continue;
        paths << local;
        urls << QUrl::fromLocalFile(local);
    }
    if (paths.isEmpty())
        return;

    const QString kind = target.trimmed().toLower();
    if (kind == QLatin1String("photos")) {
        if (!QStandardPaths::findExecutable(QStringLiteral("ambrosia-photos")).isEmpty())
            QProcess::startDetached(QStringLiteral("ambrosia-photos"), QStringList{QStringLiteral("--")} + paths);
        return;
    }

    if (kind == QLatin1String("mail")) {
        QStringList names;
        for (const QString &p : std::as_const(paths))
            names << QFileInfo(p).fileName();
        QUrl mailto(QStringLiteral("mailto:"));
        QUrlQuery q;
        q.addQueryItem(QStringLiteral("subject"),
            !subject.trimmed().isEmpty() ? subject.trimmed()
                : (names.size() == 1 ? names.constFirst() : QCoreApplication::translate("Ambrosia", "%1 items").arg(names.size())));
        if (!QStandardPaths::findExecutable(QStringLiteral("ambrosia-mail")).isEmpty()) {
            mailto.setQuery(q);
            QStringList args;
            for (const QString &p : std::as_const(paths))
                args << QStringLiteral("--attach") << p;
            args << QStringLiteral("--") << mailto.toString();
            QProcess::startDetached(QStringLiteral("ambrosia-mail"), args);
        } else {
            q.addQueryItem(QStringLiteral("body"), paths.join(QLatin1Char('\n')));
            mailto.setQuery(q);
            QDesktopServices::openUrl(mailto);
        }
        return;
    }

    if (kind == QLatin1String("notes")) {
        if (!QStandardPaths::findExecutable(QStringLiteral("ambrosia-notes")).isEmpty())
            QProcess::startDetached(QStringLiteral("ambrosia-notes"), QStringList{QStringLiteral("--")} + paths);
        return;
    }

    if (kind == QLatin1String("messages")) {
        auto *mime = new QMimeData();
        mime->setUrls(urls);
        mime->setText(paths.join(QLatin1Char('\n')));
        const QFileInfo firstInfo(paths.constFirst());
        if (paths.size() == 1 && firstInfo.isFile() && firstInfo.size() <= 32 * 1024 * 1024
            && QMimeDatabase().mimeTypeForFile(paths.constFirst(), QMimeDatabase::MatchExtension).name().startsWith(QLatin1String("image/"))) {
            const QImage img(paths.constFirst());
            if (!img.isNull())
                mime->setImageData(img);
        }
        if (auto *cb = QGuiApplication::clipboard())
            cb->setMimeData(mime);
        else
            delete mime;
        if (!QStandardPaths::findExecutable(QStringLiteral("ambrosia-messages")).isEmpty()) {
            QUrl sms(QStringLiteral("sms:"));
            QUrlQuery q;
            q.addQueryItem(QStringLiteral("body"), paths.join(QLatin1Char('\n')));
            sms.setQuery(q);
            QProcess::startDetached(QStringLiteral("ambrosia-messages"), {sms.toString()});
        }
    }
}

inline void kitShareText(const QString &target, const QString &subject, const QString &body)
{
    const QString title = subject.trimmed();
    const QString text = body.trimmed();
    if (title.isEmpty() && text.isEmpty())
        return;

    const QString kind = target.trimmed().toLower();
    if (kind == QLatin1String("mail")) {
        QUrl mailto(QStringLiteral("mailto:"));
        QUrlQuery q;
        if (!title.isEmpty())
            q.addQueryItem(QStringLiteral("subject"), title);
        if (!text.isEmpty())
            q.addQueryItem(QStringLiteral("body"), text);
        mailto.setQuery(q);
        if (!QStandardPaths::findExecutable(QStringLiteral("ambrosia-mail")).isEmpty())
            QProcess::startDetached(QStringLiteral("ambrosia-mail"), {mailto.toString()});
        else
            QDesktopServices::openUrl(mailto);
        return;
    }

    if (kind == QLatin1String("notes")) {
        const QString combined = (!title.isEmpty() && !text.isEmpty() && !text.startsWith(title))
            ? (title + QStringLiteral("\n\n") + text)
            : (text.isEmpty() ? title : text);
        if (auto *cb = QGuiApplication::clipboard())
            cb->setText(combined);
        const QString exe = QStandardPaths::findExecutable(QStringLiteral("ambrosia-notes"));
        if (!exe.isEmpty()) {
            QString tmpBase = QStandardPaths::writableLocation(QStandardPaths::RuntimeLocation);
            if (tmpBase.isEmpty()) {
                tmpBase = QStandardPaths::writableLocation(QStandardPaths::GenericCacheLocation);
                if (tmpBase.isEmpty())
                    tmpBase = QDir::tempPath();
                else {
                    tmpBase += QStringLiteral("/ambrosia");
                    QDir().mkpath(tmpBase);
                }
            }
            QTemporaryFile tmp(tmpBase + QStringLiteral("/ambrosia-share-note-XXXXXX.txt"));
            tmp.setAutoRemove(false);
            if (tmp.open()) {
                tmp.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
                const QByteArray payload = combined.toUtf8();
                const bool wroteAll = (tmp.write(payload) == payload.size()) && tmp.flush();
                const QString path = tmp.fileName();
                tmp.close();
                if (wroteAll) {
                    QProcess::startDetached(exe, {QStringLiteral("--"), path});
                } else {
                    QFile::remove(path);
                    QProcess::startDetached(exe, {QStringLiteral("--new")});
                }
            } else {
                QProcess::startDetached(exe, {QStringLiteral("--new")});
            }
        }
        return;
    }

    if (kind == QLatin1String("messages")) {
        const QString combined = (!title.isEmpty() && !text.isEmpty() && !text.startsWith(title))
            ? (title + QStringLiteral("\n\n") + text)
            : (text.isEmpty() ? title : text);
        if (auto *cb = QGuiApplication::clipboard())
            cb->setText(combined);
        const QString exe = QStandardPaths::findExecutable(QStringLiteral("ambrosia-messages"));
        if (!exe.isEmpty()) {
            QUrl sms(QStringLiteral("sms:"));
            QUrlQuery q;
            q.addQueryItem(QStringLiteral("body"), combined);
            sms.setQuery(q);
            QProcess::startDetached(exe, {sms.toString()});
        }
    }
}
