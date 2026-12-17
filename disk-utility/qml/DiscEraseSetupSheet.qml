import QtQuick
import Ambrosia

// Disc Erase Setup sheet, pixel-matched to macOS 26
// DiscRecordingUI.framework EraseSetup.nib (472×171 pt).
Rectangle {
    id: root

    implicitWidth: 472
    implicitHeight: 171
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string statusText: "Status Text - \nDo not localize"
    property int eraseMode: 0 // 0=Quickly, 1=Completely
    property bool canEject: false

    signal ejectClicked()
    signal cancelClicked()
    signal eraseClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#6a6a6a" : "#9c9c9c"
    readonly property color chkOff: Theme.dark ? "#343434" : "#dedede"
    readonly property color chkOn: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color radioDot: Theme.dark ? "#e1e1e1" : "#202020"

    Text {
        x: 97; y: 16; width: 86.5; height: 16
        text: "Erase Disc In:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 107; y: 48; width: 342; height: 28
        text: root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        lineHeight: 1.2
    }

    Text {
        x: 99; y: 94; width: 120; height: 16
        text: "Erase data on disc:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Radio 1: Quickly (222.5,94)
    Item {
        x: 222.5; y: 94; width: 80; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.eraseMode === 0 ? root.chkOn : root.chkOff
            Rectangle { visible: root.eraseMode === 0; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.radioDot }
        }
        Text { x: 22; y: 0; height: 16; text: "Quickly"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseMode = 0 }
    }

    // Radio 2: Completely (317.5,94)
    Item {
        x: 317.5; y: 94; width: 100; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.eraseMode === 1 ? root.chkOn : root.chkOff
            Rectangle { visible: root.eraseMode === 1; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.radioDot }
        }
        Text { x: 22; y: 0; height: 16; text: "Completely"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseMode = 1 }
    }

    Rectangle {
        x: 99; y: 130; width: 70; height: 24; radius: 6
        color: root.canEject ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; text: "Eject"; color: root.canEject ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { enabled: root.canEject; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.ejectClicked() }
    }
    Rectangle {
        x: 308; y: 127; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 386; y: 127; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Erase"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseClicked() }
    }
}
