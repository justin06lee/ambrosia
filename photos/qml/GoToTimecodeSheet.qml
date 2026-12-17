import QtQuick
import Ambrosia

// Media Go To Timecode sheet, pixel-matched to macOS 26
// QuickTime Player.app MGGoToTimeViewController.nib (246×120 pt).
Rectangle {
    id: root

    implicitWidth: 246
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string timecode: ""

    signal cancelClicked()
    signal goClicked(string tc)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"

    Text {
        x: 18; y: 20; width: 130; height: 16
        text: "Go To Timecode:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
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
                onTextEdited: root.timecode = text
                onAccepted: root.goClicked(root.timecode)
            }
        }
    }

    Rectangle {
        x: 85; y: 76; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 163; y: 76; width: 63; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Go"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.goClicked(root.timecode) }
    }
}
