import QtQuick
import Ambrosia

// FaceTime / Messages New FaceTime recipient picker pane (CreateCallViewController, 384x367).
// Pixel-matched against macOS 27.3 FaceTime RemotePeoplePicker (CreateCallViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 384
    implicitHeight: 367
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string recipients: ""
    property var suggestedContacts: []

    signal contactPicked(string contact)

    readonly property color titleText: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryText: dark ? "#adadad" : "#5c5c5c"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    Text {
        x: 143
        y: 20.5
        width: 97
        horizontalAlignment: Text.AlignHCenter
        text: "New FaceTime"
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

    Text {
        x: 20
        y: 95.5
        width: 74
        text: "Suggested"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.secondaryText
    }

    ListView {
        x: 20
        y: 118
        width: 344
        height: 235
        clip: true
        model: root.suggestedContacts
        delegate: Item {
            width: ListView.view.width
            height: 28
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: root.titleText
            }
            MouseArea { anchors.fill: parent; onClicked: root.contactPicked(modelData) }
        }
    }
}
