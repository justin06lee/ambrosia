// macOS 27 Automator compact specified items list pane — pixel-matched to
// main-view-412x123 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 412
    implicitHeight: 123
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property var items: []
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
        height: 75
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#353535" : "#e5e5e5"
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
                color: root.dk ? "#424242" : "#e5e5e5"
            }

            Rectangle {
                x: 376
                y: 6
                width: 1
                height: 16
                color: root.dk ? "#424242" : "#e5e5e5"
            }

            Text {
                x: 31.5
                y: 8.5
                text: "Name"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#ffffff" : "#272727"
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
            }
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            z: 2
            color: root.dk ? "#383838" : "#e5e5e5"
        }

        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            z: 2
            color: root.dk ? "#2e2e2e" : "#e5e5e5"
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
                    y: index === 0 ? 0 : 18 + (index - 1) * 18
                    width: tableBody.width - 13
                    height: 18
                    color: (root.selectedIndex === index && index < root.items.length)
                        ? Theme.accent.bg
                        : ((index % 2 === 0)
                            ? (root.dk ? "#1e1e1e" : "#ffffff")
                            : (root.dk ? "#292929" : "#f4f5f5"))

                    Text {
                        visible: index < root.items.length
                        x: 31.5
                        width: parent.width - 36
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.items.length ? String(root.items[index]) : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                        elide: Text.ElideRight
                        font.variableAxes: ({ "opsz": 11 })
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (index < root.items.length)
                                root.selectedIndex = index
                        }
                    }
                }
            }
        }
    }

    // Add... small button (h=20 r=5)
    Rectangle {
        x: 10
        y: 93
        width: 50
        height: 20
        radius: 5
        color: addMa.pressed
            ? (root.dk ? "#484747" : "#dfdfdf")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Add..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addRequested()
        }
    }

    // Remove small button (h=20 r=5)
    Rectangle {
        x: 68
        y: 93
        width: 62
        height: 20
        radius: 5
        color: remMa.pressed
            ? (root.dk ? "#484747" : "#dfdfdf")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Remove"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: remMa
            anchors.fill: parent
            onClicked: root.removeRequested(root.selectedIndex)
        }
    }
}
