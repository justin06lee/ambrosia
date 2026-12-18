// macOS 26 System Authorization Unlock sheet (AuthorizationSheetView-view-480x272).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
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
            ? (root.dark ? "#424242" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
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
        color: unlockMa.pressed
            ? (root.dark ? "#424242" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Unlock"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: unlockMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.unlockClicked()
        }
    }
}
