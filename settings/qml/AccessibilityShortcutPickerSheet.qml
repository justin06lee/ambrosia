import QtQuick
import Ambrosia

// Accessibility Shortcut Picker sheet (UAShortcutPickerWindowController-win-500x367, 500x367pt).
// Measured against macOS 27.3 UniversalAccess UAShortcutPickerWindowController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 500
    implicitHeight: 367
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var shortcuts: []
    property int selectedIndex: -1

    signal cancelled()
    signal accepted(int index)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#454444" : "#dcdcdc"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Select a Shortcut to run:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    ListView {
        x: 20
        y: 44
        width: 460
        height: 259
        clip: true
        model: root.shortcuts
        delegate: Rectangle {
            width: ListView.view.width
            height: 28
            radius: 5
            color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
            Text {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: index === root.selectedIndex ? "#ffffff" : root.primaryText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.selectedIndex = index
            }
        }
    }

    Rectangle {
        x: 336
        y: 323
        width: 66
        height: 24
        radius: 7
        color: cancelMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 414
        y: 323
        width: 66
        height: 24
        radius: 7
        color: okMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted(root.selectedIndex)
        }
    }
}
