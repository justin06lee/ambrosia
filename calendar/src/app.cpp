#include "app.h"
#include "../../kit/zones.h"
#include "shadow.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QDate>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QGuiApplication>
#include <QLocale>
#include <QPalette>
#include <QProcess>
#include <QQmlEngine>
#include <QSaveFile>
#include <QStandardPaths>
#include <QStyleHints>
#include <QTimer>

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    connect(qGuiApp, &QGuiApplication::paletteChanged, this, &App::appearanceChanged);
    // Reminders' lists: where Reminders keeps them. Its directory says
    // when a list is made, renamed or removed, which is how they are
    // saved; several changes that come together are told of once.
    m_reminders = !options.reminders.isEmpty() ? options.reminders
                : options.apart ? QString()
                : QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation) + QStringLiteral("/ambrosia/reminders");
    m_settled.setSingleShot(true);
    m_settled.setInterval(250);
    connect(&m_settled, &QTimer::timeout, this, &App::remindersChanged);
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [this] { m_settled.start(); });
    if (!m_reminders.isEmpty() && QDir(m_reminders).exists())
        m_watcher.addPath(m_reminders);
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

bool App::offscreen() const
{
    return QGuiApplication::platformName() == QLatin1String("offscreen");
}

bool App::hour24() const
{
    // The locale's short time has no AM or PM in it.
    return !QLocale().timeFormat(QLocale::ShortFormat).contains(QLatin1Char('a'), Qt::CaseInsensitive);
}

int App::firstWeekday() const
{
    // Qt counts Monday 1 to Sunday 7.
    return QLocale().firstDayOfWeek() % 7;
}

bool App::dayFirst() const
{
    const QString format = QLocale().dateFormat(QLocale::ShortFormat);
    const qsizetype day = format.indexOf(QLatin1Char('d')), month = format.indexOf(QLatin1Char('M'));
    return day >= 0 && month >= 0 && day < month;
}

QString App::shortDate(const QString &day) const
{
    const QDate date = QDate::fromString(day, Qt::ISODate);
    return date.isValid() ? QLocale().toString(date, QLocale::ShortFormat) : day;
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || offscreen())
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow->create())
        qWarning("Calendar: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    QTimer::singleShot(900, window, [this, window] {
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

QVariantMap App::readFile(const QUrl &file) const
{
    const QString path = file.isLocalFile() ? file.toLocalFile() : file.toString();
    const QFileInfo info(path);
    QFile source(path);
    // (Sixteen megabytes: as the Store's largest.)
    if (!info.isFile() || info.size() > 16 * 1024 * 1024 || !source.open(QIODevice::ReadOnly))
        return {};
    return {{QStringLiteral("name"), info.completeBaseName()}, {QStringLiteral("text"), QString::fromUtf8(source.readAll())}};
}

void App::exportTo(QQuickWindow *window, const QString &name, const QString &text)
{
    // (A name with nothing in it that a file's can't have.)
    QString plain = name.trimmed();
    plain.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char(':'), QLatin1Char('-'));
    if (plain.isEmpty())
        plain = QStringLiteral("Calendar");
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Export"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    dialog->setFileMode(QFileDialog::AnyFile);
    dialog->setNameFilter(QStringLiteral("Calendar files (*.ics)"));
    dialog->setDefaultSuffix(QStringLiteral("ics"));
    dialog->setDirectory(QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation));
    dialog->selectFile(plain + QStringLiteral(".ics"));
    connect(dialog, &QFileDialog::fileSelected, this, [this, text](const QString &path) {
        if (!writeFile(path, text))
            Q_EMIT exportFailed();
    });
    // Over the window it is asked from.
    if (window) {
        dialog->winId();
        if (QWindow *handle = dialog->windowHandle())
            handle->setTransientParent(window);
    }
    dialog->open();
}

bool App::writeFile(const QString &path, const QString &text) const
{
    if (path.isEmpty())
        return false;
    QSaveFile target(path);
    if (!target.open(QIODevice::WriteOnly))
        return false;
    target.write(text.toUtf8());
    return target.commit();
}

QString App::zoneHere() const
{
    return kitZoneHere();
}

double App::zoneOffset(const QString &name, double at) const
{
    return kitZoneOffset(name, at);
}

QVariantList App::reminderFiles() const
{
    QVariantList lists;
    if (m_reminders.isEmpty())
        return lists;
    const QFileInfoList files = QDir(m_reminders).entryInfoList({QStringLiteral("*.ics")}, QDir::Files | QDir::Readable, QDir::Name);
    for (const QFileInfo &info : files) {
        // (Sixteen megabytes: as Reminders' own largest.)
        if (info.size() > 16 * 1024 * 1024 || info.fileName().startsWith(QLatin1Char('.')))
            continue;
        QFile source(info.absoluteFilePath());
        if (!source.open(QIODevice::ReadOnly))
            continue;
        lists.append(QVariantMap{
            {QStringLiteral("id"), info.completeBaseName()},
            {QStringLiteral("text"), QString::fromUtf8(source.readAll())},
            {QStringLiteral("stamp"), info.lastModified().toMSecsSinceEpoch()},
        });
    }
    return lists;
}

bool App::writeReminders(const QString &id, const QString &text)
{
    // (A name that stays inside the directory, of a list that is there.)
    if (m_reminders.isEmpty() || id.isEmpty() || id.contains(QLatin1Char('/')) || id.startsWith(QLatin1Char('.')) || text.isEmpty())
        return false;
    const QString path = m_reminders + QLatin1Char('/') + id + QStringLiteral(".ics");
    if (!QFile::exists(path))
        return false;
    // Whole or not at all, as Reminders writes one.
    QSaveFile target(path);
    if (!target.open(QIODevice::WriteOnly))
        return false;
    target.write(text.toUtf8());
    return target.commit();
}

void App::openReminders() const
{
    if (!QProcess::startDetached(QStringLiteral("ambrosia-reminders"), {}))
        qWarning("Calendar: couldn’t open Reminders");
}

QVariantList App::read(const QStringList &paths) const
{
    QVariantList files;
    for (const QString &path : paths) {
        const QVariantMap file = readFile(QUrl::fromLocalFile(QFileInfo(path).absoluteFilePath()));
        if (!file.isEmpty())
            files.append(file);
    }
    return files;
}

QVariantList App::takeFiles()
{
    const QVariantList files = read(m_options.files);
    m_options.files.clear();
    return files;
}

void App::Show(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
    const QVariantList given = read(files);
    if (!given.isEmpty())
        Q_EMIT filesGiven(given);
}

void App::Go(const QString &day)
{
    Q_EMIT dayAsked(day);
}
