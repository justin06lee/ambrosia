#include "app.h"
#include "../../kit/clock.h"
#include "../../kit/highlight.h"
#include "../../kit/reveal.h"
#include "../../kit/titlebar.h"
#include "shadow.h"

#include "../../kit/kwin_compat.h"

#include <QClipboard>
#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDateTime>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QFont>
#include <QFontMetricsF>
#include <QGuiApplication>
#include <QImage>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPalette>
#include <QPdfWriter>
#include <QProcess>
#include <QSaveFile>
#include <QStandardPaths>
#include <QStyleHints>
#include <QTimer>
#include <QUrl>
#include <QUrlQuery>
#include <QUuid>

#include <cmath>
#include <cstdio>

App *App::s_instance = nullptr;

App::App(const Options &options, QObject *parent)
    : QObject(parent)
    , m_options(options)
    , m_focusMode(options.appearance.isEmpty() ? kitFocusMode() : QString())
    , m_customFocusModes(options.appearance.isEmpty() ? kitCustomFocusModes() : QStringList())
{
    s_instance = this;
    updateDark();
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::updateDark);
    kitWatchPalette(this, [this] { updateDark(); emit accentChanged(); });
    kitWatchClock(this, [this] { emit clockChanged(); });
    kitWatchHighlight(this, [this] {
        const QString nextFocus = m_options.appearance.isEmpty() ? kitFocusMode() : QString();
        const QStringList nextCustoms = m_options.appearance.isEmpty() ? kitCustomFocusModes() : QStringList();
        const bool focusChanged = (nextFocus != m_focusMode);
        const bool customsChanged = (nextCustoms != m_customFocusModes);
        if (focusChanged)
            m_focusMode = nextFocus;
        if (customsChanged)
            m_customFocusModes = nextCustoms;
        // Emit focusModeChanged ONLY when Focus actually changed so accent/wallpaper
        // edits never undo the user's "Turn Off" Focus filter override.
        if (focusChanged)
            emit focusModeChanged();
        if (customsChanged)
            emit customFocusModesChanged();
        if (!focusChanged && !customsChanged)
            emit accentChanged();
        else
            emit accentChanged();
    });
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

QString App::focusMode() const
{
    if (!m_options.appearance.isEmpty())
        return {};
    return m_focusMode;
}

QStringList App::customFocusModes() const
{
    if (!m_options.appearance.isEmpty())
        return {};
    return m_customFocusModes;
}

bool App::openExternalUrl(const QString &url) const
{
    const QUrl u = QUrl::fromEncoded(url.trimmed().toUtf8(), QUrl::StrictMode);
    const QString scheme = u.scheme().toLower();
    if (!u.isValid() || (scheme != QLatin1String("https") && scheme != QLatin1String("http")) || u.host().isEmpty())
        return false;
    return QDesktopServices::openUrl(u);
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
    return QStringLiteral(MAIL_VERSION);
}

bool App::offscreen() const
{
    return QGuiApplication::platformName() == QLatin1String("offscreen");
}

QString App::configDir() const
{
    QString base = qEnvironmentVariable("XDG_CONFIG_HOME").trimmed();
    if (base.isEmpty())
        base = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (base.isEmpty())
        base = QDir::homePath() + QStringLiteral("/.config");
    return base + QStringLiteral("/ambrosia");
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
    QTimer::singleShot(kitGrabDelayMs(450), window, [this, window]() {
        window->grabWindow().save(m_options.grab);
        QCoreApplication::quit();
    });
}

void App::activate(QQuickWindow *window)
{
    kitActivateWindow(window);
}

