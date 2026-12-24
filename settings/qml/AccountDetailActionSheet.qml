import QtQuick
import Ambrosia

// macOS 27.3 Account Detail Action Sheet — pixel-matched to ACUIAccountDetailsViewController-view-339x241 (339x241pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    signal cancelled()
    signal accepted()

    width: 339
    height: 241
    implicitWidth: 339
    implicitHeight: 241
    color: dark ? "#242222" : "#ffffff"

    Rectangle {
        x: 129
        y: 197
        width: 90
        height: 24
        radius: 6
        color: cancelArea.pressed
            ? (root.dark ? "#4a4949" : "#dfdfdf")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.dark ? "#e5e5e5" : "#262626"
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 227
        y: 197
        width: 90
        height: 24
        radius: 6
        color: okArea.pressed
            ? (root.dark ? "#4a4949" : "#dfdfdf")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.dark ? "#e5e5e5" : "#262626"
        }

        MouseArea {
            id: okArea
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
