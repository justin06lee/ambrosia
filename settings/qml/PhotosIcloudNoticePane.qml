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
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 167
        y: 20
        width: 260.5
        horizontalAlignment: Text.AlignHCenter
        text: "iCloud features for Photos are only\navailable in the System Photo Library"
        lineHeightMode: Text.FixedHeight
        lineHeight: 20
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 258.5
        y: 79
        width: 92.5
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Learn More"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreRequested()
        }
    }
}
