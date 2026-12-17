import QtQuick
import Ambrosia

// Reminders List Sharing "Add Participant" row, pixel-matched to macOS 26
// Reminders' TTRMListSharingAddParticipantCell.nib (450×32 pt).
Rectangle {
    id: root

    implicitWidth: 450
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string labelText: "Share With..."

    signal clicked()

    readonly property color iconInk: Theme.dark ? "#a7a7a7" : "#8d8d8d"
    readonly property color labelInk: Theme.dark ? "#d9d9d9" : "#4e4e4e"

    // Plus icon (x=17, y=8.5, 13.5×13.5)
    Item {
        x: 17; y: 8.5; width: 13.5; height: 13.5
        Rectangle { anchors.centerIn: parent; width: 13; height: 1.35; radius: 0.65; color: root.iconInk }
        Rectangle { anchors.centerIn: parent; width: 1.35; height: 13; radius: 0.65; color: root.iconInk }
    }

    Text {
        x: 47; y: 8; width: root.width - 64; height: 16
        text: root.labelText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
