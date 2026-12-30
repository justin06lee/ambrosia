#include "tags.h"
#include "app.h"
#include "index.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QQmlEngine>
#include <QRegularExpression>
#include <QSaveFile>
#include <QStandardPaths>

#include <algorithm>
#include <cerrno>
#include <cstring>

#include <sys/xattr.h>

namespace {

const char key[] = "user.xdg.tags";

QString storePath()
{
    QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        cfg = QDir::homePath() + QStringLiteral("/.config");
    return cfg + QStringLiteral("/ambrosia/files/tags.json");
}

}

Tags *Tags::instance()
{
    static Tags *tags = new Tags;
    return tags;
}

Tags *Tags::create(QQmlEngine *, QJSEngine *)
{
    QJSEngine::setObjectOwnership(instance(), QJSEngine::CppOwnership);
    return instance();
}

Tags::Tags(QObject *parent)
    : QObject(parent)
{
    load();
}

void Tags::load()
{
    // Finder's own, always there and in its order.
    m_tags = {{QStringLiteral("Red"), QStringLiteral("red")},       {QStringLiteral("Orange"), QStringLiteral("orange")},
              {QStringLiteral("Yellow"), QStringLiteral("yellow")}, {QStringLiteral("Green"), QStringLiteral("green")},
              {QStringLiteral("Blue"), QStringLiteral("blue")},     {QStringLiteral("Purple"), QStringLiteral("purple")},
              {QStringLiteral("Gray"), QStringLiteral("gray")}};
    m_favorites.clear();
    for (const Tag &tag : std::as_const(m_tags))
        m_favorites << tag.name;
    static constexpr qint64 kMaxTagsBytes = 4 << 20;
    const QString sp = storePath();
    const QFileInfo fi(sp);
    if (!fi.exists()) {
        m_corrupt = false;
        return;
    }
    if (!fi.isFile() || fi.size() > kMaxTagsBytes) {
        m_corrupt = true;
        return;
    }
    QFile file(sp);
    if (!file.open(QIODevice::ReadOnly)) {
        m_corrupt = true;
        return;
    }
    const QByteArray raw = file.read(kMaxTagsBytes + 1);
    if (raw.size() > kMaxTagsBytes) {
        m_corrupt = true;
        return;
    }
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        m_corrupt = true;
        return;
    }
    m_corrupt = false;
    const QJsonObject store = doc.object();
    const QJsonArray list = store.value(QStringLiteral("tags")).toArray();
    if (list.isEmpty())
        return;
    m_tags.clear();
    for (const QJsonValue &value : list) {
        const QJsonObject tag = value.toObject();
        const QString name = tag.value(QStringLiteral("name")).toString().trimmed();
        if (!name.isEmpty())
            m_tags.append({name, tag.value(QStringLiteral("color")).toString(), tag.value(QStringLiteral("hidden")).toBool()});
    }
    // A store from before there were favorites: the first seven with a
    // color, which is what the menus showed then.
    m_favorites.clear();
    if (store.contains(QStringLiteral("favorites"))) {
        for (const QJsonValue &name : store.value(QStringLiteral("favorites")).toArray())
            m_favorites << name.toString();
    } else {
        for (const Tag &tag : std::as_const(m_tags))
            if (!tag.color.isEmpty() && m_favorites.size() < 7)
                m_favorites << tag.name;
    }
}

void Tags::save() const
{
    if (m_corrupt) {
        App::tell({
            {QStringLiteral("heading"), QStringLiteral("Tag changes couldn’t be saved.")},
            {QStringLiteral("detail"), QStringLiteral("“%1” is unreadable or corrupt and was left unchanged. Fix or move that file aside to recover.").arg(storePath())},
        });
        return;
    }
    QJsonArray list;
    for (const Tag &tag : m_tags) {
        QJsonObject each{{QStringLiteral("name"), tag.name}, {QStringLiteral("color"), tag.color}};
        if (tag.hidden)
            each.insert(QStringLiteral("hidden"), true);
        list.append(each);
    }
    QDir().mkpath(QFileInfo(storePath()).absolutePath());
    QSaveFile file(storePath());
    if (file.open(QIODevice::WriteOnly)) {
        file.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
        const QByteArray payload = QJsonDocument(QJsonObject{{QStringLiteral("tags"), list},
                                                             {QStringLiteral("favorites"), QJsonArray::fromStringList(m_favorites)}})
                                       .toJson();
        if (file.write(payload) == payload.size())
            file.commit();
        else
            file.cancelWriting();
    }
}

QString Tags::displayName(const QString &name) const
{
    if (name == QLatin1String("Red"))
        return tr("Red");
    if (name == QLatin1String("Orange"))
        return tr("Orange");
    if (name == QLatin1String("Yellow"))
        return tr("Yellow");
    if (name == QLatin1String("Green"))
        return tr("Green");
    if (name == QLatin1String("Blue"))
        return tr("Blue");
    if (name == QLatin1String("Purple"))
        return tr("Purple");
    if (name == QLatin1String("Gray"))
        return tr("Gray");
    return name;
}

