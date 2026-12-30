#pragma once

#include <QList>
#include <QObject>
#include <QStringList>
#include <QUrl>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

// Finder's tags. An item's tags are its user.xdg.tags attribute, names
// separated by commas, as Dolphin and Baloo keep them, so both apps see the
// same tags. Which tags there are, in the sidebar's order, and their colors
// are kept in ~/.config/ambrosia/files/tags.json; Finder's seven colored
// tags come first.
class Tags : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    // [{name, color, hidden}], color "red" … "gray", or "" for a tag
    // without one; hidden, it is kept out of the sidebar (Settings' Tags
    // tab), and is a tag everywhere else.
    Q_PROPERTY(QVariantList all READ all NOTIFY listChanged)
    // The favorite tags, [{name, color}]: the dots a shortcut menu offers
    // (Settings' Tags tab sets them; Finder's seven colors to begin with).
    Q_PROPERTY(QVariantList favorites READ favorites NOTIFY listChanged)

public:
    static Tags *instance();
    static Tags *create(QQmlEngine *, QJSEngine *);

    QVariantList all() const;
    QVariantList favorites() const;
    // Localized display label for Finder's seven built-in tags while keeping
    // canonical tag keys ("Red"..."Gray") unchanged on disk and in xattrs.
    Q_INVOKABLE QString displayName(const QString &name) const;

    // An item's tags, read from the file (local paths).
    static QStringList read(const QString &path);
    // The colors of the tags among names that have one, in order.
    QStringList colorsOf(const QStringList &names) const;
    Q_INVOKABLE QString colorOf(const QString &name) const;
    Q_INVOKABLE QStringList of(const QUrl &url) const;
    // The tags every one of urls has (what File > Tags checks).
    Q_INVOKABLE QStringList common(const QList<QUrl> &urls) const;
    // Gives every item the tag, or takes it from all when all have it.
    Q_INVOKABLE void toggle(const QList<QUrl> &urls, const QString &name);
    Q_INVOKABLE void add(const QList<QUrl> &urls, const QString &name);
    Q_INVOKABLE void remove(const QList<QUrl> &urls, const QString &name);
    // A tag's color ("red" … "gray", or "" for none), as the sidebar's
    // tag menu sets it.
    Q_INVOKABLE void setColor(const QString &name, const QString &color);
    // A tag's new name, on the list and on every item the index knows to
    // have it. False where another tag has that name already, or it is
    // empty. Not one of Undo's, as in Finder.
    Q_INVOKABLE bool rename(const QString &name, const QString &to);
    // Takes the tag off the list and off every item the index knows to
    // have it.
    Q_INVOKABLE void removeTag(const QString &name);
    // Settings' Tags tab. A new tag with no color, named "Untitled Tag"
    // (then "Untitled Tag 2"…): its name. Whether the sidebar lists a
    // tag. A tag moved to another place in the list (the sidebar's
    // order). The favorite tags, by name, in order.
    Q_INVOKABLE QString create();
    Q_INVOKABLE void setShown(const QString &name, bool shown);
    Q_INVOKABLE void move(int from, int to);
    Q_INVOKABLE void setFavorites(const QStringList &names);
    // Asks, by Finder's alert, and then takes the tag away (removeTag).
    Q_INVOKABLE void askRemove(const QString &name);
    // Puts each item's tags back as they were (Undo and Redo), without
    // recording it as an edit.
    void restore(const QList<QUrl> &urls, const QList<QStringList> &tags);

Q_SIGNALS:
    void listChanged();
    // These items' tags changed.
    void changed(const QList<QUrl> &urls);
    // An edit to record for Undo: the items and their tags before and after.
    void edited(const QList<QUrl> &urls, const QList<QStringList> &before, const QList<QStringList> &after);

private:
    explicit Tags(QObject *parent = nullptr);
    void load();
    void save() const;
    void edit(const QList<QUrl> &urls, const QString &name, bool on);
    // On every item with the tag: its name changed to `to`, or (empty) gone.
    void retag(const QString &name, const QString &to);
    static bool write(const QUrl &url, const QStringList &names);

    struct Tag {
        QString name;
        QString color;
        bool hidden = false;
    };
    QList<Tag> m_tags;
    bool m_corrupt = false;
    // Names; a name that is no tag's any more is passed over.
    QStringList m_favorites;
};
