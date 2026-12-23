// macOS 27.3 Golden Gate StandardAdditions Choose URL dialog — pixel-matched to
// ChooseURL-win-422x261 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 422
    implicitHeight: 261
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string serverAddress: ""
    property var servers: []
    property int selectedIndex: -1

    signal cancelled()
    signal accepted(string address)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 20
        text: "Server Address:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Server address text field
    Rectangle {
        x: 19
        y: 41
        width: 384
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.serverAddress
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.serverAddress = text
            onAccepted: root.accepted(root.serverAddress)
        }
    }

    // Discovered servers list well
    Rectangle {
        x: 20
        y: 72
        width: 382
        height: 129
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#353535" : "#e5e5e5"
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            model: root.servers
            delegate: Rectangle {
                required property int index
                required property string modelData
                width: ListView.view.width
                height: 22
                color: root.selectedIndex === index ? Theme.accent.bg : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                    renderType: Text.QtRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.serverAddress = modelData
                    }
                    onDoubleClicked: root.accepted(modelData)
                }
            }
        }
    }

    Rectangle {
        x: 222
        y: 219.5
        width: 84
        height: 24
        radius: 6
        color: canMa.pressed ? (root.dk ? "#434141" : "#dbdbdb") : (root.dk ? "#353333" : "#ebebeb")
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }
        MouseArea { id: canMa; anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 318
        y: 219.5
        width: 84
        height: 24
        radius: 6
        color: okMa.pressed ? (root.dk ? "#434141" : "#dbdbdb") : (root.dk ? "#353333" : "#ebebeb")
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }
        MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.serverAddress) }
    }
}