bool App::makePrintPdf(const QVariantMap &msg, const QUrl &target, const QSizeF &paper) const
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
    const QString subject = msg.value(QStringLiteral("subject")).toString().trimmed();
    pdf.setTitle(subject.isEmpty() ? QCoreApplication::translate("Ambrosia", "Mail Message") : subject);

    QPainter painter(&pdf);
    if (!painter.isActive()) {
        QFile::remove(tmpPath);
        return false;
    }

    const qreal margin = 48.0;
    const QRectF area(margin, margin, pw - 2.0 * margin, ph - 2.0 * margin);
    auto makeFont = [](qreal pt, QFont::Weight w = QFont::Normal) {
        QFont f(QStringLiteral("Inter"));
        f.setPointSizeF(pt);
        f.setWeight(w);
        return f;
    };

    qreal y = area.top();
    // Subject
    const QFont subjFont = makeFont(15.0, QFont::DemiBold);
    painter.setFont(subjFont);
    painter.setPen(QColor(QStringLiteral("#111111")));
    const QString shownSubj = subject.isEmpty() ? QCoreApplication::translate("Ambrosia", "(No Subject)") : subject;
    const QRectF subjRect = painter.boundingRect(QRectF(area.left(), y, area.width(), 120.0),
                                                 Qt::AlignLeft | Qt::TextWordWrap,
                                                 shownSubj);
    painter.drawText(subjRect, Qt::AlignLeft | Qt::TextWordWrap, shownSubj);
    y = subjRect.bottom() + 10.0;

    // Header rows (From, To, Cc, Date)
    auto drawMeta = [&](const QString &label, const QString &val) {
        if (val.isEmpty())
            return;
        painter.setFont(makeFont(9.5, QFont::DemiBold));
        painter.setPen(QColor(QStringLiteral("#666666")));
        painter.drawText(QRectF(area.left(), y, 52.0, 15.0), Qt::AlignLeft | Qt::AlignTop, label);
        painter.setFont(makeFont(9.5, QFont::Normal));
        painter.setPen(QColor(QStringLiteral("#1d1d1f")));
        const QRectF vr = painter.boundingRect(QRectF(area.left() + 54.0, y, area.width() - 54.0, 80.0),
                                               Qt::AlignLeft | Qt::TextWordWrap, val);
        painter.drawText(vr, Qt::AlignLeft | Qt::TextWordWrap, val);
        y = qMax(y + 15.0, vr.bottom() + 2.0);
    };

    const QString sender = msg.value(QStringLiteral("sender")).toString().trimmed();
    const QString from = msg.value(QStringLiteral("from")).toString().trimmed();
    const QString fromLine = (!sender.isEmpty() && !from.isEmpty() && sender != from)
        ? (sender + QStringLiteral(" <") + from + QStringLiteral(">"))
        : (!from.isEmpty() ? from : sender);
    drawMeta(QCoreApplication::translate("Ambrosia", "From:"), fromLine);
    drawMeta(QCoreApplication::translate("Ambrosia", "To:"), msg.value(QStringLiteral("to")).toString().trimmed());
    drawMeta(QCoreApplication::translate("Ambrosia", "Cc:"), msg.value(QStringLiteral("cc")).toString().trimmed());
    drawMeta(QCoreApplication::translate("Ambrosia", "Date:"), msg.value(QStringLiteral("dateLabel")).toString().trimmed());

    y += 8.0;
    painter.setPen(QPen(QColor(QStringLiteral("#d2d2d7")), 0.75));
    painter.drawLine(QPointF(area.left(), y), QPointF(area.right(), y));
    y += 14.0;

    // Message body, paginated paragraph by paragraph.
    const QFont bodyFont = makeFont(10.5, QFont::Normal);
    painter.setFont(bodyFont);
    painter.setPen(QColor(QStringLiteral("#1d1d1f")));
    const QFontMetricsF bfm(bodyFont);
    const qreal lineH = bfm.lineSpacing();
    const QString body = msg.value(QStringLiteral("body")).toString();
    const QStringList paragraphs = body.split(QLatin1Char('\n'));

    for (const QString &para : paragraphs) {
        if (para.isEmpty()) {
            y += lineH * 0.75;
            if (y > area.bottom() - lineH) {
                pdf.newPage();
                y = area.top();
            }
            continue;
        }
        const QRectF br = painter.boundingRect(QRectF(area.left(), y, area.width(), 10000.0),
                                               Qt::AlignLeft | Qt::TextWordWrap, para);
        if (y + br.height() > area.bottom() && y > area.top() + lineH) {
            pdf.newPage();
            y = area.top();
        }
        const QRectF drawRect(area.left(), y, area.width(), br.height() + 2.0);
        painter.drawText(drawRect, Qt::AlignLeft | Qt::TextWordWrap, para);
        y += br.height() + 3.0;
    }
    painter.end();
    }
    if (std::rename(QFile::encodeName(tmpPath).constData(), QFile::encodeName(path).constData()) != 0) {
        QFile::remove(tmpPath);
        return false;
    }
    return true;
}

