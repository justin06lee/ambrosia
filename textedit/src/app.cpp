#include "app.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"
#include "docx.h"
#include "../../kit/placing.h"
#include "../../kit/recents.h"
#include "../../kit/resume.h"

#include <optional>
#include "shadow.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QClipboard>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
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

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    connect(qGuiApp, &QGuiApplication::paletteChanged, this, &App::appearanceChanged);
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
    if (!shadow->create())
        qWarning("TextEdit: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    QTimer::singleShot(700, window, [this, window] {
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

bool App::isPackage(const QUrl &file) const
{
    return file.fileName().endsWith(QLatin1String(".rtfd"), Qt::CaseInsensitive);
}

QUrl App::packageFor(const QUrl &file) const
{
    const QFileInfo info(file.toLocalFile());
    const QString stem = info.completeBaseName();
    QString path = info.dir().filePath(stem + QStringLiteral(".rtfd"));
    for (int n = 2; QFileInfo::exists(path); ++n)
        path = info.dir().filePath(QStringLiteral("%1 %2.rtfd").arg(stem).arg(n));
    return QUrl::fromLocalFile(path);
}

void App::openLink(const QString &link) const
{
    if (!link.isEmpty() && !QProcess::startDetached(QStringLiteral("xdg-open"), {link}))
        qWarning("TextEdit: couldn’t open %s", qPrintable(link));
}

void App::copyText(const QString &text) const
{
    QGuiApplication::clipboard()->setText(text);
}

void App::copyLink(const QString &url, const QString &label) const
{
    if (url.isEmpty())
        return;
    const QString shown = label.trimmed().isEmpty() ? url : label.trimmed();
    auto *mime = new QMimeData;
    mime->setText(url);
    mime->setUrls({QUrl::fromUserInput(url)});
    mime->setHtml(QStringLiteral("<a href=\"%1\">%2</a>").arg(url.toHtmlEscaped(), shown.toHtmlEscaped()));
    QGuiApplication::clipboard()->setMimeData(mime);
}

void App::discard(const QUrl &file) const
{
    const QString path = file.toLocalFile();
    if (!path.isEmpty() && QFileInfo(path).isFile() && !QFile::moveToTrash(path))
        QFile::remove(path);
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
    const bool package = QFileInfo(file.toLocalFile()).isDir();
    QFile source(package ? file.toLocalFile() + QStringLiteral("/TXT.rtf") : file.toLocalFile());
    if (!source.open(QIODevice::ReadOnly))
        return {{QStringLiteral("ok"), false},
                {QStringLiteral("error"), package ? QStringLiteral("It is a folder without a rich text document’s text in it.") : source.errorString()}};
    const QByteArray data = source.readAll();
    QVariantMap out{{QStringLiteral("ok"), true}, {QStringLiteral("package"), package}};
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
    if (data.startsWith("{\\rtf")) {
        out[QStringLiteral("rtf")] = true;
        out[QStringLiteral("text")] = QString::fromLatin1(data);
        return out;
    }
    out[QStringLiteral("rtf")] = false;
    // A web page, by its name: in the encoding it names itself (a mark at
    // its start, a meta element), UTF-8 where it names none.
    static const QRegularExpression page(QStringLiteral("\\.(html?|xhtml)$"), QRegularExpression::CaseInsensitiveOption);
    const bool html = !package && file.fileName().contains(page);
    out[QStringLiteral("html")] = html;
    const auto marked = QStringConverter::encodingForData(data);
    QStringDecoder decoder = html ? QStringDecoder::decoderForHtml(data) : QStringDecoder(named(encoding).value_or(marked.value_or(QStringConverter::Utf8)));
    QString text = decoder.decode(data);
    if (decoder.hasError())
        text = QString::fromLatin1(data);
    // One kind of line end inside; a file's own is not kept.
    text.replace(QLatin1String("\r\n"), QLatin1String("\n"));
    text.replace(QLatin1Char('\r'), QLatin1Char('\n'));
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
    kitNoteRecent(QStringLiteral("textedit"), file);
    Q_EMIT recentsChanged();
}

void App::clearRecents()
{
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
            if (comma > 0) {
                const QByteArray what = source.mid(comma + 1).toLatin1();
                bytes = source.left(comma).endsWith(QLatin1String(";base64"), Qt::CaseInsensitive) ? QByteArray::fromBase64(what)
                                                                                                  : QByteArray::fromPercentEncoding(what);
            }
        } else {
            const QUrl url(source);
            QFile file(url.isLocalFile() ? url.toLocalFile() : QString());
            if (url.isLocalFile() && file.size() <= 64ll * 1024 * 1024 && file.open(QIODevice::ReadOnly)) {
                bytes = file.readAll();
                name = QFileInfo(file).fileName();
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
            if (name.isEmpty() || name.contains(QLatin1Char('/')))
                name = QStringLiteral("unknown.") + QString::fromLatin1(format == "jpeg" ? QByteArray("jpg") : format);
            const QFileInfo info(name);
            QString free = name;
            for (int n = 2; taken.contains(free, Qt::CaseInsensitive); ++n)
                free = info.completeBaseName() + QLatin1Char(' ') + QString::number(n) + (info.suffix().isEmpty() ? QString() : QLatin1Char('.') + info.suffix());
            QFile out(folder + QLatin1Char('/') + free);
            if (out.open(QIODevice::WriteOnly) && out.write(bytes) == bytes.size()) {
                made = free;
                taken.append(free);
                held += bytes.size();
            }
        }
        had.insert(source, made);
        names.append(made);
    }
    return {{QStringLiteral("folder"), taken.isEmpty() ? QString() : QUrl::fromLocalFile(folder).toString()}, {QStringLiteral("names"), names}};
}