QVariantList Tags::all() const
{
    QVariantList list;
    for (const Tag &tag : m_tags)
        list << QVariantMap{{QStringLiteral("name"), tag.name},
                            {QStringLiteral("label"), displayName(tag.name)},
                            {QStringLiteral("color"), tag.color},
                            {QStringLiteral("hidden"), tag.hidden}};
    return list;
}

QVariantList Tags::favorites() const
{
    QVariantList list;
    for (const QString &name : m_favorites)
        for (const Tag &tag : m_tags)
            if (tag.name == name) {
                list << QVariantMap{{QStringLiteral("name"), tag.name},
                                    {QStringLiteral("label"), displayName(tag.name)},
                                    {QStringLiteral("color"), tag.color}};
                break;
            }
    return list;
}

QString Tags::create()
{
    const QString base = QStringLiteral("Untitled Tag");
    QString name = base;
    auto exists = [&](const QString &candidate) {
        return std::any_of(m_tags.begin(), m_tags.end(), [&](const Tag &tag) { return tag.name.compare(candidate, Qt::CaseInsensitive) == 0; });
    };
    for (int n = 2; exists(name) && n < 10000; ++n)
        name = base + QLatin1Char(' ') + QString::number(n);
    if (exists(name))
        return {};
    m_tags.append({name, QString()});
    save();
    Q_EMIT listChanged();
    return name;
}

void Tags::setShown(const QString &name, bool shown)
{
    for (Tag &tag : m_tags)
        if (tag.name == name) {
            if (tag.hidden == !shown)
                return;
            tag.hidden = !shown;
            save();
            Q_EMIT listChanged();
            return;
        }
}

void Tags::move(int from, int to)
{
    if (from < 0 || from >= m_tags.size())
        return;
    to = std::clamp(to, 0, int(m_tags.size()) - 1);
    if (to == from)
        return;
    m_tags.move(from, to);
    save();
    Q_EMIT listChanged();
}

void Tags::askRemove(const QString &name)
{
    if (std::none_of(m_tags.begin(), m_tags.end(), [&](const Tag &tag) { return tag.name == name; }))
        return;
    const QVariantList buttons = {QVariantMap{{QStringLiteral("text"), QStringLiteral("Cancel")}, {QStringLiteral("role"), QStringLiteral("cancel")}, {QStringLiteral("cancel"), true}},
                                  QVariantMap{{QStringLiteral("text"), QStringLiteral("Delete Tag")}, {QStringLiteral("role"), QStringLiteral("delete")}, {QStringLiteral("primary"), true}}};
    App::tell({{QStringLiteral("heading"), QStringLiteral("Are you sure you want to delete the tag “%1”?").arg(name)},
               {QStringLiteral("detail"), QStringLiteral("Deleting a tag removes it from every item it is attached to.")},
               {QStringLiteral("buttons"), buttons}},
              [this, name](const QString &role, const QString &) {
                  if (role == QLatin1String("delete"))
                      removeTag(name);
              });
}

void Tags::setFavorites(const QStringList &names)
{
    QStringList favorites;
    for (const QString &name : names)
        if (!favorites.contains(name) && std::any_of(m_tags.begin(), m_tags.end(), [&](const Tag &tag) { return tag.name == name; }))
            favorites << name;
    if (favorites == m_favorites)
        return;
    m_favorites = favorites;
    save();
    Q_EMIT listChanged();
}

QStringList Tags::read(const QString &path)
{
    const QByteArray native = QFile::encodeName(path);
    char stackBuf[4096];
    QByteArray heapBuf;
    const char *data = stackBuf;
    ssize_t got = lgetxattr(native.constData(), key, stackBuf, sizeof stackBuf);
    if (got < 0 && errno == ERANGE) {
        const ssize_t needed = lgetxattr(native.constData(), key, nullptr, 0);
        if (needed > 0 && needed <= (1 << 20)) {
            heapBuf.resize(int(needed));
            got = lgetxattr(native.constData(), key, heapBuf.data(), size_t(needed));
            data = heapBuf.constData();
        }
    }
    if (got <= 0)
        return {};
    QStringList names;
    for (const QString &name : QString::fromUtf8(data, got).split(QLatin1Char(','), Qt::SkipEmptyParts))
        if (const QString trimmed = name.trimmed(); !trimmed.isEmpty() && !names.contains(trimmed))
            names << trimmed;
    return names;
}

QString Tags::colorOf(const QString &name) const
{
    for (const Tag &tag : m_tags)
        if (tag.name.compare(name, Qt::CaseInsensitive) == 0)
            return tag.color;
    return {};
}

QStringList Tags::colorsOf(const QStringList &names) const
{
    QStringList colors;
    for (const QString &name : names)
        if (const QString color = colorOf(name); !color.isEmpty())
            colors << color;
    return colors;
}

QStringList Tags::of(const QUrl &url) const
{
    return url.isLocalFile() ? read(url.toLocalFile()) : QStringList();
}