bool App::isMailFileArg(const QString &arg) const
{
    const QString path = mailFilePath(arg);
    const QString low = path.toLower();
    return !path.isEmpty() && (low.endsWith(QLatin1String(".eml")) || low.endsWith(QLatin1String(".mbox"))) && QFileInfo::exists(path);
}

QString App::mailFilePath(const QString &arg) const
{
    const QString trimmed = arg.trimmed();
    if (trimmed.isEmpty() || trimmed.startsWith(QLatin1String("mailto:"), Qt::CaseInsensitive))
        return {};
    if (trimmed.startsWith(QLatin1String("file://"), Qt::CaseInsensitive))
        return QUrl(trimmed).toLocalFile();
    return trimmed;
}

QVariantMap App::parseMailto(const QString &raw) const
{
    QVariantMap out;
    const QString trimmed = raw.trimmed();
    if (trimmed.isEmpty())
        return out;
    const QUrl url = trimmed.startsWith(QLatin1String("mailto:"), Qt::CaseInsensitive)
        ? QUrl(trimmed)
        : QUrl(QStringLiteral("mailto:") + trimmed);
    QString to = url.path(QUrl::FullyDecoded).trimmed();
    QString cc, bcc, subject, body;
    const QUrlQuery query(url);
    for (const auto &item : query.queryItems(QUrl::FullyDecoded)) {
        const QString k = item.first.trimmed().toLower();
        const QString &v = item.second;
        if (k == QLatin1String("to") && !v.trimmed().isEmpty())
            to = to.isEmpty() ? v.trimmed() : (to + QStringLiteral(", ") + v.trimmed());
        else if (k == QLatin1String("cc") && !v.trimmed().isEmpty())
            cc = cc.isEmpty() ? v.trimmed() : (cc + QStringLiteral(", ") + v.trimmed());
        else if (k == QLatin1String("bcc") && !v.trimmed().isEmpty())
            bcc = bcc.isEmpty() ? v.trimmed() : (bcc + QStringLiteral(", ") + v.trimmed());
        else if (k == QLatin1String("subject") && subject.isEmpty())
            subject = v;
        else if (k == QLatin1String("body"))
            body = body.isEmpty() ? v : (body + QLatin1Char('\n') + v);
    }
    out.insert(QStringLiteral("to"), to);
    out.insert(QStringLiteral("cc"), cc);
    out.insert(QStringLiteral("bcc"), bcc);
    out.insert(QStringLiteral("subject"), subject);
    out.insert(QStringLiteral("body"), body);
    return out;
}

void App::Show(const QString &mailto, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT raiseRequested();
    if (!mailto.isEmpty()) {
        if (isMailFileArg(mailto))
            Q_EMIT importFileRequested(mailFilePath(mailto));
        else
            Q_EMIT composeMailto(mailto);
    }
}

void App::ShowWithAttachments(const QString &mailto, const QStringList &attachments, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT raiseRequested();
    QStringList clean;
    for (const QString &raw : attachments) {
        const QString local = mailFilePath(raw);
        if (!local.isEmpty() && QFileInfo(local).isFile())
            clean.append(QFileInfo(local).absoluteFilePath());
    }
    if (!clean.isEmpty()) {
        Q_EMIT composeWithAttachments(mailto, clean);
        return;
    }
    if (!mailto.isEmpty()) {
        if (isMailFileArg(mailto))
            Q_EMIT importFileRequested(mailFilePath(mailto));
        else
            Q_EMIT composeMailto(mailto);
    }
}

