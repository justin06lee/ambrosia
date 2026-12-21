// DeviceDiagnosticsEmptyPickerSheet — macOS 27.3 FBADevicePickerViewController.nib (510×400 pt)
// Add Device Diagnostics sheet showing bordered Name/Type table and No Devices empty state with Cancel and disabled Add.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 510
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool isDark: dark
    property bool canAdd: false
    signal cancelled()
    signal added()

    readonly property color bgColor: isDark ? "#1e1e1e" : "#ffffff"
    readonly property color primaryInk: isDark ? "#fbfbfb" : "#050505"
    readonly property color headerInk: isDark ? "#ffffff" : "#2c2c2c"
    readonly property color tableBorder: isDark ? "#3a3a3a" : "#e8e8e8"
    readonly property color headerRule: isDark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerSubRule: isDark ? "#323232" : "#e8e8e8"
    readonly property color colSep: isDark ? "#444444" : "#e5e5e5"
    readonly property color btnFill: isDark ? "#343434" : "#eeeeee"
    readonly property color btnInk: isDark ? "#e0e0e0" : "#242424"
    readonly property color disFill: isDark ? "#282828" : "#f6f6f6"
    readonly property color disInk: isDark ? "#686868" : "#b8b8b8"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20; y: 20
        text: "Add Device Diagnostics"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
    }

    Text {
        x: 20; y: 45; width: 470
        wrapMode: Text.WordWrap
        text: "To add a device to your Devices list, make sure it is online and signed in to your Apple Account."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.primaryInk
    }

    // Bordered table (y: 80..336, height: 256)
    Rectangle {
        x: 0; y: 80; width: parent.width; height: 256
        color: root.bgColor
        border.width: 1
        border.color: root.tableBorder

        // Column dividers
        Rectangle { x: 26; y: 7.5; width: 1; height: 15; color: root.colSep }
        Rectangle { x: 256; y: 7.5; width: 1; height: 15; color: root.colSep }

        // Column headers
        Text {
            x: 39; y: 7; height: 16
            text: "Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.headerInk
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 269; y: 7; height: 16
            text: "Type"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.headerInk
            verticalAlignment: Text.AlignVCenter
        }

        // Header bottom rule + 0.5pt sub-rule
        Rectangle { x: 1; y: 28; width: parent.width - 2; height: 1; color: root.headerRule }
        Rectangle { x: 1; y: 29; width: parent.width - 2; height: 0.5; color: root.headerSubRule }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 112
            text: "No Devices"
            font.family: Theme.uiFont
            font.pixelSize: 26
            color: root.isDark ? "#dad9d9" : "#515151"
        }
    }

    Rectangle {
        x: 348; y: 356; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 424; y: 356; width: 66; height: 24; radius: 6
        color: root.canAdd ? root.btnFill : root.disFill
        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canAdd ? root.btnInk : root.disInk
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canAdd
            onClicked: root.added()
        }
    }
}
