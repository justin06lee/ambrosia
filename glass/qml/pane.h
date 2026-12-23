// SPDX-FileCopyrightText: 2026 Justin Lee
// SPDX-License-Identifier: MIT

#pragma once

#include <QPointer>
#include <QQuickItem>

namespace Ambrosia
{

// A pane of glass: an item that draws nothing and tells the compositor that
// what is behind it, inside its rounded outline, is to be seen through a
// material (ambrosia_glass_v1; Ambrosia's KWin effect draws it). The pane
// follows the item wherever it goes: its place in the window, what clips it,
// how far it has faded, whether it shows at all.
//
// Where the compositor has no such effect it does nothing, and whatever blur
// region the window asks for otherwise stands.
class GlassPane : public QQuickItem
{
    Q_OBJECT
    // One of the design's materials by name: thin, regular, thick, clear,
    // backdrop; regular_dark and clear_dark where the session is dark.
    Q_PROPERTY(QString material READ material WRITE setMaterial NOTIFY materialChanged)
    Q_PROPERTY(qreal radius READ radius WRITE setRadius NOTIFY radiusChanged)
    // Whether the compositor has the effect at all: a window that would be
    // see-through under its pane stays solid where this is false. Known from
    // the pane's first moment (the compositor is asked and waited for).
    Q_PROPERTY(bool available READ available NOTIFY availableChanged)
    // Whether the compositor draws a material whole where the design gives
    // it a law (version 2 of the protocol): no tint is laid over such a
    // pane then. False with an older effect still in a running compositor.
    Q_PROPERTY(bool whole READ whole NOTIFY availableChanged)

public:
    explicit GlassPane(QQuickItem *parent = nullptr);
    ~GlassPane() override;

    QString material() const;
    void setMaterial(const QString &material);
    qreal radius() const;
    void setRadius(qreal radius);
    bool available() const;
    bool whole() const;

    /// The material's number in the protocol.
    int materialNumber() const;

Q_SIGNALS:
    void materialChanged();
    void radiusChanged();
    void availableChanged();

protected:
    void itemChange(ItemChange change, const ItemChangeData &value) override;

private:
    void changed();

    QString m_material = QStringLiteral("regular");
    qreal m_radius = 0;
    QPointer<QQuickWindow> m_window;
};

} // namespace Ambrosia
