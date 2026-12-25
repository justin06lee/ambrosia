// macOS 27.3 Korean Input Method Hangul/Hanja dictionary manager — pixel-matched to
// DictionaryMain-win-419x278 (KoreanIM.app) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 419
    implicitHeight: 278
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var entries: []
    property int selectedIndex: -1
    property string searchQuery: ""

    signal addRequested()
    signal removeRequested(int index)
    signal searchChanged(string query)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    // Main bordered zebra table
    Rectangle {
        id: tableFrame
        x: 20
        y: 20
        width: 379
        height: 198
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"
        clip: true

        // Column header bar
        Item {
            id: headerBar
            x: 1
            y: 1
            width: parent.width - 2
            height: 27
            z: 2

            Text {
                x: 11.5
                y: 8.5
                text: "Hangul"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#ffffff" : "#2c2c2c"
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 184
                y: 6
                width: 1
                height: 16
                color: root.dark ? "#424242" : "#e5e5e5"
            }

            Text {
                x: 191.5
                y: 8.5
                text: "Hanja"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#ffffff" : "#2c2c2c"
                renderType: Text.NativeRendering
            }
        }

        // Header bottom rules (z: 2 so zebra rows don't paint over the 0.5pt sub-rule)
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            z: 2
            color: root.dark ? "#383838" : "#e5e5e5"
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            z: 2
            color: root.dark ? "#2e2e2e" : "#e5e5e5"
        }

        // Zebra body
        Item {
            id: tableBody
            x: 1
            y: 29.5
            width: parent.width - 2
            height: parent.height - 30.5
            clip: true

            Repeater {
                model: 10
                delegate: Rectangle {
                    required property int index
                    x: 0
                    y: index === 0 ? 0 : 17.5 + (index - 1) * 18
                    width: tableBody.width
                    height: index === 0 ? 17.5 : 18
                    color: (root.selectedIndex === index && index < root.entries.length)
                        ? Theme.accent.bg
                        : ((index % 2 === 0)
                            ? (root.dark ? "#1e1e1e" : "#ffffff")
                            : (root.dark ? "#292929" : "#f4f5f5"))

                    Row {
                        visible: index < root.entries.length
                        anchors.fill: parent
                        anchors.leftMargin: 10.5
                        spacing: 0

                        Text {
                            width: 180
                            anchors.verticalCenter: parent.verticalCenter
                            text: index < root.entries.length ? (root.entries[index].hangul || "") : ""
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            font.variableAxes: ({ opsz: 12 })
                            color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                            elide: Text.ElideRight
                            renderType: Text.NativeRendering
                        }
                        Text {
                            width: tableBody.width - 196
                            anchors.verticalCenter: parent.verticalCenter
                            text: index < root.entries.length ? (root.entries[index].hanja || "") : ""
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            font.variableAxes: ({ opsz: 12 })
                            color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                            elide: Text.ElideRight
                            renderType: Text.NativeRendering
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (index < root.entries.length)
                                root.selectedIndex = index
                        }
                    }
                }
            }
        }
    }

    // Add button
    Rectangle {
        id: addBtn
        x: 20
        y: 234
        width: 48.5
        height: 24
        radius: 6
        color: addMa.pressed
            ? (root.dark ? "#404040" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addRequested()
        }
    }

    // Remove button
    Rectangle {
        id: removeBtn
        x: 80.5
        y: 234
        width: 72.5
        height: 24
        radius: 6
        color: removeMa.pressed
            ? (root.dark ? "#404040" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Remove"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: removeMa
            anchors.fill: parent
            onClicked: root.removeRequested(root.selectedIndex)
        }
    }

    // Search capsule
    Rectangle {
        id: searchCapsule
        x: 245
        y: 233
        width: 155
        height: 26
        radius: 13
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Canvas {
            id: searchIcon
            x: 7.5
            y: 5.5
            width: 15
            height: 15
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#a6a5a5" : "#828282"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(6.5, 6.5, 4.3, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(9.8, 9.8)
                ctx.lineTo(13.2, 13.2)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { searchIcon.requestPaint() }
            }
        }

        Text {
            visible: searchInput.text.length === 0
            x: 25.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#a6a5a5" : "#828282"
            renderType: Text.NativeRendering
        }

        TextInput {
            id: searchInput
            x: 25.5
            width: parent.width - 34
            anchors.verticalCenter: parent.verticalCenter
            text: root.searchQuery
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.searchQuery = text
                root.searchChanged(text)
            }
        }
    }
}
