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
#include <QFontMetricsF>
#include <QGuiApplication>
#include <QLocale>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPalette>
#include <QPdfWriter>
#include <QQmlEngine>
#include <QSaveFile>
#include <QSet>
#include <QSettings>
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
        qWarning("Font Book: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window, bool preview)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    // When launched on CLI font files, wait for a preview window unless the
    // main window was shown directly (e.g. font already installed or invalid).
    if (!preview && !m_options.files.isEmpty() && (!window || !window->isVisible()))
        return;
    m_grabbed = true;
    // A moment in, so every sample has been drawn in its font.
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
    kitRevealInFiles(path, false);
}

void App::copyText(const QString &text) const
{
    if (!text.isEmpty()) {
        if (QClipboard *cb = QGuiApplication::clipboard())
            cb->setText(text);
    }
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

void App::chooseFonts()
{
    if (m_choosing)
        return;
    m_choosing = true;
    auto *dialog = new QFileDialog(nullptr, QCoreApplication::translate("Ambrosia", "Add Fonts"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setLabelText(QFileDialog::Accept, QCoreApplication::translate("Ambrosia", "Open"));
    dialog->setMimeTypeFilters({QStringLiteral("font/ttf"), QStringLiteral("font/otf"), QStringLiteral("font/collection"),
                                QStringLiteral("application/x-font-type1"), QStringLiteral("application/octet-stream")});
    dialog->setNameFilters({QCoreApplication::translate("Ambrosia", "Fonts (*.ttf *.otf *.ttc *.otc *.pfb *.pfa)"), QCoreApplication::translate("Ambrosia", "All Files (*)")});
    const QStringList downloads = QStandardPaths::standardLocations(QStandardPaths::DownloadLocation);
    if (!downloads.isEmpty() && QFileInfo(downloads.first()).isDir())
        dialog->setDirectory(downloads.first());
    else
        dialog->setDirectory(QDir::homePath());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        m_choosing = false;
        if (result == QDialog::Accepted && !dialog->selectedUrls().isEmpty())
            Q_EMIT addRequested(dialog->selectedUrls());
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

int App::copyFontsTo(const QString &destDir, const QStringList &files) const
{
    if (destDir.isEmpty() || files.isEmpty())
        return 0;
    if (!QDir().mkpath(destDir))
        return 0;
    QSet<QString> seen;
    int copied = 0;
    for (const QString &src : files) {
        if (src.isEmpty() || seen.contains(src))
            continue;
        seen.insert(src);
        const QFileInfo info(src);
        const QString fileName = info.fileName();
        if (!info.isFile() || fileName.isEmpty() || fileName == QLatin1String(".") || fileName == QLatin1String("..")
            || fileName.contains(QLatin1Char('/')) || fileName.contains(QLatin1Char('\\')) || fileName.contains(QChar(0)))
            continue;
        const QString target = destDir + QLatin1Char('/') + fileName;
        if (QDir::cleanPath(info.absoluteFilePath()) == QDir::cleanPath(QFileInfo(target).absoluteFilePath())) {
            ++copied;
            continue;
        }
        const QString tmp = target + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
        if (!QFile::copy(src, tmp)) {
            QFile::remove(tmp);
            continue;
        }
        if (std::rename(QFile::encodeName(tmp).constData(), QFile::encodeName(target).constData()) == 0)
            ++copied;
        else
            QFile::remove(tmp);
    }
    return copied;
}

void App::exportFonts(QQuickWindow *window, const QString &name, const QStringList &files)
{
    if (files.isEmpty())
        return;
    QString folderName = name.trimmed();
    folderName.remove(QChar(0));
    folderName.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char('\\'), QLatin1Char('-')).replace(QLatin1Char(':'), QLatin1Char('-'));
    if (folderName.isEmpty() || folderName == QLatin1String(".") || folderName == QLatin1String(".."))
        folderName = QStringLiteral("Fonts");

    auto *dialog = new QFileDialog(nullptr, QCoreApplication::translate("Ambrosia", "Export Fonts"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::Directory);
    dialog->setOption(QFileDialog::ShowDirsOnly, true);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setLabelText(QFileDialog::Accept, QCoreApplication::translate("Ambrosia", "Export"));
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    dialog->setDirectory((!docs.isEmpty() && QFileInfo(docs).isDir()) ? docs : QDir::homePath());
    connect(dialog, &QFileDialog::fileSelected, this, [this, folderName, files](const QString &baseDir) {
        const QString dest = baseDir + QLatin1Char('/') + folderName;
        const int count = copyFontsTo(dest, files);
        Q_EMIT exportFinished(count, dest);
    });
    if (window) {
        dialog->winId();
        if (QWindow *handle = dialog->windowHandle())
            handle->setTransientParent(window);
    }
    dialog->open();
}

bool App::makePrintPdf(const QVariantMap &model, const QUrl &target, const QSizeF &paper) const
{
    const QString dest = target.isLocalFile() ? target.toLocalFile() : target.toString();
    if (dest.isEmpty())
        return false;

    const QSizeF pagePts = (std::isfinite(paper.width()) && std::isfinite(paper.height())
                            && paper.width() > 72 && paper.height() > 72
                            && paper.width() <= 14400 && paper.height() <= 14400)
        ? paper : QSizeF(612.0, 792.0);
    const QString tmpDest = dest + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    {
    QPdfWriter writer(tmpDest);
    writer.setResolution(72);
    const QString title = model.value(QStringLiteral("title"), QCoreApplication::translate("Ambrosia", "Font Book")).toString();
    writer.setTitle(title);
    writer.setCreator(QStringLiteral("Ambrosia Font Book"));
    writer.setPageLayout(QPageLayout(QPageSize(pagePts, QPageSize::Point),
                                     QPageLayout::Portrait, QMarginsF(0, 0, 0, 0)));

    QPainter painter(&writer);
    if (!painter.isActive()) {
        QFile::remove(tmpDest);
        return false;
    }
    painter.setRenderHint(QPainter::Antialiasing, true);
    painter.setRenderHint(QPainter::TextAntialiasing, true);

    auto makeUiFont = [](qreal pt, QFont::Weight w = QFont::Normal) {
        QFont f(QStringLiteral("Inter"));
        f.setPointSizeF(pt);
        f.setWeight(w);
        return f;
    };

    const qreal W = pagePts.width();
    const qreal H = pagePts.height();
    const qreal margin = 36.0;
    const QRectF body(margin, margin, W - margin * 2.0, H - margin * 2.0);
    const QString printedAt = kitFormatShortDateTime(QDateTime::currentDateTime());

    int pageNum = 1;
    auto drawHeaderFooter = [&](int num, const QString &subtitle) {
        painter.fillRect(QRectF(0, 0, W, H), Qt::white);
        painter.setFont(makeUiFont(18.0, QFont::Bold));
        painter.setPen(QColor(QStringLiteral("#111111")));
        painter.drawText(QRectF(body.left(), body.top(), body.width() - 130.0, 26.0),
                         Qt::AlignLeft | Qt::AlignVCenter, title);

        painter.setFont(makeUiFont(9.0));
        painter.setPen(QColor(QStringLiteral("#777777")));
        painter.drawText(QRectF(body.right() - 130.0, body.top(), 130.0, 26.0),
                         Qt::AlignRight | Qt::AlignVCenter,
                         num > 1 ? QCoreApplication::translate("Ambrosia", "Page %1").arg(num) : subtitle);

        painter.setPen(QPen(QColor(QStringLiteral("#dcdcdc")), 0.6));
        painter.drawLine(QPointF(body.left(), body.top() + 30.0), QPointF(body.right(), body.top() + 30.0));

        painter.setFont(makeUiFont(8.0));
        painter.setPen(QColor(QStringLiteral("#888888")));
        painter.drawText(QRectF(body.left(), H - margin + 8.0, body.width(), 14.0),
                         Qt::AlignRight | Qt::AlignVCenter,
                         QCoreApplication::translate("Ambrosia", "Font Book · Printed %1").arg(printedAt));
    };

    const QString mode = model.value(QStringLiteral("mode"), QStringLiteral("waterfall")).toString();
    if (mode == QLatin1String("waterfall")) {
        const QString family = model.value(QStringLiteral("family")).toString();
        const QString styleName = model.value(QStringLiteral("style")).toString();
        const QString specimen = model.value(QStringLiteral("specimen")).toString();
        const QString sample = model.value(QStringLiteral("sample")).toString();

        drawHeaderFooter(1, styleName.isEmpty() ? QCoreApplication::translate("Ambrosia", "Specimen") : styleName);
        qreal y = body.top() + 42.0;

        // Alphabet specimen block
        painter.setFont(makeUiFont(8.5, QFont::DemiBold));
        painter.setPen(QColor(QStringLiteral("#777777")));
        painter.drawText(QRectF(body.left(), y, body.width(), 14.0), Qt::AlignLeft | Qt::AlignVCenter, QCoreApplication::translate("Ambrosia", "ALPHABET"));
        y += 18.0;

        QFont specFont(family);
        if (!styleName.isEmpty())
            specFont.setStyleName(styleName);
        specFont.setPointSizeF(20.0);
        painter.setFont(specFont);
        painter.setPen(QColor(QStringLiteral("#111111")));
        const QRectF specRect = painter.boundingRect(QRectF(body.left(), y, body.width(), 200.0), Qt::TextWordWrap, specimen);
        painter.drawText(QRectF(body.left(), y, body.width(), specRect.height() + 8.0), Qt::TextWordWrap, specimen);
        y += specRect.height() + 24.0;

        painter.setPen(QPen(QColor(QStringLiteral("#e6e6e6")), 0.6));
        painter.drawLine(QPointF(body.left(), y), QPointF(body.right(), y));
        y += 14.0;

        // Waterfall sizes
        painter.setFont(makeUiFont(8.5, QFont::DemiBold));
        painter.setPen(QColor(QStringLiteral("#777777")));
        painter.drawText(QRectF(body.left(), y, body.width(), 14.0), Qt::AlignLeft | Qt::AlignVCenter, QCoreApplication::translate("Ambrosia", "WATERFALL"));
        y += 20.0;

        const QList<qreal> sizes = {9.0, 11.0, 14.0, 18.0, 24.0, 32.0, 44.0};
        for (const qreal pt : sizes) {
            QFont wf(family);
            if (!styleName.isEmpty())
                wf.setStyleName(styleName);
            wf.setPointSizeF(pt);
            const QFontMetricsF fm(wf);
            const qreal lineH = qMax(18.0, fm.height() + 6.0);
            if (y + lineH > body.bottom() - 8.0) {
                writer.newPage();
                ++pageNum;
                drawHeaderFooter(pageNum, styleName);
                y = body.top() + 42.0;
            }
            painter.setFont(makeUiFont(8.0));
            painter.setPen(QColor(QStringLiteral("#888888")));
            painter.drawText(QRectF(body.left(), y, 30.0, lineH), Qt::AlignLeft | Qt::AlignVCenter, QStringLiteral("%1 pt").arg(static_cast<int>(pt)));

            painter.setFont(wf);
            painter.setPen(QColor(QStringLiteral("#111111")));
            painter.drawText(QRectF(body.left() + 36.0, y, body.width() - 36.0, lineH),
                             Qt::AlignLeft | Qt::AlignVCenter,
                             fm.elidedText(sample, Qt::ElideRight, body.width() - 36.0));
            y += lineH + 6.0;
        }
    } else {

    // Catalog mode: list every typeface with a specimen line
    drawHeaderFooter(1, QCoreApplication::translate("Ambrosia", "Catalog"));
    qreal y = body.top() + 42.0;
    const QVariantList items = model.value(QStringLiteral("items")).toList();
    for (const QVariant &var : items) {
        const QVariantMap item = var.toMap();
        const QString family = item.value(QStringLiteral("family")).toString();
        const QString styleName = item.value(QStringLiteral("style")).toString();
        const QString meta = item.value(QStringLiteral("meta")).toString();
        const QString sample = item.value(QStringLiteral("sample")).toString();

        const qreal blockH = 54.0;
        if (y + blockH > body.bottom() - 8.0) {
            writer.newPage();
            ++pageNum;
            drawHeaderFooter(pageNum, QCoreApplication::translate("Ambrosia", "Catalog"));
            y = body.top() + 42.0;
        }

        painter.setFont(makeUiFont(10.0, QFont::Bold));
        painter.setPen(QColor(QStringLiteral("#222222")));
        painter.drawText(QRectF(body.left(), y, body.width() - 120.0, 15.0), Qt::AlignLeft | Qt::AlignVCenter, family);

        painter.setFont(makeUiFont(8.5));
        painter.setPen(QColor(QStringLiteral("#888888")));
        painter.drawText(QRectF(body.right() - 120.0, y, 120.0, 15.0), Qt::AlignRight | Qt::AlignVCenter, meta);

        QFont sf(family);
        if (!styleName.isEmpty())
            sf.setStyleName(styleName);
        sf.setPointSizeF(20.0);
        const QFontMetricsF fm(sf);
        painter.setFont(sf);
        painter.setPen(QColor(QStringLiteral("#111111")));
        painter.drawText(QRectF(body.left(), y + 17.0, body.width(), 28.0),
                         Qt::AlignLeft | Qt::AlignVCenter,
                         fm.elidedText(sample, Qt::ElideRight, body.width()));

        painter.setPen(QPen(QColor(QStringLiteral("#ececec")), 0.5));
        painter.drawLine(QPointF(body.left(), y + blockH - 4.0), QPointF(body.right(), y + blockH - 4.0));
        y += blockH;
    }
    }
    painter.end();
    }
    if (std::rename(QFile::encodeName(tmpDest).constData(), QFile::encodeName(dest).constData()) != 0) {
        QFile::remove(tmpDest);
        return false;
    }
    return true;
}

QString App::backupCorruptKey(const QString &keyName, const QString &rawValue) const
{
    if (keyName.isEmpty())
        return {};
    const QSettings settings;
    const QFileInfo confInfo(settings.fileName());
    QString dir = confInfo.absolutePath();
    if (dir.isEmpty()) {
        const QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
        dir = (cfg.isEmpty() ? QDir::homePath() + QStringLiteral("/.config") : cfg) + QStringLiteral("/ambrosia");
    }
    const QString confName = confInfo.fileName().isEmpty() ? QStringLiteral("ambrosia-fontbook.conf") : confInfo.fileName();
    if (!QDir().mkpath(dir))
        return {};
    QString safeKey = keyName;
    for (QChar &ch : safeKey) {
        if (!ch.isLetterOrNumber() && ch != QLatin1Char('-') && ch != QLatin1Char('_'))
            ch = QLatin1Char('-');
    }
    const QString stamp = QDateTime::currentDateTimeUtc().toString(QStringLiteral("yyyyMMdd-HHmmss-zzz"));
    QString bakPath = dir + QLatin1Char('/') + confName
        + QStringLiteral(".corrupt-") + safeKey + QLatin1Char('-') + stamp + QStringLiteral(".txt");
    for (int n = 2; QFileInfo::exists(bakPath); ++n) {
        bakPath = dir + QLatin1Char('/') + confName
            + QStringLiteral(".corrupt-") + safeKey + QLatin1Char('-') + stamp
            + QLatin1Char('-') + QString::number(n) + QStringLiteral(".txt");
    }
    const QByteArray raw = rawValue.toUtf8();
    QSaveFile out(bakPath);
    if (!out.open(QIODevice::WriteOnly))
        return {};
    out.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (out.write(raw) != raw.size() || !out.commit()) {
        out.cancelWriting();
        return {};
    }
    QFile verify(bakPath);
    if (!verify.open(QIODevice::ReadOnly) || verify.read(raw.size() + 1) != raw)
        return {};
    return bakPath;
}
