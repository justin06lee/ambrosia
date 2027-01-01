#include "app.h"
#include "../../kit/clock.h"
#include "../../kit/highlight.h"
#include "../../kit/kwin_compat.h"
#include "../../kit/reveal.h"
#include "../../kit/titlebar.h"
#include "shadow.h"
#include "../../kit/placing.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QClipboard>
#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QGuiApplication>
#include <QImage>
#include <QJsonDocument>
#include <QJsonObject>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPalette>
#include <QPdfWriter>
#include <QProcess>
#include <QQuickWindow>
#include <QStandardPaths>
#include <QStyleHints>
#include <QTimer>
#include <QUrl>
#include <QUuid>
#include <QWindow>

#include <cmath>
#include <cstdio>
#include <pwd.h>
#include <unistd.h>

App *App::s_instance = nullptr;

App::App(const Options &options, QObject *parent)
    : QObject(parent)
    , m_options(options)
{
    s_instance = this;
    // Prefer the signed-in Apple Account display name from ~/.config/ambrosia/icloud.json
    {
        QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
        if (cfg.isEmpty())
            cfg = QDir::homePath() + QStringLiteral("/.config");
        const QString icPath = cfg + QStringLiteral("/ambrosia/icloud.json");
        QFile f(icPath);
        if (QFileInfo(icPath).isFile() && f.open(QIODevice::ReadOnly)) {
            static constexpr qint64 kMaxIcloudBytes = 1 << 20;
            const QByteArray raw = f.read(kMaxIcloudBytes + 1);
            QJsonParseError err;
            const QJsonDocument doc = raw.size() <= kMaxIcloudBytes ? QJsonDocument::fromJson(raw, &err) : QJsonDocument{};
            const QJsonObject obj = (err.error == QJsonParseError::NoError && doc.isObject()) ? doc.object() : QJsonObject{};
            if (obj.value(QStringLiteral("signedIn")).toBool(false)) {
                const QString dn = obj.value(QStringLiteral("displayName")).toString().trimmed();
                if (!dn.isEmpty())
                    m_userName = dn;
            }
        }
    }
    if (m_userName.isEmpty()) {
        if (passwd *pw = getpwuid(getuid())) {
            const QString gecos = QString::fromLocal8Bit(pw->pw_gecos).section(QLatin1Char(','), 0, 0).trimmed();
            m_userName = gecos.isEmpty() ? QString::fromLocal8Bit(pw->pw_name) : gecos;
        }
    }
    if (m_userName.isEmpty())
        m_userName = qEnvironmentVariable("USER", QStringLiteral("User"));
    const QStringList parts = m_userName.split(QLatin1Char(' '), Qt::SkipEmptyParts);
    if (parts.size() >= 2)
        m_userInitials = (parts.first().left(1) + parts.last().left(1)).toUpper();
    else
        m_userInitials = m_userName.left(2).toUpper();

    updateDark();
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::updateDark);
    kitWatchPalette(this, [this] { updateDark(); emit accentChanged(); });
    kitWatchHighlight(this, [this] { emit accentChanged(); });
}

QColor App::accent() const
{
    if (!m_options.appearance.isEmpty())
        return {};
    return kitAccentColor();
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
    return QStringLiteral(MUSIC_VERSION);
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
    if (!window)
        return;
    if (auto *shadow = makeShadow(window, radius, window->effectiveDevicePixelRatio())) {
        shadow->setWindow(window);
        shadow->create();
    }
}

void App::shown(QQuickWindow *window)
{
    if (!window || m_options.grab.isEmpty())
        return;
    QTimer::singleShot(450, window, [this, window]() {
        finishGrab(window, m_options.grab);
    });
}

void App::finishGrab(QQuickWindow *window, const QString &path)
{
    if (!window || path.isEmpty())
        return;
    const QImage shot = window->grabWindow();
    shot.save(path);
    QCoreApplication::quit();
}

void App::activate(QQuickWindow *window)
{
    kitActivateWindow(window);
}

