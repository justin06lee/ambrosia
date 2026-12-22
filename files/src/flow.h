#pragma once

#include <QColor>
#include <QObject>
#include <QQuickImageProvider>
#include <QString>
#include <QtQml/qqmlregistration.h>

#include <memory>

namespace Previews {
class Flow;
}

// A document whole, for Quick Look to scroll through (Previews::Flow): read
// and laid out on a thread of the pool, then shown as strips stripTall
// points tall, each an image://flow source (source + "/" + its number).
// thumb is the item's thumbnail source: it names the file and its time, so
// a changed file is read again.
class DocumentFlow : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString thumb READ thumb WRITE setThumb NOTIFY thumbChanged)
    // The color of words that name none (a Word document's stay black on its white sheet).
    Q_PROPERTY(QColor ink READ ink WRITE setInk NOTIFY inkChanged)
    Q_PROPERTY(bool loading READ loading NOTIFY changed)
    Q_PROPERTY(bool ready READ ready NOTIFY changed)
    // In points: the panel's content across, all of the document, and what
    // the panel shows of it at first.
    Q_PROPERTY(qreal wide READ wide NOTIFY changed)
    Q_PROPERTY(qreal tall READ tall NOTIFY changed)
    Q_PROPERTY(qreal pageTall READ pageTall NOTIFY changed)
    Q_PROPERTY(bool sheet READ sheet NOTIFY changed)
    Q_PROPERTY(int strips READ strips NOTIFY changed)
    Q_PROPERTY(int stripTall READ stripTall CONSTANT)
    Q_PROPERTY(QString source READ source NOTIFY changed)
    Q_PROPERTY(QString plainText READ plainText NOTIFY changed)

public:
    explicit DocumentFlow(QObject *parent = nullptr);
    ~DocumentFlow() override;

    QString thumb() const { return m_thumb; }
    void setThumb(const QString &thumb);
    QColor ink() const { return m_ink; }
    void setInk(const QColor &ink);
    bool loading() const { return m_loading; }
    bool ready() const { return m_flow != nullptr; }
    qreal wide() const;
    qreal tall() const;
    qreal pageTall() const;
    bool sheet() const;
    int strips() const;
    int stripTall() const { return 512; }
    QString source() const;
    QString plainText() const;
    Q_INVOKABLE void copyAll() const;

    // Whether a file of this name is flowed at all (rich text, a Word
    // document, an OpenDocument text): by its name alone.
    static bool flows(const QString &name);

signals:
    void thumbChanged();
    void inkChanged();
    void changed();

private:
    void load();
    void keep(std::shared_ptr<const Previews::Flow> flow);

    QString m_thumb;
    QColor m_ink = Qt::black;
    bool m_loading = false;
    quint64 m_asked = 0; // the latest reading asked for
    quint64 m_id = 0;    // the flow's name for the strips' provider
    std::shared_ptr<const Previews::Flow> m_flow;
};

// The strips of the flows now shown: image://flow/ID/NUMBER, drawn as wide
// in pixels as the size asked for.
class FlowStrips : public QQuickImageProvider
{
public:
    FlowStrips();
    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override;
};
