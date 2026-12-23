#pragma once

#include <QObject>
#include <QProcess>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

// Storage: the disk's use, and in the background at the lowest priority what
// takes it; while the page shows. And emptying the Trash automatically, KDE's
// own setting (ktrashrc), which its Trash acts on.
class Storage : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString volume READ volume CONSTANT)
    Q_PROPERTY(QString usedText READ usedText NOTIFY changed)
    Q_PROPERTY(qreal total READ total NOTIFY changed)
    Q_PROPERTY(qreal used READ used NOTIFY changed)
    // [{name, bytes (-1 until known), text}], the last being what's left over.
    Q_PROPERTY(QVariantList categories READ categories NOTIFY changed)
    Q_PROPERTY(bool emptyTrash READ emptyTrash WRITE setEmptyTrash NOTIFY changed)
    // Top largest files/folders for the currently inspected category sheet.
    Q_PROPERTY(QVariantList details READ details NOTIFY detailsChanged)
    Q_PROPERTY(bool detailsLoading READ detailsLoading NOTIFY detailsChanged)

public:
    explicit Storage(QObject *parent = nullptr);

    QString volume() const;
    QString usedText() const;
    qreal total() const;
    qreal used() const;
    QVariantList categories() const;
    bool emptyTrash() const;
    void setEmptyTrash(bool on);
    QVariantList details() const { return m_details; }
    bool detailsLoading() const { return m_detailsLoading; }

    Q_INVOKABLE void start();
    Q_INVOKABLE void stop();
    Q_INVOKABLE void loadCategory(const QString &name);
    Q_INVOKABLE void revealInFiles(const QString &path) const;
    Q_INVOKABLE void trashItem(const QString &path, const QString &categoryName);
    Q_INVOKABLE void emptyTrashNow();

Q_SIGNALS:
    void changed();
    void detailsChanged();

private:
    void next();

    QProcess m_du;
    QProcess m_detailDu;
    int m_scanning = -1;
    QList<qint64> m_sizes;
    QVariantList m_details;
    bool m_detailsLoading = false;
    QString m_detailCategory;
};
