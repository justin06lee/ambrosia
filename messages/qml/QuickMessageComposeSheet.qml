import QtQuick
import Ambrosia

// Messages Quick Compose sheet (CreateMessagesViewController, 384x220).
// Pixel-matched against macOS 27.3 FaceTime RemotePeoplePicker (CreateMessagesViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 384
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string recipients: ""
    property string body: ""

    signal cancelled()
    signal sendRequested(string recipients, string body)

    readonly property color titleText: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryText: dark ? "#dadada" : "#515151"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color boxBorder: dark ? "#403f3f" : "#ebebeb"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 175.5
        y: 23.5
        width: 69
        text: "Messages"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.titleText
    }

    Text {
        x: 20
        y: 60.5
        width: 22.5
        text: "To:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.secondaryText
    }

    TextInput {
        x: 46.5
        y: 60.5
        width: 319.5
        height: 16
        text: root.recipients
        onTextEdited: root.recipients = text
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: TextInput.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            renderType: TextInput.NativeRendering
            color: root.titleText
            clip: true
        }
    }

    Rectangle {
        x: 231
        y: 176
        width: 66
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 309
        y: 176
        width: 55
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -1
            anchors.verticalCenterOffset: 0.5
            text: "Send"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.sendRequested(root.recipients, root.body) }
    }
}
