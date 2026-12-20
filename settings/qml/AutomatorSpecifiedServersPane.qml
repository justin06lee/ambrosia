// macOS 27.3 Golden Gate Automator Get Specified Servers list pane — pixel-matched to
// GetSpecifiedServers main-view-412x123 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 412
    implicitHeight: 123
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var servers: []
    property int selectedIndex: -1

    signal addRequested()
    signal removeRequested(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Rectangle {
        id: tableFrame
        x: 10
        y: 10
        width: 392
        height: 76
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e9e9e9"
        clip: true

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27
            z: 2

            Rectangle {
                x: 25
                y: 6
                width: 1
                height: 16
                color: root.dk ? "#454545" : "#e5e5e5"
            }

            Rectangle {
                x: 376
                y: 6
                width: 1
                height: 16
                color: root.dk ? "#454545" : "#e5e5e5"
            }

            Rectangle {
                x: 389
                y: 6
                width: 1
                height: 16
                color: root.dk ? "#454545" : "#e9e9e9"
            }

            Text {
                x: 31.5
                y: 8.5
                text: "Name"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#e5e5e5" : "#262626"
                renderType: Text.QtRendering
            }
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            z: 2
            color: root.dk ? "#3d3d3d" : "#e5e5e5"
        }

        Item {
            id: tableBody
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true

            Repeater {
                model: 3
                delegate: Rectangle {
                    required property int index
                    x: 0
                    y: index * 18
                    width: 377
                    height: 18
                    color: (root.selectedIndex === index && index < root.servers.length)
                        ? Theme.accent
                        : ((index % 2 === 0)
                            ? (root.dk ? "#1e1e1e" : "#ffffff")
                            : (root.dk ? "#2c2c2c" : "#f4f5f5"))

                    Text {
                        visible: index < root.servers.length
                        x: 31.5
                        width: tableBody.width - 38
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.servers.length ? String(root.servers[index]) : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                        elide: Text.ElideRight
                        renderType: Text.QtRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (index < root.servers.length)
                                root.selectedIndex = index
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        x: 10
        y: 94
        width: 50
        height: 20
        radius: 5
        color: addMa.pressed
            ? (root.dk ? "#474646" : "#e2e2e2")
            : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Add..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addRequested()
        }
    }

    Rectangle {
        x: 68
        y: 94
        width: 62
        height: 20
        radius: 5
        color: remMa.pressed
            ? (root.dk ? "#474646" : "#e2e2e2")
            : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Remove"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: remMa
            anchors.fill: parent
            onClicked: root.removeRequested(root.selectedIndex)
        }
    }
}
