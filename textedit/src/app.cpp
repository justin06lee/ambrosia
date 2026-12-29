#include "app.h"
#include "../../kit/clock.h"
#include "../../kit/docmeta.h"
#include "../../kit/highlight.h"
#include "../../kit/reveal.h"
#include "../../kit/titlebar.h"
#include "docx.h"
#include "../../kit/placing.h"
#include "../../kit/recents.h"
#include "../../kit/resume.h"
#include "../../kit/share.h"

#include <optional>
#include "shadow.h"

#include "../../kit/kwin_compat.h"

#include <QClipboard>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QCryptographicHash>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QHash>
#include <QBuffer>
#include <QIcon>
#include <QImageReader>
#include <QMimeData>
#include <QMimeDatabase>
#include <QPalette>
#include <QPointer>
#include <QProcess>
#include <QQmlEngine>
#include <QSaveFile>
#include <QStandardPaths>
#include <QRegularExpression>
#include <QStringDecoder>
#include <QStyleHints>
#include <QTemporaryDir>
#include <QTimer>
#include <QUuid>
#include <QWindow>

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    kitWatchPalette(this, [this] { emit appearanceChanged(); });
    kitWatchHighlight(this, [this] { emit appearanceChanged(); });
    kitWatchClock(this, [this] { emit clockChanged(); });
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
    return QGuiApplication::palette().color(QPalette::Active, QPalette::Highlight);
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

bool App::showWindowTitleIcons() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitShowWindowTitleIcons();
}

void App::titleBarDoubleClick(QQuickWindow *window) const
{
    kitTitleBarDoubleClick(window);
}

void App::offerWindowMenu(int localX, int localY) const
{
    kitOfferWindowMenu(localX, localY);
}

QStringList App::families() const
{
    if (m_families.isEmpty()) {
        const QStringList all = QFontDatabase::families();
        // A family's weights that fontconfig also names as families of
        // their own ("Inter Black" beside "Inter") are that family's
        // styles, not more families.
        static const QStringList weights{QStringLiteral(" Thin"), QStringLiteral(" ExtraLight"), QStringLiteral(" Light"), QStringLiteral(" Medium"),
                                         QStringLiteral(" SemiBold"), QStringLiteral(" ExtraBold"), QStringLiteral(" Black"), QStringLiteral(" Heavy"),
                                         QStringLiteral(" DemiBold"), QStringLiteral(" Bold"), QStringLiteral(" Regular"), QStringLiteral(" Italic")};
        const auto isWeight = [&all](const QString &family) {
            for (const QString &weight : weights) {
                if (family.endsWith(weight) && all.contains(family.chopped(weight.size())))
                    return true;
            }
            return false;
        };
        for (const QString &family : all) {
            // Not the foundry-marked doubles ("Helvetica [Adobe]"), nor
            // the fonts a system hides behind a dot.
            if (!family.contains(QLatin1Char('[')) && !family.startsWith(QLatin1Char('.')) && !QFontDatabase::isPrivateFamily(family) && !isWeight(family))
                m_families << family;
        }
    }
    return m_families;
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || QGuiApplication::platformName() == QLatin1String("offscreen"))
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("TextEdit: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    QTimer::singleShot(kitGrabDelayMs(700), window, [this, window] {
        window->grabWindow().save(m_options.grab);
        QGuiApplication::quit();
    });
}

void App::activate(QQuickWindow *window)
{
    if (!window)
        return;
    if (window->visibility() == QWindow::Minimized)
        window->showNormal();
    window->show();
    window->raise();
    window->requestActivate();
    KWindowSystem::activateWindow(window);
}

QString App::name(const QUrl &file) const
{
    return file.fileName();
}

QString App::iconName(const QUrl &file) const
{
    // (An .rtfd is a folder to the system: it shows as rich text.)
    if (isPackage(file))
        return QMimeDatabase().mimeTypeForName(QStringLiteral("application/rtf")).iconName();
    return QMimeDatabase().mimeTypeForFile(file.toLocalFile()).iconName();
}

QString App::canonicalUrl(const QUrl &file) const
{
    return DocMeta::canonicalFileKey(file);
}