void App::chooseFiles()
{
    if (m_choosing)
        return;
    m_choosing = true;
    auto *dialog = new QFileDialog(nullptr, QCoreApplication::translate("Ambrosia", "Import Music"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setNameFilter(QCoreApplication::translate("Ambrosia", "Audio Files (*.mp3 *.flac *.m4a *.m4b *.alac *.aac *.ogg *.oga *.opus *.wav *.aiff *.aif *.wv *.ape *.dsf *.dff);;All Files (*)"));
    const QString music = QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
    if (!music.isEmpty() && QFileInfo(music).isDir())
        dialog->setDirectory(music);
    else
        dialog->setDirectory(QDir::homePath());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        m_choosing = false;
        if (result == QDialog::Accepted) {
            const QStringList chosen = dialog->selectedFiles();
            if (!chosen.isEmpty())
                Q_EMIT filesChosen(chosen);
        }
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

void App::chooseMediaFolder(QQuickWindow *parent, const QString &current)
{
    if (m_choosing)
        return;
    m_choosing = true;
    auto *dialog = new QFileDialog(nullptr, QCoreApplication::translate("Ambrosia", "Change Media Folder Location"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::Directory);
    dialog->setOption(QFileDialog::ShowDirsOnly, true);
    QString start = current.trimmed();
    const QString home = QDir::homePath();
    if (start == QLatin1String("~"))
        start = home;
    else if (start.startsWith(QLatin1String("~/")))
        start = home + start.mid(1);
    if (!start.isEmpty() && QFileInfo(start).isDir()) {
        dialog->setDirectory(start);
    } else {
        const QString music = QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
        dialog->setDirectory((!music.isEmpty() && QFileInfo(music).isDir()) ? music : home);
    }
    connect(dialog, &QFileDialog::finished, this, [this, dialog, home](int result) {
        m_choosing = false;
        if (result == QDialog::Accepted && !dialog->selectedFiles().isEmpty()) {
            const QString chosen = QFileInfo(dialog->selectedFiles().constFirst()).absoluteFilePath();
            if (!chosen.isEmpty() && QFileInfo(chosen).isDir()) {
                QString shown = chosen;
                if (chosen == home)
                    shown = QStringLiteral("~");
                else if (chosen.startsWith(home + QLatin1Char('/')))
                    shown = QStringLiteral("~") + chosen.mid(home.size());
                Q_EMIT mediaFolderChosen(shown, chosen);
            }
        }
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        QWindow *owner = parent ? static_cast<QWindow *>(parent) : QGuiApplication::focusWindow();
        if (owner)
            handle->setTransientParent(owner);
    }
    dialog->open();
}

void App::chooseImportPlaylist()
{
    auto *dialog = new QFileDialog(nullptr, QCoreApplication::translate("Ambrosia", "Import Playlist"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFile);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setNameFilter(QCoreApplication::translate("Ambrosia", "Playlists (*.m3u8 *.m3u);;All Files (*)"));
    const QString music = QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
    if (!music.isEmpty() && QFileInfo(music).isDir())
        dialog->setDirectory(music);
    else
        dialog->setDirectory(QDir::homePath());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        if (result == QDialog::Accepted && !dialog->selectedFiles().isEmpty())
            Q_EMIT importPlaylistChosen(dialog->selectedFiles().first());
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

void App::chooseExportPlaylist(const QString &suggestedName)
{
    auto *dialog = new QFileDialog(nullptr, QCoreApplication::translate("Ambrosia", "Export Playlist"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    dialog->setFileMode(QFileDialog::AnyFile);
    dialog->setDefaultSuffix(QStringLiteral("m3u8"));
    dialog->setNameFilter(QCoreApplication::translate("Ambrosia", "M3U8 Playlist (*.m3u8);;M3U Playlist (*.m3u);;All Files (*)"));
    const QString music = QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
    const QString dir = (!music.isEmpty() && QFileInfo(music).isDir()) ? music : QDir::homePath();
    QString safe = suggestedName.trimmed();
    safe.remove(QChar(0));
    safe.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char('\\'), QLatin1Char('-'));
    if (safe.isEmpty() || safe == QLatin1String(".") || safe == QLatin1String(".."))
        safe = QStringLiteral("Playlist");
    dialog->setDirectory(dir);
    dialog->selectFile(safe.endsWith(QLatin1String(".m3u8"), Qt::CaseInsensitive) ? safe : safe + QStringLiteral(".m3u8"));
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        if (result == QDialog::Accepted && !dialog->selectedFiles().isEmpty())
            Q_EMIT exportPlaylistChosen(dialog->selectedFiles().first());
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

QString App::formatTime(qint64 ms) const
{
    if (ms < 0)
        ms = 0;
    const qint64 secs = ms / 1000;
    const qint64 hours = secs / 3600;
    const qint64 mins = (secs % 3600) / 60;
    const qint64 rem = secs % 60;
    if (hours > 0)
        return QStringLiteral("%1:%2:%3").arg(hours).arg(mins, 2, 10, QLatin1Char('0')).arg(rem, 2, 10, QLatin1Char('0'));
    return QStringLiteral("%1:%2").arg(mins).arg(rem, 2, 10, QLatin1Char('0'));
}

bool App::makePrintPdf(const QString &title, int mode, const QString &theme, const QVariantList &tracks, const QUrl &target, const QSizeF &paper) const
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
        const QString heading = title.trimmed().isEmpty() ? QCoreApplication::translate("Ambrosia", "Music Library") : title.trimmed();
        pdf.setTitle(heading);

        QPainter painter(&pdf);
        if (!painter.isActive()) {
            QFile::remove(tmpPath);
            return false;
        }
        painter.setRenderHint(QPainter::Antialiasing, true);

        auto makeFont = [](qreal pt, QFont::Weight w = QFont::Normal) {
            QFont f(QStringLiteral("Inter"));
            f.setPointSizeF(pt);
            f.setWeight(w);
            return f;
        };

        const qreal margin = 44.0;
        const QRectF area(margin, margin, pw - 2.0 * margin, ph - 2.0 * margin);

        if (mode == 0) {
            // CD jewel case insert: 4.75 x 4.75 in (342 x 342 pt) centered frame.
            const qreal box = qMin(342.0, qMin(area.width(), area.height()));
            const QRectF insertRect(area.left() + (area.width() - box) / 2.0, area.top() + 20.0, box, box);
            painter.setPen(QPen(QColor(QStringLiteral("#b0b0b5")), 0.75, Qt::DashLine));
            painter.setBrush(Qt::white);
            painter.drawRect(insertRect);

            qreal y = insertRect.top() + 18.0;
            const qreal x = insertRect.left() + 16.0;
            const qreal w = insertRect.width() - 32.0;
            painter.setFont(makeFont(13.0, QFont::Bold));
            painter.setPen(QColor(QStringLiteral("#111111")));
            painter.drawText(QRectF(x, y, w, 18.0), Qt::AlignLeft | Qt::AlignVCenter, heading);
            y += 18.0;
            painter.setFont(makeFont(8.5));
            painter.setPen(QColor(QStringLiteral("#6e6e73")));
            painter.drawText(QRectF(x, y, w, 13.0), Qt::AlignLeft | Qt::AlignVCenter,
                             tracks.size() == 1
                                 ? QCoreApplication::translate("Ambrosia", "%1 · 1 song").arg(theme.trimmed().isEmpty() ? QCoreApplication::translate("Ambrosia", "CD Insert") : theme.trimmed())
                                 : QCoreApplication::translate("Ambrosia", "%1 · %2 songs").arg(theme.trimmed().isEmpty() ? QCoreApplication::translate("Ambrosia", "CD Insert") : theme.trimmed()).arg(tracks.size()));
            y += 17.0;
            painter.setPen(QPen(QColor(QStringLiteral("#d2d2d7")), 0.5));
            painter.drawLine(QPointF(x, y), QPointF(x + w, y));
            y += 8.0;

            painter.setFont(makeFont(8.5));
            int idx = 1;
            for (const QVariant &v : tracks) {
                if (y + 13.0 > insertRect.bottom() - 12.0)
                    break;
                const QVariantMap t = v.toMap();
                const QString name = t.value(QStringLiteral("title")).toString();
                const QString dur = formatTime(t.value(QStringLiteral("durationMs")).toLongLong());
                painter.setPen(QColor(QStringLiteral("#111111")));
                painter.drawText(QRectF(x, y, w - 42.0, 13.0), Qt::AlignLeft | Qt::AlignVCenter,
                                 QStringLiteral("%1. %2").arg(idx).arg(name));
                painter.setPen(QColor(QStringLiteral("#6e6e73")));
                painter.drawText(QRectF(x + w - 40.0, y, 40.0, 13.0), Qt::AlignRight | Qt::AlignVCenter, dur);
                y += 13.5;
                ++idx;
            }
        } else {
            auto drawHeader = [&](const QString &subtitle) -> qreal {
                qreal y = area.top();
                painter.setFont(makeFont(15.0, QFont::Bold));
                painter.setPen(QColor(QStringLiteral("#111111")));
                painter.drawText(QRectF(area.left(), y, area.width() - 110.0, 22.0), Qt::AlignLeft | Qt::AlignVCenter, heading);
                painter.setFont(makeFont(9.0));
                painter.setPen(QColor(QStringLiteral("#6e6e73")));
                painter.drawText(QRectF(area.left(), y, area.width(), 22.0), Qt::AlignRight | Qt::AlignVCenter,
                                 kitFormatMediumDate(QDateTime::currentDateTime().date()));
                y += 22.0;
                painter.drawText(QRectF(area.left(), y, area.width(), 14.0), Qt::AlignLeft | Qt::AlignVCenter, subtitle);
                y += 18.0;
                painter.setPen(QPen(QColor(QStringLiteral("#d2d2d7")), 0.75));
                painter.drawLine(QPointF(area.left(), y), QPointF(area.right(), y));
                return y + 10.0;
            };

            if (mode == 2) {
                // Album list grouped by album name.
                QMap<QString, QVariantList> albums;
                for (const QVariant &v : tracks) {
                    const QVariantMap t = v.toMap();
                    const QString alb = t.value(QStringLiteral("album")).toString().trimmed();
                    albums[alb.isEmpty() ? QCoreApplication::translate("Ambrosia", "Unknown Album") : alb].append(t);
                }
                qreal y = drawHeader(albums.size() == 1
                                         ? QCoreApplication::translate("Ambrosia", "Album List · 1 album")
                                         : QCoreApplication::translate("Ambrosia", "Album List · %1 albums").arg(albums.size()));
                for (auto it = albums.cbegin(); it != albums.cend(); ++it) {
                    const QVariantList &alTracks = it.value();
                    qint64 totalMs = 0;
                    QString artist;
                    for (const QVariant &tv : alTracks) {
                        const QVariantMap tm = tv.toMap();
                        totalMs += qMax<qint64>(0, tm.value(QStringLiteral("durationMs")).toLongLong());
                        if (artist.isEmpty())
                            artist = tm.value(QStringLiteral("artist")).toString().trimmed();
                    }
                    if (y + 34.0 > area.bottom()) {
                        pdf.newPage();
                        y = area.top();
                    }
                    painter.setFont(makeFont(11.0, QFont::DemiBold));
                    painter.setPen(QColor(QStringLiteral("#111111")));
                    painter.drawText(QRectF(area.left(), y, area.width() - 90.0, 16.0), Qt::AlignLeft | Qt::AlignVCenter, it.key());
                    painter.setFont(makeFont(9.0));
                    painter.setPen(QColor(QStringLiteral("#6e6e73")));
                    painter.drawText(QRectF(area.left(), y, area.width(), 16.0), Qt::AlignRight | Qt::AlignVCenter,
                                     alTracks.size() == 1
                                         ? QCoreApplication::translate("Ambrosia", "1 song · %1").arg(formatTime(totalMs))
                                         : QCoreApplication::translate("Ambrosia", "%1 songs · %2").arg(alTracks.size()).arg(formatTime(totalMs)));
                    y += 16.0;
                    if (!artist.isEmpty()) {
                        painter.drawText(QRectF(area.left(), y, area.width(), 13.0), Qt::AlignLeft | Qt::AlignVCenter, artist);
                        y += 14.0;
                    }
                    int n = 1;
                    for (const QVariant &tv : alTracks) {
                        if (y + 14.0 > area.bottom()) {
                            pdf.newPage();
                            y = area.top();
                        }
                        const QVariantMap tm = tv.toMap();
                        painter.setFont(makeFont(9.0));
                        painter.setPen(QColor(QStringLiteral("#222222")));
                        painter.drawText(QRectF(area.left() + 14.0, y, area.width() - 68.0, 14.0), Qt::AlignLeft | Qt::AlignVCenter,
                                         QStringLiteral("%1. %2").arg(n).arg(tm.value(QStringLiteral("title")).toString()));
                        painter.setPen(QColor(QStringLiteral("#6e6e73")));
                        painter.drawText(QRectF(area.right() - 48.0, y, 48.0, 14.0), Qt::AlignRight | Qt::AlignVCenter,
                                         formatTime(tm.value(QStringLiteral("durationMs")).toLongLong()));
                        y += 14.5;
                        ++n;
                    }
                    y += 8.0;
                }
            } else {
                // Song list table.
                qint64 totalMs = 0;
                for (const QVariant &v : tracks)
                    totalMs += qMax<qint64>(0, v.toMap().value(QStringLiteral("durationMs")).toLongLong());
                qreal y = drawHeader(tracks.size() == 1
                                         ? QCoreApplication::translate("Ambrosia", "Song List · 1 song · %1").arg(formatTime(totalMs))
                                         : QCoreApplication::translate("Ambrosia", "Song List · %1 songs · %2").arg(tracks.size()).arg(formatTime(totalMs)));

                const qreal colNum = 28.0;
                const qreal colTime = 52.0;
                const qreal avail = area.width() - colNum - colTime;
                const qreal colTitle = avail * 0.42;
                const qreal colArtist = avail * 0.28;
                const qreal colAlbum = avail - colTitle - colArtist;

                auto drawCols = [&](qreal cy) {
                    painter.setFont(makeFont(8.5, QFont::DemiBold));
                    painter.setPen(QColor(QStringLiteral("#6e6e73")));
                    painter.drawText(QRectF(area.left(), cy, colNum, 15.0), Qt::AlignLeft | Qt::AlignVCenter, QStringLiteral("#"));
                    painter.drawText(QRectF(area.left() + colNum, cy, colTitle - 8.0, 15.0), Qt::AlignLeft | Qt::AlignVCenter, QCoreApplication::translate("Ambrosia", "Title"));
                    painter.drawText(QRectF(area.left() + colNum + colTitle, cy, colArtist - 8.0, 15.0), Qt::AlignLeft | Qt::AlignVCenter, QCoreApplication::translate("Ambrosia", "Artist"));
                    painter.drawText(QRectF(area.left() + colNum + colTitle + colArtist, cy, colAlbum - 8.0, 15.0), Qt::AlignLeft | Qt::AlignVCenter, QCoreApplication::translate("Ambrosia", "Album"));
                    painter.drawText(QRectF(area.right() - colTime, cy, colTime, 15.0), Qt::AlignRight | Qt::AlignVCenter, QCoreApplication::translate("Ambrosia", "Time"));
                };
                drawCols(y);
                y += 17.0;

                int rowIdx = 1;
                for (const QVariant &v : tracks) {
                    if (y + 16.0 > area.bottom()) {
                        pdf.newPage();
                        y = area.top();
                        drawCols(y);
                        y += 17.0;
                    }
                    if (rowIdx % 2 == 0)
                        painter.fillRect(QRectF(area.left(), y, area.width(), 16.0), QColor(QStringLiteral("#f5f5f7")));
                    const QVariantMap t = v.toMap();
                    const QFontMetricsF fm(makeFont(9.0));
                    painter.setFont(makeFont(9.0));
                    painter.setPen(QColor(QStringLiteral("#6e6e73")));
                    painter.drawText(QRectF(area.left(), y, colNum, 16.0), Qt::AlignLeft | Qt::AlignVCenter, QString::number(rowIdx));
                    painter.setPen(QColor(QStringLiteral("#111111")));
                    painter.drawText(QRectF(area.left() + colNum, y, colTitle - 8.0, 16.0), Qt::AlignLeft | Qt::AlignVCenter,
                                     fm.elidedText(t.value(QStringLiteral("title")).toString(), Qt::ElideRight, colTitle - 8.0));
                    painter.drawText(QRectF(area.left() + colNum + colTitle, y, colArtist - 8.0, 16.0), Qt::AlignLeft | Qt::AlignVCenter,
                                     fm.elidedText(t.value(QStringLiteral("artist")).toString(), Qt::ElideRight, colArtist - 8.0));
                    painter.drawText(QRectF(area.left() + colNum + colTitle + colArtist, y, colAlbum - 8.0, 16.0), Qt::AlignLeft | Qt::AlignVCenter,
                                     fm.elidedText(t.value(QStringLiteral("album")).toString(), Qt::ElideRight, colAlbum - 8.0));
                    painter.setPen(QColor(QStringLiteral("#6e6e73")));
                    painter.drawText(QRectF(area.right() - colTime, y, colTime, 16.0), Qt::AlignRight | Qt::AlignVCenter,
                                     formatTime(t.value(QStringLiteral("durationMs")).toLongLong()));
                    y += 16.5;
                    ++rowIdx;
                }
            }
        }
        painter.end();
    }

    if (std::rename(QFile::encodeName(tmpPath).constData(), QFile::encodeName(path).constData()) != 0) {
        QFile::remove(tmpPath);
        return false;
    }
    return true;
}

void App::revealInFiles(const QString &path) const
{
    kitRevealInFiles(path, false);
}

void App::copyText(const QString &text) const
{
    if (auto *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

void App::notifySong(const QString &title, const QString &artist, const QString &album) const
{
    if (title.trimmed().isEmpty())
        return;
    QString body = artist.trimmed();
    if (!album.trimmed().isEmpty())
        body = body.isEmpty() ? album.trimmed() : (body + QStringLiteral(" — ") + album.trimmed());
    QProcess::startDetached(QStringLiteral("notify-send"),
                            {QStringLiteral("-a"), QStringLiteral("Music"),
                             QStringLiteral("-i"), QStringLiteral("org.ambrosia.music"),
                             QStringLiteral("--"), title.trimmed(), body});
}

void App::Show(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT raiseRequested();
    if (!files.isEmpty())
        Q_EMIT filesChosen(files);
}
