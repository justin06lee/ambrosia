import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 594
    implicitHeight: 123
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    signal learnMoreRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 19
        width: 256
        horizontalAlignment: Text.AlignHCenter
        text: "iCloud features for Photos are only\navailable in the System Photo Library"
        lineHeightMode: Text.FixedHeight
        lineHeight: 19
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.variableAxes: ({ opsz: 15 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 89.5
        y: 79
        width: 92.5
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Learn More"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreRequested()
        }
    }
}