void App::chooseAttachments(QQuickWindow *parent)
{
    auto *dialog = new QFileDialog();
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setWindowTitle(QCoreApplication::translate("Ambrosia", "Attach Files"));
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setNameFilter(QCoreApplication::translate("Ambrosia", "All Files (*)"));
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    dialog->setDirectory(docs.isEmpty() ? QDir::homePath() : docs);
    dialog->winId();
    if (parent && dialog->windowHandle())
        dialog->windowHandle()->setTransientParent(parent);
    connect(dialog, &QFileDialog::filesSelected, this, [this](const QStringList &files) {
        if (!files.isEmpty())
            Q_EMIT attachmentsChosen(files);
    });
    dialog->open();
}

bool App::openAttachment(const QString &path) const
{
    const QString local = mailFilePath(path);
    if (local.isEmpty())
        return false;
    const QFileInfo fi(local);
    if (!fi.isFile())
        return false;
    return QDesktopServices::openUrl(QUrl::fromLocalFile(fi.absoluteFilePath()));
}

static QString resolveDownloadsDir(const QString &pref)
{
    QString raw = pref.trimmed();
    if (raw == QLatin1String("~")) {
        raw = QDir::homePath();
    } else if (raw.startsWith(QLatin1String("~/"))) {
        raw = QDir::homePath() + raw.mid(1);
    }
    if (!raw.isEmpty() && QFileInfo(raw).isDir())
        return QFileInfo(raw).absoluteFilePath();
    QString dir = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation);
    if (dir.isEmpty() || !QDir(dir).exists())
        dir = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    if (dir.isEmpty() || !QDir(dir).exists())
        dir = QDir::homePath();
    return dir;
}

void App::playNewMailSound(const QString &soundName) const
{
    const QString key = soundName.trimmed().toLower();
    if (key == QLatin1String("none") || key == QLatin1String("off"))
        return;
    bool safeKey = !key.isEmpty() && key.size() <= 48;
    for (const QChar c : key) {
        if (!(c.isLower() || c.isDigit() || c == QLatin1Char('-') || c == QLatin1Char('_'))) {
            safeKey = false;
            break;
        }
    }
    if (safeKey && key != QLatin1String("new-mail") && key != QLatin1String("default")) {
        const QString theme = QStringLiteral("ambrosia-") + key;
        if (QFile::exists(QStringLiteral("/usr/share/sounds/%1/stereo/bell.wav").arg(theme))) {
            QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"),
                                    {QStringLiteral("bell"), theme});
            return;
        }
    }
    QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"),
                            {QStringLiteral("message-new-instant")});
}

void App::chooseDownloadsFolder(QQuickWindow *parent, const QString &current)
{
    auto *dialog = new QFileDialog();
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setWindowTitle(QCoreApplication::translate("Ambrosia", "Choose Downloads Folder"));
    dialog->setFileMode(QFileDialog::Directory);
    dialog->setOption(QFileDialog::ShowDirsOnly, true);
    dialog->setDirectory(resolveDownloadsDir(current));
    dialog->winId();
    if (parent && dialog->windowHandle())
        dialog->windowHandle()->setTransientParent(parent);
    const QString home = QDir::homePath();
    connect(dialog, &QFileDialog::fileSelected, this, [this, home](const QString &dirPath) {
        const QFileInfo di(dirPath);
        if (dirPath.isEmpty() || !di.isDir())
            return;
        QString shown = di.absoluteFilePath();
        if (shown == home)
            shown = QStringLiteral("~");
        else if (shown.startsWith(home + QLatin1Char('/')))
            shown = QStringLiteral("~") + shown.mid(home.size());
        Q_EMIT downloadsFolderChosen(shown);
    });
    dialog->open();
}

