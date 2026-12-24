// macOS 27.3 Print Center Printer Info Utility actions tab pane (PrinterInfo-Utility_t0i3-500x336).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 500
    implicitHeight: 336

    property bool dark: Theme.dark
    property alias isDark: root.dark
    signal openUtilityClicked()
    signal printTestPageClicked()
    signal cleanPrintHeadsClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component UtilityButton: Rectangle {
        property string label: ""
        signal triggered()
        x: 175; width: 150; height: 24; radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }

    UtilityButton { y: 16; label: "Open Printer Utility"; onTriggered: root.openUtilityClicked() }
    UtilityButton { y: 52; label: "Print Test Page"; onTriggered: root.printTestPageClicked() }
    UtilityButton { y: 88; label: "Clean Print Heads"; onTriggered: root.cleanPrintHeadsClicked() }
}
