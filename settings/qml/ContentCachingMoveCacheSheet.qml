// macOS 27.3 System Settings Content Caching Move Cache volume sheet — pixel-matched to
// Sharing.appex ContentCaching.nib (450×204 pt) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 204
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var volumes: []
    property int selectedIndex: -1

    signal cancelRequested()
    signal moveRequested(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 20
        y: 20
        width: 410
        height: 120
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#353535" : "#e5e5e5"
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.volumes
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 22
                color: root.selectedIndex === index ? Theme.accent.bg : "transparent"

                Text {
                    x: 8
                    width: parent.width - 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#fafafa" : "#060606")
                    elide: Text.ElideRight
                    renderType: Text.QtRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    Rectangle {
        x: 286
        y: 160
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed
            ? (root.dk ? "#434141" : "#dbdbdb")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelRequested()
        }
    }

    Rectangle {
        x: 364
        y: 160
        width: 66
        height: 24
        radius: 6
        color: moveMa.pressed
            ? (root.dk ? "#434141" : "#dbdbdb")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Move"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: moveMa
            anchors.fill: parent
            onClicked: root.moveRequested(root.selectedIndex)
        }
    }
}
