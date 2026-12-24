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
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 20
        y: 20
        text: qsTr("Go To Timecode:")
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 19
        y: 43
        width: 208
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.timecode
            color: root.dark ? "#fbfbfb" : "#050505"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Go")
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.goClicked(root.timecode)
        }
    }
}
