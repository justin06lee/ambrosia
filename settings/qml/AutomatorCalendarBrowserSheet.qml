// macOS 27 Automator Calendar Items Browser sheet — pixel-matched to
// GetSpecifiedCalendarItems iCalBrowser-win-408x226 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 408
    implicitHeight: 226
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property var items: []
    property int selectedIndex: -1

    signal cancelRequested()
    signal addRequested(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Rectangle {
        id: tableFrame
        x: 20
        y: 20
        width: 368
        height: 143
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

            Text {
                x: 31.5
                y: 8.5
                text: "Name"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.dk ? "#ffffff" : "#272727"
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
            y: 29.5
            width: parent.width - 2
            height: parent.height - 30.5
            clip: true

            Repeater {
                model: 6
                delegate: Rectangle {
                    required property int index
                    x: 0
                    y: index === 0 ? 0 : 18.5 + (index - 1) * 19
                    width: tableBody.width
                    height: index === 0 ? 18.5 : 19
                    color: (root.selectedIndex === index && index < root.items.length)
                        ? Theme.accent.bg
                        : ((index % 2 === 0)
                            ? (root.dk ? "#1e1e1e" : "#ffffff")
                            : (root.dk ? "#292929" : "#f4f5f5"))

                    Text {
                        visible: index < root.items.length
                        x: 31.5
                        width: tableBody.width - 40
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.items.length ? String(root.items[index]) : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.variableAxes: ({ opsz: 11 })
                        color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                        elide: Text.ElideRight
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

    Rectangle {
        x: 261.5
        y: 183
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed
            ? (root.dk ? "#484747" : "#dfdfdf")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelRequested()
        }
    }

    Rectangle {
        x: 339.5
        y: 183
        width: 48.5
        height: 24
        radius: 6
        color: addMa.pressed
            ? (root.dk ? "#484747" : "#dfdfdf")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addRequested(root.selectedIndex)
        }
    }
}
