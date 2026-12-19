import QtQuick
import Ambrosia

// macOS 26 QuickTime Player — Go To Timecode sheet (MGGoToTimeViewController-view-246x120, 246×120)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property string timecode: ""

    signal canceled()
    signal goClicked(string timecode)

    implicitWidth: 246
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 20
        y: 20
        text: qsTr("Go To Timecode:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 19
        y: 43
        width: 208
        height: 26
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.timecode
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
            onTextEdited: root.timecode = text
            onAccepted: root.goClicked(root.timecode)
        }
    }

    // Cancel button (85, 76, 66×24, r=6)
    Rectangle {
        x: 85
        y: 76
        width: 66
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // Go button (163, 76, 63×24, r=6)
    Rectangle {
        x: 163
        y: 76
        width: 63
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Go")
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.goClicked(root.timecode)
        }
    }
}
