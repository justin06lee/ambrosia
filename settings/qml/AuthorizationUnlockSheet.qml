// macOS 27 System Authorization Unlock sheet (AuthorizationSheetView-view-480x272).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    default property alias content: promptSlot.data
    signal cancelClicked()
    signal unlockClicked()

    Item {
        id: promptSlot
        x: 20
        y: 20
        width: 440
        height: 196
    }

    // Cancel push button: x=315..381.5 (w=66.5), y=228..252 (h=24), r=6
    Rectangle {
        id: cancelBtn
        x: 315
        y: 228
        width: 66.5
        height: 24
        radius: 6
        color: cancelMa.pressed
            ? (root.dark ? "#464545" : "#dfdfdf")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.dark ? "#e5e5e5" : "#262626"
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Unlock push button: x=393.5..460 (w=66.5), y=228..252 (h=24), r=6
    Rectangle {
        id: unlockBtn
        x: 393.5
        y: 228
        width: 66.5
        height: 24
        radius: 6
        color: root.activeControls
            ? (unlockMa.pressed ? "#0066dc" : "#017aff")
            : (unlockMa.pressed ? (root.dark ? "#464545" : "#dfdfdf") : (root.dark ? "#3b3a3a" : "#efefef"))

        Text {
            anchors.centerIn: parent
            text: "Unlock"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.activeControls ? "#ffffff" : (root.dark ? "#e5e5e5" : "#262626")
        }

        MouseArea {
            id: unlockMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.unlockClicked()
        }
    }
}