void App::saveAttachment(QQuickWindow *parent, const QString &sourcePath, const QString &suggestedName, const QString &defaultDir)
{
    const QString local = mailFilePath(sourcePath);
    const QFileInfo srcInfo(local);
    if (local.isEmpty() || !srcInfo.isFile() || srcInfo.size() > 25 * 1024 * 1024)
        return;
    const QString absSrc = srcInfo.absoluteFilePath();
    QString cleanName = suggestedName.trimmed().isEmpty() ? srcInfo.fileName() : suggestedName.trimmed();
    cleanName.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char('\\'), QLatin1Char('-')).remove(QChar(0));
    if (cleanName.isEmpty() || cleanName == QLatin1String(".") || cleanName == QLatin1String(".."))
        cleanName = QStringLiteral("attachment");

    auto *dialog = new QFileDialog();
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setWindowTitle(QCoreApplication::translate("Ambrosia", "Save Attachment"));
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    const QString dir = resolveDownloadsDir(defaultDir);
    dialog->selectFile(dir + QLatin1Char('/') + cleanName);
    dialog->winId();
    if (parent && dialog->windowHandle())
        dialog->windowHandle()->setTransientParent(parent);
    connect(dialog, &QFileDialog::fileSelected, this, [absSrc](const QString &destPath) {
        if (destPath.isEmpty())
            return;
        const QFileInfo si(absSrc);
        if (!si.isFile() || si.size() > 25 * 1024 * 1024)
            return;
        QFile in(absSrc);
        if (!in.open(QIODevice::ReadOnly))
            return;
        const QByteArray data = in.read(25 * 1024 * 1024 + 1);
        if (data.size() > 25 * 1024 * 1024)
            return;
        QSaveFile out(destPath);
        if (!out.open(QIODevice::WriteOnly))
            return;
        if (out.write(data) != data.size()) {
            out.cancelWriting();
            return;
        }
        if (out.commit())
            QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("complete")});
    });
    dialog->open();
}

void App::saveAllAttachments(QQuickWindow *parent, const QVariantList &attachments, const QString &defaultDir)
{
    struct Entry {
        QString srcPath;
        QString name;
    };
    QList<Entry> valid;
    for (const QVariant &v : attachments) {
        if (valid.size() >= 64)
            break;
        QString rawPath;
        QString rawName;
        if (v.typeId() == QMetaType::QVariantMap) {
            const QVariantMap m = v.toMap();
            rawPath = m.value(QStringLiteral("path")).toString();
            rawName = m.value(QStringLiteral("name")).toString();
        } else {
            rawPath = v.toString();
        }
        const QString local = mailFilePath(rawPath);
        const QFileInfo fi(local);
        if (local.isEmpty() || !fi.isFile() || fi.size() > 25 * 1024 * 1024)
            continue;
        QString base = rawName.trimmed().isEmpty() ? fi.fileName() : rawName.trimmed();
        base.replace(QLatin1Char('\\'), QLatin1Char('/'));
        base = QFileInfo(base).fileName();
        base.remove(QChar(0)).remove(QLatin1Char('\r')).remove(QLatin1Char('\n'));
        while (base.startsWith(QLatin1Char('.')))
            base.remove(0, 1);
        if (base.isEmpty() || base == QLatin1String(".") || base == QLatin1String(".."))
            base = QStringLiteral("Attachment");
        valid.append({fi.absoluteFilePath(), base.left(160)});
    }
    if (valid.isEmpty())
        return;

    auto *dialog = new QFileDialog();
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setWindowTitle(QCoreApplication::translate("Ambrosia", "Save Attachments"));
    dialog->setFileMode(QFileDialog::Directory);
    dialog->setOption(QFileDialog::ShowDirsOnly, true);
    dialog->setDirectory(resolveDownloadsDir(defaultDir));
    dialog->winId();
    if (parent && dialog->windowHandle())
        dialog->windowHandle()->setTransientParent(parent);
    connect(dialog, &QFileDialog::fileSelected, this, [valid](const QString &dirPath) {
        const QFileInfo di(dirPath);
        if (dirPath.isEmpty() || !di.isDir())
            return;
        int savedCount = 0;
        for (const Entry &entry : valid) {
            const QFileInfo si(entry.srcPath);
            if (!si.isFile() || si.size() > 25 * 1024 * 1024)
                continue;
            QFile in(entry.srcPath);
            if (!in.open(QIODevice::ReadOnly))
                continue;
            const QByteArray data = in.read(25 * 1024 * 1024 + 1);
            if (data.size() > 25 * 1024 * 1024)
                continue;
            QString dest = dirPath + QLatin1Char('/') + entry.name;
            if (QFileInfo::exists(dest)) {
                const QFileInfo ni(entry.name);
                const QString stem = ni.completeBaseName().isEmpty() ? QStringLiteral("Attachment") : ni.completeBaseName();
                const QString ext = ni.suffix().isEmpty() ? QString() : (QLatin1Char('.') + ni.suffix());
                for (int n = 1; n < 1000 && QFileInfo::exists(dest); ++n)
                    dest = QStringLiteral("%1/%2 (%3)%4").arg(dirPath, stem, QString::number(n), ext);
                if (QFileInfo::exists(dest))
                    continue;
            }
            QSaveFile out(dest);
            if (!out.open(QIODevice::WriteOnly))
                continue;
            if (out.write(data) != data.size()) {
                out.cancelWriting();
                continue;
            }
            if (out.commit())
                ++savedCount;
        }
        if (savedCount > 0)
            QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("complete")});
    });
    dialog->open();
}