QStringList Tags::common(const QList<QUrl> &urls) const
{
    if (urls.isEmpty())
        return {};
    QStringList names = of(urls.first());
    for (qsizetype i = 1; i < urls.size() && !names.isEmpty(); ++i) {
        const QStringList other = of(urls[i]);
        names.removeIf([&](const QString &name) { return !other.contains(name); });
    }
    return names;
}

void Tags::toggle(const QList<QUrl> &urls, const QString &name)
{
    edit(urls, name, !common(urls).contains(name));
}

void Tags::add(const QList<QUrl> &urls, const QString &name)
{
    edit(urls, name, true);
}

void Tags::remove(const QList<QUrl> &urls, const QString &name)
{
    edit(urls, name, false);
}

void Tags::edit(const QList<QUrl> &urls, const QString &given, bool on)
{
    // A comma would split the name in two where Dolphin reads it.
    QString name = given.trimmed();
    name.remove(QChar(0));
    name.replace(QLatin1Char(','), QLatin1Char(' '));
    if (name.isEmpty())
        return;
    // A tag known by another case keeps its own name.
    for (const Tag &tag : std::as_const(m_tags))
        if (tag.name.compare(name, Qt::CaseInsensitive) == 0)
            name = tag.name;
    QList<QUrl> done;
    QList<QStringList> before, after;
    for (const QUrl &url : urls) {
        if (!url.isLocalFile())
            continue;
        QStringList names = read(url.toLocalFile());
        if (names.contains(name) == on)
            continue;
        const QStringList was = names;
        if (on)
            names << name; // a new tag goes last, and shows first
        else
            names.removeAll(name);
        if (!write(url, names))
            continue;
        done << url;
        before << was;
        after << names;
    }
    if (on && colorOf(name).isEmpty() && std::none_of(m_tags.begin(), m_tags.end(), [&](const Tag &t) { return t.name == name; })) {
        m_tags.append({name, QString()});
        save();
        Q_EMIT listChanged();
    }
    if (!done.isEmpty()) {
        Q_EMIT changed(done);
        Q_EMIT edited(done, before, after);
    }
}

bool Tags::write(const QUrl &url, const QStringList &names)
{
    const QByteArray path = QFile::encodeName(url.toLocalFile());
    const QByteArray value = names.join(QLatin1Char(',')).toUtf8();
    const int result = value.isEmpty() ? lremovexattr(path.constData(), key)
                                       : lsetxattr(path.constData(), key, value.constData(), value.size(), 0);
    if (result != 0 && !(value.isEmpty() && errno == ENODATA)) {
        qWarning("Files: couldn't tag %s: %s", path.constData(), strerror(errno));
        return false;
    }
    return true;
}

void Tags::restore(const QList<QUrl> &urls, const QList<QStringList> &tags)
{
    QList<QUrl> done;
    for (qsizetype i = 0; i < urls.size() && i < tags.size(); ++i)
        if (urls[i].isLocalFile() && write(urls[i], tags[i]))
            done << urls[i];
    if (!done.isEmpty())
        Q_EMIT changed(done);
}

void Tags::setColor(const QString &name, const QString &color)
{
    for (Tag &tag : m_tags)
        if (tag.name == name) {
            if (tag.color == color)
                return;
            tag.color = color;
            save();
            Q_EMIT listChanged();
            return;
        }
}

void Tags::retag(const QString &name, const QString &to)
{
    Index::Query query;
    query.tag = name;
    query.limit = 1000000;
    const Index::Result found = Index::instance()->find(query);
    QList<QUrl> done;
    for (const std::string &path : found.paths) {
        const QUrl url = QUrl::fromLocalFile(QString::fromStdString(path));
        QStringList names = read(url.toLocalFile());
        const qsizetype at = names.indexOf(name);
        if (at < 0)
            continue;
        if (to.isEmpty() || names.contains(to))
            names.removeAt(at);
        else
            names[at] = to;
        if (write(url, names))
            done << url;
    }
    if (!done.isEmpty())
        Q_EMIT changed(done);
}

bool Tags::rename(const QString &name, const QString &given)
{
    QString to = given.trimmed();
    to.remove(QChar(0));
    to.replace(QLatin1Char(','), QLatin1Char(' '));
    if (to.isEmpty() || to == name)
        return false;
    Tag *tag = nullptr;
    for (Tag &each : m_tags) {
        if (each.name == name)
            tag = &each;
        else if (each.name.compare(to, Qt::CaseInsensitive) == 0)
            return false;
    }
    if (!tag)
        return false;
    retag(name, to);
    tag->name = to;
    m_favorites.replaceInStrings(QRegularExpression(QLatin1Char('^') + QRegularExpression::escape(name) + QLatin1Char('$')), to);
    save();
    Q_EMIT listChanged();
    return true;
}

void Tags::removeTag(const QString &name)
{
    const auto at = std::find_if(m_tags.begin(), m_tags.end(), [&](const Tag &tag) { return tag.name == name; });
    if (at == m_tags.end())
        return;
    retag(name, QString());
    m_tags.erase(at);
    m_favorites.removeAll(name);
    save();
    Q_EMIT listChanged();
}
