// Shared Qt translation loader for Ambrosia native apps (Round AEY).
// Installs an AmbrosiaTranslator that resolves exact (context, source) entries
// first and falls back to the shared "Ambrosia" context in the same .qm file.
#pragma once

#include <QCoreApplication>
#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QLocale>
#include <QStringList>
#include <QTranslator>
#include <cstring>

class AmbrosiaTranslator : public QTranslator
{
public:
    using QTranslator::QTranslator;

    QString translate(const char *context, const char *sourceText, const char *disambiguation = nullptr, int n = -1) const override
    {
        QString hit = QTranslator::translate(context, sourceText, disambiguation, n);
        if (!hit.isEmpty())
            return hit;
        if (context && std::strcmp(context, "Ambrosia") != 0)
            hit = QTranslator::translate("Ambrosia", sourceText, disambiguation, n);
        return hit;
    }
};

inline QString kitPreferredLocaleName()
{
    for (const char *var : {"AMBROSIA_LANG", "LANGUAGE", "LC_ALL", "LC_MESSAGES", "LANG"}) {
        QString v = qEnvironmentVariable(var).trimmed();
        if (v.isEmpty())
            continue;
        const int colon = v.indexOf(QLatin1Char(':'));
        if (colon > 0)
            v = v.left(colon);
        const int dot = v.indexOf(QLatin1Char('.'));
        if (dot > 0)
            v = v.left(dot);
        const int at = v.indexOf(QLatin1Char('@'));
        if (at > 0)
            v = v.left(at);
        if (!v.isEmpty() && v != QLatin1String("C") && v != QLatin1String("POSIX"))
            return v;
    }
    return QLocale::system().name();
}

inline bool kitInstallTranslator(QCoreApplication *app, const QString &domain)
{
    if (!app || domain.isEmpty())
        return false;
    const QString loc = kitPreferredLocaleName();
    if (!qEnvironmentVariable("AMBROSIA_LANG").trimmed().isEmpty() && !loc.isEmpty())
        QLocale::setDefault(QLocale(loc));
    if (auto *gui = qobject_cast<QGuiApplication *>(app); gui && !loc.isEmpty()) {
        if (QLocale(loc).textDirection() == Qt::RightToLeft)
            gui->setLayoutDirection(Qt::RightToLeft);
    }
    if (loc.isEmpty() || loc.startsWith(QLatin1String("en"), Qt::CaseInsensitive))
        return false;

    QStringList langCandidates;
    langCandidates << loc;
    const int sep = loc.indexOf(QLatin1Char('_'));
    if (sep > 0)
        langCandidates << loc.left(sep);
    const int dash = loc.indexOf(QLatin1Char('-'));
    if (dash > 0)
        langCandidates << loc.left(dash);

    QStringList searchDirs;
    const QString envDir = qEnvironmentVariable("AMBROSIA_TRANSLATIONS_DIR").trimmed();
    if (!envDir.isEmpty())
        searchDirs << envDir;
    searchDirs << QStringLiteral("/usr/share/ambrosia/translations");
    searchDirs << QDir(QCoreApplication::applicationDirPath()).filePath(QStringLiteral("../share/ambrosia/translations"));
    searchDirs << QDir(QCoreApplication::applicationDirPath()).filePath(QStringLiteral("translations"));

    auto installDomain = [&](const QString &dom) -> bool {
        if (dom.isEmpty())
            return false;
        auto *translator = new AmbrosiaTranslator(app);
        for (const QString &dir : std::as_const(searchDirs)) {
            for (const QString &code : std::as_const(langCandidates)) {
                const QString file = QDir(dir).filePath(dom + QLatin1Char('_') + code + QLatin1String(".qm"));
                if (QFileInfo::exists(file) && translator->load(file)) {
                    app->installTranslator(translator);
                    return true;
                }
            }
        }
        delete translator;
        return false;
    };

    // Install shared kit catalog first (lower precedence), then app domain
    // second (Qt searches translators in reverse installation order, so app
    // catalogs override kit defaults when desired; Round AFL).
    const bool kitOk = (domain != QLatin1String("ambrosia-kit"))
        ? installDomain(QStringLiteral("ambrosia-kit"))
        : false;
    const bool appOk = installDomain(domain);
    return appOk || kitOk;
}