void App::revealAttachment(const QString &path) const
{
    const QString local = mailFilePath(path);
    const QFileInfo fi(local);
    if (local.isEmpty() || !fi.isFile())
        return;
    kitRevealInFiles(fi.absoluteFilePath(), false);
}

void App::chooseImportMail(QQuickWindow *parent)
{
    auto *dialog = new QFileDialog();
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setWindowTitle(QCoreApplication::translate("Ambrosia", "Import Mailboxes"));
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setNameFilter(QCoreApplication::translate("Ambrosia", "Mail Files (*.eml *.mbox);;All Files (*)"));
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    dialog->setDirectory(docs.isEmpty() ? QDir::homePath() : docs);
    dialog->winId();
    if (parent && dialog->windowHandle())
        dialog->windowHandle()->setTransientParent(parent);
    connect(dialog, &QFileDialog::filesSelected, this, [this](const QStringList &files) {
        if (!files.isEmpty())
            Q_EMIT importFilesChosen(files);
    });
    dialog->open();
}

void App::chooseExportMailbox(QQuickWindow *parent, const QString &suggestedName, const QString &mboxContent)
{
    auto *dialog = new QFileDialog();
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setWindowTitle(QCoreApplication::translate("Ambrosia", "Export Mailbox"));
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    dialog->setDefaultSuffix(QStringLiteral("mbox"));
    dialog->setNameFilter(QCoreApplication::translate("Ambrosia", "Mailbox Archive (*.mbox);;All Files (*)"));
    QString base = suggestedName.trimmed().isEmpty() ? QStringLiteral("Mailbox") : suggestedName.trimmed();
    base.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char('\\'), QLatin1Char('-'));
    const QString docs = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    const QString dir = docs.isEmpty() ? QDir::homePath() : docs;
    dialog->selectFile(dir + QLatin1Char('/') + base + QStringLiteral(".mbox"));
    dialog->winId();
    if (parent && dialog->windowHandle())
        dialog->windowHandle()->setTransientParent(parent);
    connect(dialog, &QFileDialog::fileSelected, this, [mboxContent](const QString &path) {
        if (path.isEmpty())
            return;
        QSaveFile out(path);
        if (!out.open(QIODevice::WriteOnly | QIODevice::Text))
            return;
        const QByteArray payload = mboxContent.toUtf8();
        if (out.write(payload) == payload.size())
            out.commit();
        else
            out.cancelWriting();
    });
    dialog->open();
}

bool App::saveTextFile(const QUrl &url, const QString &text) const
{
    const QString path = url.isLocalFile() ? url.toLocalFile() : url.toString();
    if (path.isEmpty())
        return false;
    QSaveFile out(path);
    if (!out.open(QIODevice::WriteOnly | QIODevice::Text))
        return false;
    const QByteArray payload = text.toUtf8();
    if (out.write(payload) != payload.size()) {
        out.cancelWriting();
        return false;
    }
    return out.commit();
}

