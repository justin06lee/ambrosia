import QtQuick
import Ambrosia

// Reminders List Sharing "Add Participant" row, pixel-matched to macOS 27.3
// Reminders' TTRMListSharingAddParticipantCell.nib (450×32 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 450
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string labelText: "Share With…"

    signal clicked()

    readonly property color iconInk: dark ? "#a8a8a8" : "#919191"
    readonly property color labelInk: dark ? "#dadada" : "#515151"

    // Plus icon (x=17..30, y=8.5..21.5, 13×13 pt)
    Item {
        x: 17; y: 8.5; width: 13; height: 13
        Rectangle { anchors.centerIn: parent; width: 13; height: 1.35; radius: 0.65; color: root.iconInk }
        Rectangle { anchors.centerIn: parent; width: 1.35; height: 13; radius: 0.65; color: root.iconInk }
    }

    Text {
        x: 47; y: 8; width: root.width - 64; height: 16
        text: root.labelText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