QString App::fileStamp(const QUrl &file) const
{
    const QString path = file.isLocalFile() ? file.toLocalFile() : file.toString();
    if (path.isEmpty())
        return {};
    const QFileInfo fi(path);
    if (!fi.exists())
        return QStringLiteral("missing");
    QCryptographicHash hash(QCryptographicHash::Sha256);
    if (fi.isDir()) {
        const QFileInfoList entries = QDir(path).entryInfoList(QDir::Files | QDir::NoDotAndDotDot, QDir::Name);
        for (const QFileInfo &child : entries) {
            hash.addData(child.fileName().toUtf8());
            hash.addData(QByteArray::number(child.size()));
            hash.addData(QByteArray::number(child.lastModified().toMSecsSinceEpoch()));
            if (child.fileName().compare(QLatin1String("TXT.rtf"), Qt::CaseInsensitive) == 0 && child.size() <= (16 << 20)) {
                QFile f(child.absoluteFilePath());
                if (f.open(QIODevice::ReadOnly))
                    hash.addData(f.read(16 << 20));
            }
        }
        return QStringLiteral("dir:%1:%2").arg(fi.lastModified().toMSecsSinceEpoch()).arg(QString::fromLatin1(hash.result().toHex().left(16)));
    }
    if (fi.isFile() && fi.size() <= (16 << 20)) {
        QFile f(path);
        if (f.open(QIODevice::ReadOnly))
            hash.addData(f.read(16 << 20));
    }
    return QStringLiteral("%1:%2:%3")
        .arg(fi.lastModified().toMSecsSinceEpoch())
        .arg(fi.size())
        .arg(QString::fromLatin1(hash.result().toHex().left(16)));
}

bool App::isPackage(const QUrl &file) const
{
    return file.fileName().endsWith(QLatin1String(".rtfd"), Qt::CaseInsensitive);
}

QUrl App::packageFor(const QUrl &file) const
{
    const QFileInfo info(file.toLocalFile());
    const QString stem = info.completeBaseName();
    QString path = info.dir().filePath(stem + QStringLiteral(".rtfd"));
    for (int n = 2; QFileInfo::exists(path) && n < 10000; ++n)
        path = info.dir().filePath(QStringLiteral("%1 %2.rtfd").arg(stem).arg(n));
    return QUrl::fromLocalFile(path);
}

void App::openLink(const QString &link) const
{
    const QString trimmed = link.trimmed();
    if (trimmed.isEmpty())
        return;
    const QUrl parsed = QUrl::fromUserInput(trimmed);
    const QString scheme = parsed.scheme().toLower();
    if (!parsed.isValid()
        || (scheme != QLatin1String("http") && scheme != QLatin1String("https")
            && scheme != QLatin1String("mailto") && scheme != QLatin1String("tel")
            && scheme != QLatin1String("geo") && scheme != QLatin1String("maps")
            && scheme != QLatin1String("facetime"))) {
        qWarning("TextEdit: blocked unsupported link scheme %s", qPrintable(scheme));
        return;
    }
    if (!QProcess::startDetached(QStringLiteral("xdg-open"), {parsed.toString()}))
        qWarning("TextEdit: couldn’t open %s", qPrintable(parsed.toString()));
}

