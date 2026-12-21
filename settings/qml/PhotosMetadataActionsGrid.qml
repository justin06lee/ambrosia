import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Photos Metadata Actions Grid — pixel-matched to IPXImageInfoDebugViewController-view-265x84 (265x90pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    signal actionTriggered(string actionId)

    width: 265
    height: 90
    implicitWidth: 265
    implicitHeight: 90
    color: dark ? "#242222" : "#ffffff"

    Repeater {
        model: [
            { id: "setTitle",       label: "Set Title",       x: 20,  y: 5  },
            { id: "touchDate",      label: "Touch Date",      x: 145, y: 5  },
            { id: "addKeyword",     label: "Add Keyword",     x: 20,  y: 35 },
            { id: "deleteKeyword",  label: "Delete Keyword",  x: 145, y: 35 },
            { id: "setDescription", label: "Set Description", x: 20,  y: 65 }
        ]

        Rectangle {
            x: modelData.x
            y: modelData.y
            width: 100
            height: 20
            radius: 5
            color: btnMa.pressed
                ? (root.dark ? "#444242" : "#dadada")
                : (root.dark ? "#353333" : "#ebebeb")

            Text {
                anchors.centerIn: parent
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.dark ? "#e0e0e0" : "#242424"
            }

            MouseArea {
                id: btnMa
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.actionTriggered(modelData.id)
            }
        }
    }
}
