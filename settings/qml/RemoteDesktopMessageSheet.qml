import QtQuick
import Ambrosia

// Remote Desktop Received Message sheet (Remote Desktop Message UIAgent, 401x221).
// Pixel-matched against macOS 27.3 Remote Desktop Message.app (UIAgent.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 401
    implicitHeight: 221
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string senderName: ""
    property string receivedTime: ""
    property string messageText: ""

    signal accepted()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 17
        y: 20
        width: 68
        horizontalAlignment: Text.AlignRight
        text: "From:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Text {
        x: 87
        y: 20
        width: 296
        text: root.senderName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        elide: Text.ElideRight
    }

    Text {
        x: 17
        y: 45
        width: 68
        horizontalAlignment: Text.AlignRight
        text: "Received:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Text {
        x: 87
        y: 45
        width: 296
        text: root.receivedTime
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        elide: Text.ElideRight
    }

    Text {
        x: 17
        y: 74
        width: 68
        horizontalAlignment: Text.AlignRight
        text: "Message:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 90
        y: 74
        width: 291
        height: 83
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        Flickable {
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            contentHeight: msgLabel.implicitHeight
            Text {
                id: msgLabel
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.messageText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelText
            }
        }
    }

    Rectangle {
        x: 298
        y: 177
        width: 83
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
