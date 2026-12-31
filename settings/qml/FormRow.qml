import QtQuick
import Ambrosia
import Settings

// A row of a box: its label (and a line of description under it) on the
// left, its control or value on the right, 10 in from either side. 36 tall
// for text or a switch, 40 for a 24 point control, more for more.
Item {
    id: row

    property string label
    property string description
    // A value shown on the right, in secondary text, when there's no control.
    property string value
    property string icon
    property string iconTint: "gray"
    property bool muted: false
    // Set, the row is laid from the top as System Settings lays its rows of
    // sliders and pop-ups: the label 10 down, the control's first line (this
    // tall) centred on it, and 10 under the control.
    property real firstLine: 0
    property real contentOffset: 0
    property int descriptionSize: 0
    property real descriptionGap: 2
    default property alias control: slot.data

    readonly property bool fromTop: firstLine > 0
    width: parent ? parent.width : Look.boxWidth
    implicitHeight: fromTop
        ? Math.max(Look.textRow, labels.implicitHeight + 2 * Look.boxPadding, slot.y + slot.height + Look.boxPadding)
        : Math.max(icon !== "" ? Look.navRow : Look.textRow, labels.implicitHeight + 2 * Look.boxPadding, slot.height + 13.5)

    PaneIcon {
        visible: row.icon !== ""
        anchors.left: parent.left
        anchors.leftMargin: Look.navIconX
        anchors.verticalCenter: parent.verticalCenter
        glyph: row.icon
        tint: row.iconTint
    }
    Column {
        id: labels
        anchors.left: parent.left
        anchors.leftMargin: row.icon !== "" ? Look.navLabelX : Look.boxPadding
        anchors.right: row.value !== "" ? (slot.width > 0 ? (slot.width > valueLabel.width ? slot.left : valueLabel.left) : valueLabel.left) : slot.left
        anchors.rightMargin: 12
        y: (row.fromTop ? Look.boxPadding : (row.height - height) / 2) + row.contentOffset
        spacing: row.description !== "" ? row.descriptionGap : 0
        Label {
            id: title
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            text: row.label
            style: row.muted ? Theme.text.caption : Theme.text.body
            color: row.muted ? Theme.color.label.secondary : Theme.color.label.primary
            wrapMode: row.muted ? Text.WordWrap : Text.NoWrap
            elide: row.muted ? Text.ElideNone : Text.ElideRight
        }
        Label {
            width: row.fromTop && row.value !== "" ? (row.width - (row.icon !== "" ? Look.navLabelX : Look.boxPadding) - Look.boxPadding - 44) : parent.width
            horizontalAlignment: Text.AlignLeft
            visible: row.description !== ""
            text: row.description
            style: Theme.text.caption
            font.pixelSize: row.descriptionSize > 0 ? row.descriptionSize : Theme.text.caption.size
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: row.descriptionSize > 0 ? row.descriptionSize + 3 : 14
            color: Theme.color.label.secondary
        }
    }
    Item {
        id: slot
        anchors.right: parent.right
        anchors.rightMargin: Look.boxPadding
        y: (row.fromTop ? Look.boxPadding + (title.height - row.firstLine) / 2 : (row.height - height) / 2) + row.contentOffset
        width: childrenRect.width
        height: childrenRect.height
    }
    Label {
        id: valueLabel
        visible: row.value !== ""
        anchors.right: parent.right
        anchors.rightMargin: Look.boxPadding
        y: (row.fromTop ? Look.boxPadding : (row.height - height) / 2) + row.contentOffset
        text: row.value
        color: Theme.color.label.secondary
    }
}
