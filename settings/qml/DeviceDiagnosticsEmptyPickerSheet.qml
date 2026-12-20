// DeviceDiagnosticsEmptyPickerSheet — macOS 27.3 FBADevicePickerViewController.nib (539×400 pt)
// Add Device Diagnostics sheet showing No Devices empty state with Cancel and disabled Add.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 539
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool isDark: dark
    property bool canAdd: false
    signal cancelled()
    signal added()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 20; y: 20
        text: "Add Device Diagnostics"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.isDark ? "#fbfbfb" : "#050505"
    }

    Text {
        x: 20; y: 45
        text: "To add a device to your Devices list, make sure it is online and signed in to your Apple Account."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fbfbfb" : "#050505"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 185
        text: "No Devices"
        font.family: Theme.uiFont
        font.pixelSize: 26
        color: root.isDark ? "#dad9d9" : "#515151"
    }

    Rectangle {
        x: 377; y: 356; width: 66; height: 24; radius: 6
        color: root.isDark ? "#363636" : "#efefef"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e4e4e4" : "#303030"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 453; y: 356; width: 66; height: 24; radius: 6
        color: root.canAdd
            ? (root.isDark ? "#363636" : "#efefef")
            : (root.isDark ? "#2b2b2b" : "#f7f7f7")
        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canAdd
                ? (root.isDark ? "#e4e4e4" : "#303030")
                : (root.isDark ? "#6c6c6c" : "#c3c3c3")
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canAdd
            onClicked: root.added()
        }
    }
}