QString App::write(const QUrl &file, const QString &text, bool bytes, const QString &encoding) const
{
    QSaveFile target(file.toLocalFile());
    if (!target.open(QIODevice::WriteOnly))
        return target.errorString();
    if (bytes) {
        target.write(text.toLatin1());
    } else {
        // UTF-16 carries its mark, so it is read back as what it is.
        const auto to = named(encoding).value_or(QStringConverter::Utf8);
        QStringEncoder encoder(to, to == QStringConverter::Utf16 ? QStringConverter::Flag::WriteBom : QStringConverter::Flag::Default);
        target.write(encoder.encode(text));
    }
    if (!target.commit())
        return target.errorString();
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
    dialog->open();
}

QString App::relocate(const QUrl &from, const QUrl &to) const
{
    const QString src = from.isLocalFile() ? from.toLocalFile() : from.toString();
    const QString dst = to.isLocalFile() ? to.toLocalFile() : to.toString();
    if (src.isEmpty() || dst.isEmpty())
        return QStringLiteral("Invalid path.");
    if (QDir::cleanPath(src) == QDir::cleanPath(dst))
        return {};
    const QFileInfo srcInfo(src);
    if (!srcInfo.exists())
        return QStringLiteral("The original file could not be found.");
    const QFileInfo dstInfo(dst);
    if (dstInfo.exists()) {
        if (dstInfo.isDir()) {
            if (!QDir(dst).removeRecursively())
                return QStringLiteral("Could not replace existing package.");
        } else if (!QFile::remove(dst)) {
            return QStringLiteral("Could not replace existing file.");
        }
    }
    if (QFile::rename(src, dst))
        return {};
    // Fallback across filesystems for regular files.
    if (srcInfo.isFile() && QFile::copy(src, dst)) {
        QFile::remove(src);
        return {};
    }
    return QStringLiteral("The document could not be moved or renamed.");
}

void App::reveal(const QUrl &file) const
{
    const QString path = file.isLocalFile() ? file.toLocalFile() : file.toString();
    if (path.isEmpty())
        return;
    QDBusMessage call = QDBusMessage::createMethodCall(
        QStringLiteral("org.freedesktop.FileManager1"),
        QStringLiteral("/org/freedesktop/FileManager1"),
        QStringLiteral("org.freedesktop.FileManager1"),
        QStringLiteral("ShowItems"));
    call << QStringList{QUrl::fromLocalFile(path).toString()} << QString();
    QDBusConnection::sessionBus().asyncCall(call);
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

App::~App()
{
    stopSpeaking();
}

bool App::speak(const QString &text)
{
    stopSpeaking();
    const QString trimmed = text.trimmed();
    if (trimmed.isEmpty())
        return false;

    QString program;
    QStringList args;
    bool useStdin = false;
    if (const QString p = QStandardPaths::findExecutable(QStringLiteral("spd-say")); !p.isEmpty()) {
        program = p;
        args << QStringLiteral("--wait") << QStringLiteral("--") << trimmed.left(16384);
    } else if (const QString p = QStandardPaths::findExecutable(QStringLiteral("espeak-ng")); !p.isEmpty()) {
        program = p;
        args << QStringLiteral("--stdin");
        useStdin = true;
    } else if (const QString p = QStandardPaths::findExecutable(QStringLiteral("espeak")); !p.isEmpty()) {
        program = p;
        args << QStringLiteral("--stdin");
        useStdin = true;
    } else if (const QString p = QStandardPaths::findExecutable(QStringLiteral("say")); !p.isEmpty()) {
        program = p;
        args << QStringLiteral("-f") << QStringLiteral("-");
        useStdin = true;
    } else {
        return false;
    }

    auto *proc = new QProcess(this);
    m_speech = proc;
    m_speaking = true;
    Q_EMIT speakingChanged();
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        if (m_speech == proc) {
            m_speech = nullptr;
            if (m_speaking) {
                m_speaking = false;
                Q_EMIT speakingChanged();
            }
        }
        proc->deleteLater();
    });
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError) {
        if (m_speech == proc) {
            m_speech = nullptr;
            if (m_speaking) {
                m_speaking = false;
                Q_EMIT speakingChanged();
            }
        }
        proc->deleteLater();
    });
    proc->start(program, args);
    if (useStdin) {
        proc->write(trimmed.toUtf8());
        proc->closeWriteChannel();
    }
    return true;
}

void App::stopSpeaking()
{
    if (m_speech) {
        QProcess *proc = m_speech;
        m_speech = nullptr;
        proc->disconnect(this);
        if (proc->state() != QProcess::NotRunning) {
            proc->terminate();
            if (!proc->waitForFinished(250))
                proc->kill();
        }
        proc->deleteLater();
    }
    if (m_speaking) {
        m_speaking = false;
        Q_EMIT speakingChanged();
    }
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
    const QSize want = requestedSize.isValid() ? requestedSize : QSize(16, 16);
    QIcon icon = QIcon::fromTheme(id);
    if (icon.isNull())
        icon = QIcon::fromTheme(QStringLiteral("text-x-generic"));
    const QPixmap pixmap = icon.pixmap(want, qGuiApp->devicePixelRatio());
    if (size)
        *size = pixmap.size();
    return pixmap;
}
