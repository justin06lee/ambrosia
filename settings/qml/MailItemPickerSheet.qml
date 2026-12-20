import QtQuick
import Ambrosia

// Automator Mail item picker sheet (MailBrowser.nib, 408x195pt).
// Measured against macOS 27.3 Golden Gate Automator MailBrowser in Dark and Light modes.
Item {
    id: root
    implicitWidth: 408
    implicitHeight: 195
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var items: []
    property int selectedIndex: -1

    signal cancelRequested()
    signal addRequested(int index)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellStripe: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color wellBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrRule: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrSubRule: dark ? "#343434" : "#ffffff"
    readonly property color hdrDiv: dark ? "#414141" : "#e5e5e5"
    readonly property color hdrText: dark ? "#e5e5e5" : "#242424"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPress: dark ? "#4a4949" : "#dfdfdf"
    readonly property color btnText: dark ? "#e5e5e5" : "#242424"
    readonly property color primaryText: dark ? "#e5e5e5" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered outline table well (20, 20, 368x112)
    Rectangle {
        x: 20
        y: 20
        width: 368
        height: 112
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        Rectangle {
            x: 28
            y: 7.5
            width: 1
            height: 15
            color: root.hdrDiv
        }

        Text {
            x: 34.5
            y: 7
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.hdrText
        }

        Rectangle {
            x: 1
            y: 28
            width: 366
            height: 1
            color: root.hdrRule
        }
        Rectangle {
            x: 1
            y: 29
            width: 366
            height: 0.5
            color: root.hdrSubRule
            visible: root.dark
        }

        // Alternating 16pt stripes
        Rectangle { x: 1; y: 45; width: 366; height: 16; color: root.wellStripe }
        Rectangle { x: 1; y: 77; width: 366; height: 16; color: root.wellStripe }
        Rectangle { x: 1; y: 109; width: 366; height: 2; color: root.wellStripe }

        ListView {
            x: 1
            y: 29.5
            width: 366
            height: 81.5
            clip: true
            model: root.items
            delegate: Rectangle {
                width: ListView.view.width
                height: 16
                color: index === root.selectedIndex ? "#007aff" : "transparent"
                Text {
                    x: 33.5
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: index === root.selectedIndex ? "#ffffff" : root.primaryText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    Rectangle {
        x: 240
        y: 152
        width: 66
        height: 24
        radius: 6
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
            onClicked: root.cancelRequested()
        }
    }

    Rectangle {
        x: 318
        y: 152
        width: 70
        height: 24
        radius: 6
        color: addMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addRequested(root.selectedIndex)
        }
    }
}
