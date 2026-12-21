// macOS 27.3 Expansion Slot Utility PCI Express lane performance notice sheet (ESUWindow-win-360x252).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 360
    implicitHeight: 252
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string paragraph1: "The Expansion Slot Utility has launched because the system has detected that the installed PCI Express cards have changed and at least one of the cards may not be running at maximum performance."
    property string paragraph2: "This system has configurable PCI Express lanes to allow performance tuning for different PCI Express card configurations."
    property string paragraph3: "Note: Typically graphics cards request x16 PCI Express lanes. However they may also run at near maximum speed when using x8 PCI Express lanes."
    signal acknowledged()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20; y: 21.5; width: 323
        wrapMode: Text.WordWrap
        text: root.paragraph1 + "\n\n" + root.paragraph2 + "\n\n" + root.paragraph3
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 1.06
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 297.5; y: 208; width: 42.5; height: 24; radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.acknowledged()
        }
    }
}
