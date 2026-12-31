// macOS 27.3 Print Center Printer Info Utility actions tab pane (PrinterInfo-Utility_t0i3-500x336).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 500
    implicitHeight: 336

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool openUtilityEnabled: true
    property bool cleanPrintHeadsEnabled: true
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
        anchors.left: parent.left; anchors.leftMargin: 175; width: 150; height: 24; radius: 6
        color: root.dark ? "#363636" : "#efefef"
        opacity: enabled ? 1.0 : 0.45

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
            enabled: parent.enabled
            cursorShape: parent.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.triggered()
        }
    }

    UtilityButton { objectName: "printerUtilityOpenBtn"; y: 16; label: qsTr("Open Printer Utility"); enabled: root.openUtilityEnabled; onTriggered: root.openUtilityClicked() }
    UtilityButton { objectName: "printerUtilityTestPageBtn"; y: 52; label: qsTr("Print Test Page"); onTriggered: root.printTestPageClicked() }
    UtilityButton { objectName: "printerUtilityCleanBtn"; y: 88; label: qsTr("Clean Print Heads"); enabled: root.cleanPrintHeadsEnabled; onTriggered: root.cleanPrintHeadsClicked() }
}