void App::copyText(const QString &text) const
{
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

void App::copyLink(const QString &url, const QString &label) const
{
    if (url.isEmpty())
        return;
    QClipboard *cb = QGuiApplication::clipboard();
    if (!cb)
        return;
    const QString shown = label.trimmed().isEmpty() ? url : label.trimmed();
    auto *mime = new QMimeData;
    mime->setText(url);
    mime->setUrls({QUrl::fromUserInput(url)});
    mime->setHtml(QStringLiteral("<a href=\"%1\">%2</a>").arg(url.toHtmlEscaped(), shown.toHtmlEscaped()));
    cb->setMimeData(mime);
}

bool App::discard(const QUrl &file) const
{
    const QString path = file.toLocalFile();
    if (path.isEmpty() || !QFileInfo(path).isFile())
        return false;
    return QFile::moveToTrash(path);
}

// TextEdit's Settings name an encoding for plain text ("utf-8", "utf-16",
// "latin1"); anything else is Automatic: the file's own mark, else UTF-8.
static std::optional<QStringConverter::Encoding> named(const QString &encoding)
{
    if (encoding == QLatin1String("utf-8"))
        return QStringConverter::Utf8;
    if (encoding == QLatin1String("utf-16"))
        return QStringConverter::Utf16;
    if (encoding == QLatin1String("latin1"))
        return QStringConverter::Latin1;
    return std::nullopt;
}

QVariantMap App::read(const QUrl &file, const QString &encoding) const
{
    const QString local = file.toLocalFile();
    const bool package = QFileInfo(local).isDir();
    const QString sourcePath = package ? local + QStringLiteral("/TXT.rtf") : local;
    const QFileInfo sourceInfo(sourcePath);
    if (!sourceInfo.isFile())
        return {{QStringLiteral("ok"), false},
                {QStringLiteral("error"), package ? QStringLiteral("It is a folder without a rich text document’s text in it.")
                                                  : QStringLiteral("The file could not be read.")}};
    QFile source(sourcePath);
    if (!source.open(QIODevice::ReadOnly))
        return {{QStringLiteral("ok"), false},
                {QStringLiteral("error"), package ? QStringLiteral("It is a folder without a rich text document’s text in it.") : source.errorString()}};
    constexpr qint64 maxDocumentBytes = 64ll * 1024 * 1024;
    if (source.size() > maxDocumentBytes)
        return {{QStringLiteral("ok"), false},
                {QStringLiteral("error"), QStringLiteral("The file is too large for TextEdit to open.")}};
    const QByteArray data = source.read(maxDocumentBytes + 1);
    if (data.size() > maxDocumentBytes)
        return {{QStringLiteral("ok"), false},
                {QStringLiteral("error"), QStringLiteral("The file is too large for TextEdit to open.")}};
    QVariantMap out{{QStringLiteral("ok"), true}, {QStringLiteral("package"), package}};
    const QString suffix = package ? QString() : sourceInfo.suffix().toLower();
    // A zip: a Word document's parts for docx.mjs, an OpenDocument
    // text's for odt.mjs, or nothing of ours.
    if (!package && Docx::isZip(data)) {
        QVariantMap parts;
        QString media, kind;
        if (!Docx::read(data, &parts, &media, &kind))
            return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file isn’t in a format that TextEdit can open.")}};
        out[QStringLiteral("rtf")] = false;
        out[kind] = true;
        out[QStringLiteral("parts")] = parts;
        out[QStringLiteral("media")] = media.isEmpty() ? QString() : QUrl::fromLocalFile(media).toString();
        return out;
    }
    if (!package && (suffix == QLatin1String("docx") || suffix == QLatin1String("odt"))) {
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file isn’t in a format that TextEdit can open.")}};
    }
    if (data.startsWith("{\\rtf")) {
        out[QStringLiteral("rtf")] = true;
        out[QStringLiteral("text")] = QString::fromLatin1(data);
        return out;
    }
    out[QStringLiteral("rtf")] = false;
    if (!package && suffix == QLatin1String("rtf") && !data.isEmpty())
        out[QStringLiteral("invalidRtf")] = true;
    // A web page, by its name: in the encoding it names itself (a mark at
    // its start, a meta element), UTF-8 where it names none.
    static const QRegularExpression page(QStringLiteral("\\.(html?|xhtml)$"), QRegularExpression::CaseInsensitiveOption);
    const bool html = !package && file.fileName().contains(page);
    out[QStringLiteral("html")] = html;
    const auto marked = QStringConverter::encodingForData(data);
    const auto explicitEnc = named(encoding);
    // Reject obvious binary files (NUL bytes without a UTF-16/UTF-32 BOM or
    // explicit UTF-16 encoding) so wrongly named PNG/PDF/Mach-O files aren't
    // opened as editable plain-text garbage.
    const bool hasNul = data.contains('\0');
    const bool isWideBom = marked.has_value()
        && (*marked == QStringConverter::Utf16 || *marked == QStringConverter::Utf16LE
            || *marked == QStringConverter::Utf16BE || *marked == QStringConverter::Utf32
            || *marked == QStringConverter::Utf32LE || *marked == QStringConverter::Utf32BE);
    if (hasNul && !isWideBom && explicitEnc != QStringConverter::Utf16) {
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file isn’t in a format that TextEdit can open.")}};
    }
    QStringDecoder decoder = html ? QStringDecoder::decoderForHtml(data) : QStringDecoder(explicitEnc.value_or(marked.value_or(QStringConverter::Utf8)));
    QString text = decoder.decode(data);
    if (decoder.hasError()) {
        if (explicitEnc.has_value()) {
            const QString encLabel = (*explicitEnc == QStringConverter::Utf8)
                ? QStringLiteral("Unicode (UTF-8)")
                : (*explicitEnc == QStringConverter::Utf16 ? QStringLiteral("Unicode (UTF-16)") : QStringLiteral("Western (ISO Latin 1)"));
            return {{QStringLiteral("ok"), false},
                    {QStringLiteral("error"), QStringLiteral("The file cannot be opened using text encoding %1.").arg(encLabel)}};
        }
        if (isWideBom)
            return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file isn’t in a format that TextEdit can open.")}};
        text = QString::fromLatin1(data);
    }
    if (text.contains(QChar(0)))
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file isn’t in a format that TextEdit can open.")}};
    // One kind of line end inside; a file's own is not kept.
    if (text.contains(QLatin1Char('\r'))) {
        text.replace(QLatin1String("\r\n"), QLatin1String("\n"));
        text.replace(QLatin1Char('\r'), QLatin1Char('\n'));
    }
    out[QStringLiteral("text")] = text;
    return out;
}

QVariantList App::recents() const
{
    return kitRecentRows(QStringLiteral("textedit"));
}

void App::noteRecent(const QUrl &file)
{
    if (!m_options.grab.isEmpty())
        return;
    QString corruptPath;
    if (!kitNoteRecent(QStringLiteral("textedit"), file, &corruptPath)) {
        if (!m_recentsCorruptWarned) {
            m_recentsCorruptWarned = true;
            Q_EMIT recentsCorrupt(corruptPath);
        }
        return;
    }
    Q_EMIT recentsChanged();
}

void App::clearRecents()
{
    m_recentsCorruptWarned = false;
    kitClearRecents(QStringLiteral("textedit"));
    Q_EMIT recentsChanged();
}

QVariantMap App::pictures(const QStringList &sources) const
{
    // (For as long as the program runs: the Editor takes the bytes in as
    // it sets the text.)
    static QTemporaryDir kept;
    static int count = 0;
    QStringList names;
    QString folder;
    if (kept.isValid()) {
        folder = kept.filePath(QStringLiteral("page") + QString::number(++count));
        if (!QDir().mkpath(folder))
            folder.clear();
    }
    QHash<QString, QString> had;
    QStringList taken;
    qint64 held = 0;
    for (const QString &source : sources) {
        if (had.contains(source)) {
            names.append(had.value(source));
            continue;
        }
        QByteArray bytes;
        QString name;
        if (source.startsWith(QLatin1String("data:"), Qt::CaseInsensitive)) {
            // data:[kind][;base64],what
            const int comma = source.indexOf(QLatin1Char(','));
            if (comma > 0 && source.size() <= 96ll * 1024 * 1024) {
                const QByteArray what = source.mid(comma + 1).toLatin1();
                bytes = source.left(comma).endsWith(QLatin1String(";base64"), Qt::CaseInsensitive) ? QByteArray::fromBase64(what)
                                                                                                  : QByteArray::fromPercentEncoding(what);
                if (bytes.size() > 64ll * 1024 * 1024)
                    bytes.clear();
            }
        } else {
            const QUrl url(source);
            const QString localPath = url.isLocalFile() ? url.toLocalFile() : QString();
            const QFileInfo fi(localPath);
            QFile file(localPath);
            if (url.isLocalFile() && fi.isFile() && fi.size() <= 64ll * 1024 * 1024 && file.open(QIODevice::ReadOnly)) {
                bytes = file.read(64ll * 1024 * 1024 + 1);
                if (bytes.size() > 64ll * 1024 * 1024)
                    bytes.clear();
                else
                    name = fi.fileName();
            }
        }
        QString made;
        QBuffer buffer(&bytes);
        buffer.open(QIODevice::ReadOnly);
        QImageReader reader(&buffer);
        reader.setDecideFormatFromContent(true);
        const QByteArray format = reader.format().toLower();
        // (A drawing is a file to the Editor, not a picture: left out.)
        if (!folder.isEmpty() && !bytes.isEmpty() && held + bytes.size() <= 512ll * 1024 * 1024 && reader.canRead() && !format.isEmpty()
            && format != "pdf" && !format.startsWith("svg")) {
            // A picture that came with no name is "unknown", as Cocoa calls it.
            if (name.isEmpty() || name.contains(QLatin1Char('/')) || name.contains(QLatin1Char('\\'))
                || name.contains(QChar(0)) || name == QLatin1String(".") || name == QLatin1String(".."))
                name = QStringLiteral("unknown.") + QString::fromLatin1(format == "jpeg" ? QByteArray("jpg") : format);
            const QFileInfo info(name);
            QString free = name;
            for (int n = 2; taken.contains(free, Qt::CaseInsensitive) && n < 10000; ++n)
                free = info.completeBaseName() + QLatin1Char(' ') + QString::number(n) + (info.suffix().isEmpty() ? QString() : QLatin1Char('.') + info.suffix());
            const QString outPath = folder + QLatin1Char('/') + free;
            QFile out(outPath);
            if (out.open(QIODevice::WriteOnly) && out.write(bytes) == bytes.size() && out.flush()) {
                made = free;
                taken.append(free);
                held += bytes.size();
            } else {
                out.close();
                QFile::remove(outPath);
            }
        }
        had.insert(source, made);
        names.append(made);
    }
    return {{QStringLiteral("folder"), taken.isEmpty() ? QString() : QUrl::fromLocalFile(folder).toString()}, {QStringLiteral("names"), names}};
}

QString App::write(const QUrl &file, const QString &text, bool bytes, const QString &encoding) const
{
    const QString rawPath = file.toLocalFile();
    if (rawPath.isEmpty())
        return QStringLiteral("Invalid file path.");
    const QString targetPath = DocMeta::resolveSaveTarget(rawPath);
    if (DocMeta::isLocked(targetPath))
        return QStringLiteral("The file is locked. Unlock it before saving.");
    const QFileInfo existingInfo(targetPath);
    const auto savedXattrs = existingInfo.exists() ? DocMeta::snapshotXattrs(targetPath) : QList<QPair<QByteArray, QByteArray>>{};
    const QFileDevice::Permissions savedPerms = existingInfo.exists() ? existingInfo.permissions() : QFileDevice::Permissions{};

    QSaveFile target(targetPath);
    if (!target.open(QIODevice::WriteOnly))
        return target.errorString();
    QByteArray payload;
    if (bytes) {
        payload = text.toLatin1();
    } else {
        // UTF-16 carries its mark, so it is read back as what it is.
        const auto to = named(encoding).value_or(QStringConverter::Utf8);
        QStringEncoder encoder(to, to == QStringConverter::Utf16 ? QStringConverter::Flag::WriteBom : QStringConverter::Flag::Default);
        payload = encoder.encode(text);
    }
    if (target.write(payload) != payload.size() || !target.flush()) {
        const QString err = target.errorString();
        target.cancelWriting();
        return err.isEmpty() ? QStringLiteral("Could not write all bytes to file.") : err;
    }
    if (savedPerms != QFileDevice::Permissions{})
        target.setPermissions(savedPerms);
    if (!savedXattrs.isEmpty())
        DocMeta::applyXattrsFd(target.handle(), savedXattrs);
    if (target.handle() >= 0 && ::fsync(target.handle()) != 0) {
        const QString err = QString::fromLocal8Bit(std::strerror(errno));
        target.cancelWriting();
        return err.isEmpty() ? QStringLiteral("Could not flush file to disk.") : err;
    }
    if (!target.commit())
        return target.errorString();
    DocMeta::fsyncParentDir(targetPath);
    return {};
}

QString App::decode(int codepage, const QString &bytes) const
{
    QByteArrayList names{QByteArray("windows-") + QByteArray::number(codepage), QByteArray("cp") + QByteArray::number(codepage),
                         QByteArray("ibm-") + QByteArray::number(codepage)};
    switch (codepage) {
    case 932: names.prepend("Shift_JIS"); break;
    case 936: names.prepend("GBK"); break;
    case 949: names.prepend("EUC-KR"); break;
    case 950: names.prepend("Big5"); break;
    case 1361: names.prepend("Johab"); break;
    }
    for (const QByteArray &name : std::as_const(names)) {
        QStringDecoder decoder(name.constData());
        if (decoder.isValid())
            return decoder.decode(bytes.toLatin1());
    }
    return {};
}

QString App::family(const QString &asked) const
{
    const QStringList all = families();
    if (all.contains(asked))
        return asked;
    const auto bare = [](QString name) { return name.remove(QLatin1Char(' ')).remove(QLatin1Char('-')).toLower(); };
    const QString want = bare(asked);
    for (const QString &family : all) {
        if (bare(family) == want)
            return family;
    }
    return asked;
}

QStringList App::styles(const QString &family) const
{
    QStringList styles = QFontDatabase::styles(family);
    // A family that is only another's name here (Helvetica) has the four.
    if (styles.isEmpty())
        styles = {QStringLiteral("Regular"), QStringLiteral("Italic"), QStringLiteral("Bold"), QStringLiteral("Bold Italic")};
    return styles;
}

QVariantMap App::style(const QString &family, const QString &style) const
{
    int weight = QFontDatabase::weight(family, style);
    bool italic = QFontDatabase::italic(family, style);
    if (weight <= 0) {
        weight = style.contains(QLatin1String("Bold")) ? QFont::Bold : QFont::Normal;
        italic = style.contains(QLatin1String("Italic")) || style.contains(QLatin1String("Oblique"));
    }
    return {{QStringLiteral("weight"), weight}, {QStringLiteral("italic"), italic}};
}

QString App::frameFor(const QString &file) const
{
    return file.isEmpty() || !m_options.grab.isEmpty() ? QString() : kitFrameName(file);
}

bool App::leaving() const
{
    return m_options.grab.isEmpty() && kitKeeping();
}

void App::keep(const QStringList &files) const
{
    kitKeepWindow(QStringLiteral("textedit"), files);
}

QVariantList App::takeKept() const
{
    QVariantList windows;
    if (!m_options.grab.isEmpty())
        return windows;
    const QList<QStringList> kept = kitTakeKept(QStringLiteral("textedit"));
    for (const QStringList &files : kept)
        windows.append(QVariant(files));
    return windows;
}

void App::chooseFiles()
{
    if (m_choosing)
        return;
    m_choosing = true;
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Open"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setMimeTypeFilters({QStringLiteral("text/plain"), QStringLiteral("application/rtf"),
                                QStringLiteral("application/vnd.openxmlformats-officedocument.wordprocessingml.document"),
                                QStringLiteral("application/octet-stream")});
    const QStringList documents = QStandardPaths::standardLocations(QStandardPaths::DocumentsLocation);
    if (!documents.isEmpty())
        dialog->setDirectory(documents.first());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        m_choosing = false;
        QStringList chosen;
        if (result == QDialog::Accepted) {
            const QList<QUrl> urls = dialog->selectedUrls();
            for (const QUrl &url : urls)
                chosen << url.toString();
        }
        if (!chosen.isEmpty())
            Q_EMIT openRequested(chosen);
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