static QString escapeIcsText(QString s)
{
    s.replace(QLatin1Char('\\'), QStringLiteral("\\\\"));
    s.replace(QLatin1Char(';'), QStringLiteral("\\;"));
    s.replace(QLatin1Char(','), QStringLiteral("\\,"));
    s.replace(QLatin1Char('\r'), QString());
    s.replace(QLatin1Char('\n'), QStringLiteral("\\n"));
    return s;
}

bool App::scheduleReminder(const QString &subject, const QString &sender, const QString &dueIso) const
{
    QString dataDir = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (dataDir.isEmpty())
        dataDir = QDir::homePath() + QStringLiteral("/.local/share");
    const QString dirPath = dataDir + QStringLiteral("/ambrosia/reminders");
    if (!QDir().mkpath(dirPath))
        return false;
    const QString icsPath = dirPath + QStringLiteral("/reminders.ics");
    QString existing;
    if (QFileInfo(icsPath).isFile()) {
        if (QFile in(icsPath); in.open(QIODevice::ReadOnly | QIODevice::Text) && in.size() <= (16 << 20))
            existing = QString::fromUtf8(in.read(16 << 20));
    }

    const QString nowUtc = QDateTime::currentDateTimeUtc().toString(QStringLiteral("yyyyMMdd'T'HHmmss'Z'"));
    const QString uid = QUuid::createUuid().toString(QUuid::WithoutBraces) + QStringLiteral("@ambrosia-mail");
    const QString summary = escapeIcsText(subject.trimmed().isEmpty() ? QCoreApplication::translate("Ambrosia", "Follow up on email") : subject.trimmed());
    const QString desc = escapeIcsText(sender.trimmed().isEmpty() ? QCoreApplication::translate("Ambrosia", "Mail reminder") : QCoreApplication::translate("Ambrosia", "Mail from %1").arg(sender.trimmed()));

    QString vtodo;
    vtodo += QStringLiteral("BEGIN:VTODO\r\n");
    vtodo += QStringLiteral("UID:") + uid + QStringLiteral("\r\n");
    vtodo += QStringLiteral("DTSTAMP:") + nowUtc + QStringLiteral("\r\n");
    vtodo += QStringLiteral("CREATED:") + nowUtc + QStringLiteral("\r\n");
    vtodo += QStringLiteral("LAST-MODIFIED:") + nowUtc + QStringLiteral("\r\n");
    vtodo += QStringLiteral("SUMMARY:") + summary + QStringLiteral("\r\n");
    vtodo += QStringLiteral("DESCRIPTION:") + desc + QStringLiteral("\r\n");
    QString cleanDue = dueIso.trimmed();
    cleanDue.remove(QLatin1Char('\r')).remove(QLatin1Char('\n'));
    if (!cleanDue.isEmpty())
        vtodo += QStringLiteral("DUE:") + cleanDue + QStringLiteral("\r\n");
    vtodo += QStringLiteral("STATUS:NEEDS-ACTION\r\n");
    vtodo += QStringLiteral("END:VTODO\r\n");

    QString updated;
    const qsizetype endIdx = existing.lastIndexOf(QStringLiteral("END:VCALENDAR"));
    if (endIdx >= 0) {
        updated = existing.left(endIdx) + vtodo + existing.mid(endIdx);
    } else {
        updated = QStringLiteral("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//Ambrosia//Mail//EN\r\nX-WR-CALNAME:Reminders\r\nX-APPLE-CALENDAR-COLOR:#007AFF\r\n")
            + vtodo
            + QStringLiteral("END:VCALENDAR\r\n");
    }

    QSaveFile out(icsPath);
    if (!out.open(QIODevice::WriteOnly | QIODevice::Text))
        return false;
    const QByteArray payload = updated.toUtf8();
    if (out.write(payload) != payload.size()) {
        out.cancelWriting();
        return false;
    }
    if (!out.commit())
        return false;
    QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("complete")});
    return true;
}

void App::copyText(const QString &text) const
{
    if (auto *cb = QGuiApplication::clipboard())
        cb->setText(text);
}
