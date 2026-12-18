// StartupDiskUserPickerSheet.qml — macOS 26 Startup Disk volume user authorization sheet
// Nib: StartupDisk.appex/SDUserPickerView-win-500x300 (500x300)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 500
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var usersModel: []
    property int selectedIndex: -1
    signal cancelClicked()
    signal continueClicked(int index)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color btnDisFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color btnDisInk: Theme.dark ? "#5c5c5c" : "#afafaf"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"

    Text {
        x: 20; y: 20; width: 460; height: 16
        text: "Authorize user on this volume:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 44; width: 460; height: 192
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1

        ListView {
            anchors.fill: parent; anchors.margins: 1
            clip: true
            model: root.usersModel
            delegate: Rectangle {
                width: ListView.view.width; height: 28
                color: index === root.selectedIndex ? (Theme.dark ? "#2c5aa0" : "#0063e1") : "transparent"
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.labelInk
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }

    Rectangle {
        x: 323.5; y: 256; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 401.5; y: 256; width: 78.5; height: 24; radius: 6
        color: root.selectedIndex >= 0 ? root.btnFill : root.btnDisFill
        Text {
            anchors.centerIn: parent; text: "Continue"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.selectedIndex >= 0 ? root.btnInk : root.btnDisInk
        }
        MouseArea {
            anchors.fill: parent; enabled: root.selectedIndex >= 0
            onClicked: root.continueClicked(root.selectedIndex)
        }
    }
}
