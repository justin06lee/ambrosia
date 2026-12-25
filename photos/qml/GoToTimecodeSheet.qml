import QtQuick
import Ambrosia

// Media Go To Timecode sheet, pixel-matched to macOS 27.3
// QuickTime Player.app MGGoToTimeViewController.nib (246×120 pt).
Rectangle {
    id: root

    implicitWidth: 246
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string timecode: ""

    signal cancelClicked()
    signal goClicked(string tc)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 20; y: 20.5; width: 130; height: 16
        text: "Go To Timecode:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 19; y: 43; width: 208; height: 26; radius: 7; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 206; height: 24; radius: 6; color: root.fieldBg
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                text: root.timecode; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                onTextEdited: root.timecode = text
                onAccepted: root.goClicked(root.timecode)
            }
        }
    }

    Rectangle {
        x: 85; y: 76; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 163; y: 76; width: 63; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Go"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.goClicked(root.timecode) }
    }
}
