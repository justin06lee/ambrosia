import QtQuick
import Ambrosia

// macOS 27.3 QuickTime Player — Go To Timecode sheet (MGGoToTimeViewController.nib, 246x120)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string timecode: ""

    signal canceled()
    signal goClicked(string timecode)

    implicitWidth: 246
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 20
        y: 20
        text: qsTr("Go To Timecode:")
        color: root.dark ? "#e5e5e5" : "#262626"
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
        color: root.dark ? "#1a1a1a" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.timecode
            color: root.dark ? "#e5e5e5" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
            onTextEdited: root.timecode = text
            onAccepted: root.goClicked(root.timecode)
        }
    }

    // Cancel button (85, 76, 66x24, r=6)
    Rectangle {
        x: 85
        y: 76
        width: 66
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.dark ? "#e5e5e5" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // Go button (163, 76, 63x24, r=6)
    Rectangle {
        x: 163
        y: 76
        width: 63
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Go")
            color: root.dark ? "#e5e5e5" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.goClicked(root.timecode)
        }
    }
}
