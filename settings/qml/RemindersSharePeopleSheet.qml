// macOS 27.3 Reminders Shared List People sheet — pixel-matched to
// Reminders_TTRMListSharingViewController_TTRMListSharingViewController-view-450x307
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 307
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string subtitle: ""
    property var participants: []

    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color subColor: dark ? "#9e9e9e" : "#6e6e6e"
    readonly property color listFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 10
        width: 410
        height: 16
        text: "People"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18
        y: 26
        width: 414
        height: 14
        text: root.subtitle
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.subColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Full-width bordered share list (0,50 450x193)
    Rectangle {
        x: 0
        y: 50
        width: 450
        height: 193
        color: root.listFill
        border.width: 1
        border.color: root.listBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.participants
            delegate: Item {
                width: parent ? parent.width : 0
                height: 36
                Text {
                    x: 14
                    y: 4
                    text: modelData.name || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.textColor
                }
                Text {
                    x: 14
                    y: 20
                    text: modelData.role || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.subColor
                }
            }
        }
    }

    // Done button (360,263 70x24, r: 6)
    Rectangle {
        x: 360
        y: 263
        width: 70
        height: 24
        radius: 6
        color: shareDoneMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: shareDoneMa
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
