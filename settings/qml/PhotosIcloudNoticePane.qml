import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 594
    implicitHeight: 123
    clip: true

    property bool dk: Theme.dark

    signal learnMoreRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 21
        width: 257
        horizontalAlignment: Text.AlignHCenter
        text: "iCloud features for Photos are only\navailable in the System Photo Library"
        lineHeightMode: Text.FixedHeight
        lineHeight: 20
        font.family: Theme.uiFont
        font.pixelSize: 14
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 89.5
        y: 79
        width: 92.5
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Learn More"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreRequested()
        }
    }
}