void App::chooseAttachments(QQuickWindow *asker)
{
    if (m_choosing)
        return;
    m_choosing = true;
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Attach"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setLabelText(QFileDialog::Accept, QStringLiteral("Open"));
    const QStringList documents = QStandardPaths::standardLocations(QStandardPaths::DocumentsLocation);
    if (!documents.isEmpty())
        dialog->setDirectory(documents.first());
    connect(dialog, &QFileDialog::finished, this, [this, dialog, asked = QPointer<QQuickWindow>(asker)](int result) {
        m_choosing = false;
        QStringList chosen;
        if (result == QDialog::Accepted) {
            const QList<QUrl> urls = dialog->selectedUrls();
            for (const QUrl &url : urls)
                chosen << url.toString();
        }
        if (!chosen.isEmpty() && asked)
            Q_EMIT attachmentsChosen(chosen, asked);
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        QWindow *parent = asker ? static_cast<QWindow *>(asker) : QGuiApplication::focusWindow();
        if (parent)
            handle->setTransientParent(parent);
    }
    dialog->open();
}

QString App::relocate(const QUrl &from, const QUrl &to) const
{
    const QString src = from.isLocalFile() ? from.toLocalFile() : from.toString();
    const QString dst = to.isLocalFile() ? to.toLocalFile() : to.toString();
    if (src.isEmpty() || dst.isEmpty())
        return QStringLiteral("Invalid path.");
    const QFileInfo srcInfo(src);
    const QFileInfo dstInfo(dst);
    if (QDir::cleanPath(srcInfo.absoluteFilePath()) == QDir::cleanPath(dstInfo.absoluteFilePath()))
        return {};
    if (!srcInfo.exists())
        return QStringLiteral("The original file could not be found.");
    if (dstInfo.exists() && !srcInfo.canonicalFilePath().isEmpty()
        && srcInfo.canonicalFilePath() == dstInfo.canonicalFilePath())
        return {};

    // Stage any existing destination aside before moving so cross-device copy
    // or permission failure can never destroy the existing file/package.
    QString backup;
    const bool dstWasDir = dstInfo.exists() && dstInfo.isDir();
    if (dstInfo.exists()) {
        backup = dst + QStringLiteral(".ambrosia-replace-") + QUuid::createUuid().toString(QUuid::Id128);
        if (!QFile::rename(dst, backup))
            return dstWasDir ? QStringLiteral("Could not replace existing package.")
                             : QStringLiteral("Could not replace existing file.");
    }

    auto cleanupBackup = [&]() {
        if (backup.isEmpty())
            return;
        if (dstWasDir)
            QDir(backup).removeRecursively();
        else
            QFile::remove(backup);
    };
    auto restoreBackup = [&]() {
        if (!backup.isEmpty() && !QFileInfo::exists(dst))
            QFile::rename(backup, dst);
    };

    if (QFile::rename(src, dst)) {
        cleanupBackup();
        return {};
    }
    // Atomic fallback across filesystems for regular files.
    if (srcInfo.isFile()) {
        const QString tmp = dst + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
        if (QFile::copy(src, tmp) && (QFileInfo(tmp).size() > 0 || srcInfo.size() == 0) && QFile::rename(tmp, dst)) {
            QFile::remove(src);
            cleanupBackup();
            return {};
        }
        QFile::remove(tmp);
    }
    restoreBackup();
    return QStringLiteral("The document could not be moved or renamed.");
}

bool App::moveToTrash(const QUrl &file) const
{
    const QString path = file.isLocalFile() ? file.toLocalFile() : file.toString();
    if (path.isEmpty() || !QFileInfo::exists(path))
        return false;
    return QFile::moveToTrash(path);
}

void App::reveal(const QUrl &file) const
{
    kitRevealInFiles(file.isLocalFile() ? file.toLocalFile() : file.toString(), false);
}

void App::shareFile(const QString &target, const QUrl &file) const
{
    const QString path = file.isLocalFile() ? file.toLocalFile() : file.toString();
    if (!path.isEmpty())
        kitShareFiles(target, {path});
}

void App::shareText(const QString &target, const QString &title, const QString &body) const
{
    kitShareText(target, title, body);
}

QStringList App::urls(const QStringList &arguments)
{
    QStringList urls;
    for (const QString &argument : arguments) {
        const QUrl given(argument);
        if (given.isValid() && !given.scheme().isEmpty() && given.scheme().size() > 1)
            urls << given.toString();
        else
            urls << QUrl::fromLocalFile(QDir::cleanPath(QFileInfo(argument).absoluteFilePath())).toString();
    }
    return urls;
}

void App::Open(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    if (files.isEmpty())
        Q_EMIT raiseRequested();
    else
        Q_EMIT openRequested(files);
}

void App::OpenNew(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT newDocumentRequested();
}

App::~App()
{
    stopSpeaking();
}

Icons::Icons()
    : QQuickImageProvider(QQuickImageProvider::Pixmap)
{
}

QPixmap Icons::requestPixmap(const QString &id, QSize *size, const QSize &requestedSize)
{
    // The size asked is in points: the theme's art for that size (a
    // document's small one has an edge that shows on a light title bar,
    // which its large one, made smaller, has not), drawn for the screen.
    const QSize want = requestedSize.isValid() && requestedSize.width() > 0 && requestedSize.height() > 0
        ? QSize(qBound(1, requestedSize.width(), 1024), qBound(1, requestedSize.height(), 1024))
        : QSize(16, 16);
    QIcon icon = QIcon::fromTheme(id);
    if (icon.isNull())
        icon = QIcon::fromTheme(QStringLiteral("text-x-generic"));
    QPixmap pixmap = icon.pixmap(want, qGuiApp ? qGuiApp->devicePixelRatio() : 1.0);
    if (pixmap.isNull()) {
        pixmap = QPixmap(1, 1);
        pixmap.fill(Qt::transparent);
    }
    if (size)
        *size = pixmap.size();
    return pixmap;
}
