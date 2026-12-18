// DeviceDiagnosticsEmptyPickerSheet — macOS 26 FBADevicePickerViewController-view-510x400
// Add Device Diagnostics sheet showing No Devices empty state with Cancel and disabled Add.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 539
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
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
        color: root.isDark ? "#fafafa" : "#060606"
    }

    Text {
        x: 20; y: 45
        text: "To add a device to your Devices list, make sure it is online and signed in to your Apple Account."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 185
        text: "No Devices"
        font.family: Theme.uiFont
        font.pixelSize: 26
        color: root.isDark ? "#d1d1d1" : "#404040"
    }

    Rectangle {
        x: 377; y: 356; width: 66; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 453; y: 356; width: 66; height: 24; radius: 6
        color: root.canAdd
            ? (root.isDark ? "#303030" : "#ebebeb")
            : (root.isDark ? "#262626" : "#f5f5f5")
        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canAdd
                ? (root.isDark ? "#dfdfdf" : "#232323")
                : (root.isDark ? "#5c5c5c" : "#b6b6b6")
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canAdd
            onClicked: root.added()
        }
    }
}
