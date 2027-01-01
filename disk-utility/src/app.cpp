#include "app.h"
#include "../../kit/clock.h"
#include "../../kit/highlight.h"
#include "../../kit/reveal.h"
#include "../../kit/titlebar.h"
#include "shadow.h"

#include "../../kit/kwin_compat.h"

#include <QClipboard>
#include <QCoreApplication>
#include <QDateTime>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QFont>
#include <QGuiApplication>
#include <QMarginsF>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPalette>
#include <QPdfWriter>
#include <QQmlEngine>
#include <QRandomGenerator>
#include <QSaveFile>
#include <QStandardPaths>
#include <QStyleHints>
#include <QTimer>
#include <QUuid>
#include <QWindow>
#include <cmath>
#include <cstdio>

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    kitWatchPalette(this, [this] { emit appearanceChanged(); });
    kitWatchHighlight(this, [this] { emit appearanceChanged(); });
}

App *App::create(QQmlEngine *, QJSEngine *)
{
    return s_instance;
}

bool App::dark() const
{
    if (!m_options.appearance.isEmpty())
        return m_options.appearance == QLatin1String("dark");
    return QGuiApplication::styleHints()->colorScheme() == Qt::ColorScheme::Dark;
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

bool App::wallpaperTint() const
{
    return kitWallpaperTint();
}

QString App::wallpaperColor() const
{
    return kitWallpaperColor(dark());
}

void App::titleBarDoubleClick(QQuickWindow *window) const
{
    kitTitleBarDoubleClick(window);
}

void App::offerWindowMenu(int localX, int localY) const
{
    kitOfferWindowMenu(localX, localY);
}

bool App::offscreen() const
{
    return QGuiApplication::platformName() == QLatin1String("offscreen");
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || QGuiApplication::platformName() == QLatin1String("offscreen"))
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("Disk Utility: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    // A moment in, so the disks have been read and drawn.
    QTimer::singleShot(kitGrabDelayMs(1500), window, [this, window] {
        window->grabWindow().save(m_options.grab);
        QGuiApplication::quit();
    });
}

void App::activate(QQuickWindow *window)
{
    kitActivateWindow(window);
}

void App::reveal(const QString &path)
{
    kitRevealInFiles(path, true);
}

void App::Open(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    QList<QUrl> urls;
    for (const QString &file : files)
        urls << QUrl(file);
    Q_EMIT openRequested(urls);
}

void App::chooseImage()
{
    if (m_choosing)
        return;
    m_choosing = true;
    auto *dialog = new QFileDialog(nullptr, QCoreApplication::translate("Ambrosia", "Open Disk Image"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFile);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setLabelText(QFileDialog::Accept, QCoreApplication::translate("Ambrosia", "Open"));
    dialog->setNameFilters({QCoreApplication::translate("Ambrosia", "Disk Images (*.iso *.img *.raw *.dmg *.qcow2 *.vmdk *.vdi)"), QCoreApplication::translate("Ambrosia", "All Files (*)")});
    const QStringList downloads = QStandardPaths::standardLocations(QStandardPaths::DownloadLocation);
    if (!downloads.isEmpty())
        dialog->setDirectory(downloads.first());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        m_choosing = false;
        if (result == QDialog::Accepted && !dialog->selectedUrls().isEmpty())
            Q_EMIT imageChosen(dialog->selectedUrls().constFirst());
        else
            Q_EMIT imageChosen(QUrl());
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

QVariantList App::places() const
{
    QVariantList places;
    QStringList seen;
    for (const auto where : {QStandardPaths::DesktopLocation, QStandardPaths::DocumentsLocation, QStandardPaths::DownloadLocation, QStandardPaths::HomeLocation}) {
        const QString path = QStandardPaths::writableLocation(where);
        if (path.isEmpty() || seen.contains(path) || !QFileInfo(path).isDir())
            continue;
        seen << path;
        places << QVariantMap{{QStringLiteral("name"), folderName(path)}, {QStringLiteral("path"), path}};
    }
    return places;
}

QString App::folderName(const QString &path) const
{
    const QString clean = QDir::cleanPath(path);
    if (clean == QLatin1String("/"))
        return QCoreApplication::translate("Ambrosia", "Computer");
    return QFileInfo(clean).fileName();
}

bool App::exists(const QString &path) const
{
    return QFileInfo::exists(path);
}

QString App::localPath(const QUrl &url) const
{
    return url.isLocalFile() ? url.toLocalFile() : url.toString();
}

qint64 App::fileSize(const QString &path) const
{
    const QString local = path.startsWith(QLatin1String("file://")) ? QUrl(path).toLocalFile() : path;
    const QFileInfo fi(local);
    return (fi.exists() && fi.isFile()) ? fi.size() : 0;
}

void App::chooseFolder(const QString &from)
{
    if (m_choosing)
        return;
    m_choosing = true;
    auto *dialog = new QFileDialog(nullptr, QCoreApplication::translate("Ambrosia", "Choose a Folder"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::Directory);
    dialog->setOption(QFileDialog::ShowDirsOnly, true);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setLabelText(QFileDialog::Accept, QCoreApplication::translate("Ambrosia", "Choose"));
    if (!from.isEmpty())
        dialog->setDirectory(from);
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        m_choosing = false;
        if (result == QDialog::Accepted && !dialog->selectedUrls().isEmpty() && dialog->selectedUrls().constFirst().isLocalFile())
            Q_EMIT folderChosen(dialog->selectedUrls().constFirst().toLocalFile());
        else
            Q_EMIT folderChosen(QString());
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

void App::copyText(const QString &text) const
{
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

bool App::makePrintPdf(const QString &title, const QString &subtitle, const QVariantList &rows, const QUrl &target, const QSizeF &paper) const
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
        const QString heading = title.trimmed().isEmpty() ? QCoreApplication::translate("Ambrosia", "Disk Utility Info") : title.trimmed();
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
        const qreal keyW = qMin<qreal>(area.width() * 0.36, 185.0);
        const qreal valW = area.width() - keyW - 14.0;
        qreal y = area.top();

        painter.setFont(makeFont(QStringLiteral("Inter"), 14.0, QFont::DemiBold));
        painter.setPen(QColor(QStringLiteral("#111111")));
        painter.drawText(QRectF(area.left(), y, area.width() - 120.0, 20.0), Qt::AlignLeft | Qt::AlignVCenter, heading);
        painter.setFont(makeFont(QStringLiteral("Inter"), 9.0));
        painter.setPen(QColor(QStringLiteral("#6e6e73")));
        painter.drawText(QRectF(area.left(), y, area.width(), 20.0), Qt::AlignRight | Qt::AlignVCenter,
                         kitFormatShortDateTime(QDateTime::currentDateTime()));
        y += 20.0;
        if (!subtitle.trimmed().isEmpty()) {
            painter.setFont(makeFont(QStringLiteral("Inter"), 9.5));
            painter.setPen(QColor(QStringLiteral("#6e6e73")));
            painter.drawText(QRectF(area.left(), y, area.width(), 15.0), Qt::AlignLeft | Qt::AlignVCenter, subtitle.trimmed());
            y += 18.0;
        } else {
            y += 6.0;
        }
        painter.setPen(QPen(QColor(QStringLiteral("#d2d2d7")), 0.75));
        painter.drawLine(QPointF(area.left(), y), QPointF(area.right(), y));
        y += 12.0;

        const QFont keyFont = makeFont(QStringLiteral("Inter"), 9.5, QFont::DemiBold);
        const QFont valFont = makeFont(QStringLiteral("Inter"), 9.5);

        for (int i = 0; i < rows.size(); ++i) {
            const QStringList pair = rows[i].toStringList();
            const QString k = pair.size() > 0 ? pair[0] : QString();
            const QString v = pair.size() > 1 ? pair[1] : QString();
            painter.setFont(keyFont);
            const QRectF kb = painter.boundingRect(QRectF(0, 0, keyW, 2000.0), Qt::AlignLeft | Qt::TextWordWrap, k);
            painter.setFont(valFont);
            const QRectF vb = painter.boundingRect(QRectF(0, 0, valW, 2000.0), Qt::AlignLeft | Qt::TextWordWrap, v);
            const qreal rh = qMax<qreal>(18.0, qMax(kb.height(), vb.height()) + 6.0);
            if (y + rh > area.bottom() && y > area.top() + 30.0) {
                pdf.newPage();
                y = area.top();
            }
            if ((i % 2) == 0)
                painter.fillRect(QRectF(area.left(), y, area.width(), rh), QColor(QStringLiteral("#f7f7f9")));
            painter.setFont(keyFont);
            painter.setPen(QColor(QStringLiteral("#3a3a3c")));
            painter.drawText(QRectF(area.left() + 6.0, y + 3.0, keyW - 6.0, rh - 6.0), Qt::AlignLeft | Qt::TextWordWrap, k);
            painter.setFont(valFont);
            painter.setPen(QColor(QStringLiteral("#111111")));
            painter.drawText(QRectF(area.left() + keyW + 10.0, y + 3.0, valW - 4.0, rh - 6.0), Qt::AlignLeft | Qt::TextWordWrap, v);
            y += rh;
        }
        painter.end();
    }

    if (std::rename(QFile::encodeName(tmpPath).constData(), QFile::encodeName(path).constData()) != 0) {
        QFile::remove(tmpPath);
        return false;
    }
    return true;
}

QString App::generateStrongPassword() const
{
    static constexpr char kAlphabet[] = "abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    static constexpr quint32 kAlphaLen = static_cast<quint32>(sizeof(kAlphabet) - 1);
    QRandomGenerator *rng = QRandomGenerator::system();
    QString out;
    out.reserve(19);
    for (int g = 0; g < 4; ++g) {
        if (g > 0)
            out.append(QLatin1Char('-'));
        for (int i = 0; i < 4; ++i)
            out.append(QLatin1Char(kAlphabet[rng->bounded(kAlphaLen)]));
    }
    return out;
}

void App::saveTextFile(const QString &suggestedName, const QString &content)
{
    if (m_choosing)
        return;
    m_choosing = true;
    auto *dialog = new QFileDialog(nullptr, QCoreApplication::translate("Ambrosia", "Save Disk Info"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    dialog->setFileMode(QFileDialog::AnyFile);
    dialog->setDefaultSuffix(QStringLiteral("txt"));
    dialog->setNameFilters({QCoreApplication::translate("Ambrosia", "Text Files (*.txt)"), QCoreApplication::translate("Ambrosia", "All Files (*)")});
    QString dir = QStandardPaths::writableLocation(QStandardPaths::DesktopLocation);
    if (dir.isEmpty() || !QFileInfo(dir).isDir())
        dir = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    if (dir.isEmpty() || !QFileInfo(dir).isDir())
        dir = QStandardPaths::writableLocation(QStandardPaths::HomeLocation);
    if (dir.isEmpty() || !QFileInfo(dir).isDir())
        dir = QDir::homePath();
    QString name = suggestedName.trimmed();
    name.remove(QChar(0));
    name.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char('\\'), QLatin1Char('-'));
    if (name.isEmpty() || name == QLatin1String(".") || name == QLatin1String(".."))
        name = QStringLiteral("Disk Info.txt");
    dialog->selectFile(QDir(dir).filePath(name));
    connect(dialog, &QFileDialog::finished, this, [this, dialog, content](int result) {
        m_choosing = false;
        if (result != QDialog::Accepted || dialog->selectedFiles().isEmpty())
            return;
        QSaveFile out(dialog->selectedFiles().constFirst());
        if (out.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
            const QByteArray payload = content.toUtf8();
            if (out.write(payload) == payload.size())
                out.commit();
            else
                out.cancelWriting();
        }
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}
