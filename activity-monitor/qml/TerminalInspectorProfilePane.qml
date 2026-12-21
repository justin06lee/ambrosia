import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Inspector -> Profile tab
// (TTInspector.nib -> Profile tab, 279x505).
Item {
    id: root
    implicitWidth: 279
    implicitHeight: 505

    property bool dark: Theme.dark

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color wellBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 17; y: 6; width: 245; height: 482
        color: root.wellBg
        border.width: 1
        border.color: root.tableBorder
    }
}
