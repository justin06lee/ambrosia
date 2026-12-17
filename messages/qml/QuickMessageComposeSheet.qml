import QtQuick
import Ambrosia

// Messages Quick Compose sheet (CreateMessagesViewController, 384x220).
// Pixel-matched against macOS 26 FaceTime RemotePeoplePicker (CreateMessagesViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 384
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string recipients: ""
    property string body: ""

    signal cancelled()
    signal sendRequested(string recipients, string body)

    readonly property color titleText: dark ? "#ffffff" : "#000000"
    readonly property color secondaryText: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color boxBorder: dark ? "#343434" : "#dedede"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 173.5
        y: 23
        width: 69
        text: "Messages"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.titleText
    }

    Text {
        x: 18
        y: 60
        width: 22.5
        text: "To:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryText
    }

    TextInput {
        x: 44.5
        y: 60
        width: 321.5
        height: 16
        text: root.recipients
        onTextEdited: root.recipients = text
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.titleText
        clip: true
    }

    Rectangle {
        x: 0
        y: 85.5
        width: 384
        height: 1
        color: root.sepColor
    }

    // Rounded composer box (20, 107, 344x49, radius 12) with inner horizontal rule at y=117.5
    Rectangle {
        x: 20
        y: 107
        width: 344
        height: 49
        radius: 12
        color: "transparent"
        border.width: 1
        border.color: root.boxBorder

        Rectangle {
            x: 1
            y: 10.5
            width: 342
            height: 1
            color: root.sepColor
        }

        TextInput {
            x: 9
            y: 22
            width: 326
            height: 18
            text: root.body
            onTextEdited: root.body = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.titleText
            clip: true
        }
    }

    Rectangle {
        x: 231
        y: 176
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 309
        y: 176
        width: 55
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Send"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.sendRequested(root.recipients, root.body) }
    }
}
