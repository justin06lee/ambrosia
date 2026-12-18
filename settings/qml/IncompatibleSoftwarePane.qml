// IncompatibleSoftwarePane.qml — Setup Assistant incompatible software list and support note pane
// Nib: Setup Assistant.app/IncompatibleSoftwareController-view-726x388 (726x388)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 726
    implicitHeight: 388
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var items: []

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color labelText: dark ? "#fafafa" : "#060606"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Rectangle {
        x: 143; y: 0; width: 440; height: 315
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
    }

    Text {
        x: 141; y: 341; width: 444
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: "For more information about incompatible software, please visit this Apple support page: www.apple.com/compatibility "
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }
}
