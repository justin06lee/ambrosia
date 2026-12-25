import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 486
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string query: ""
    property var items: [] // [{name, kind}]
    property int selectedIndex: -1

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#ffffff" : "#272727"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderInk: dark ? "#9e9e9e" : "#777777"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerRule1: dark ? "#383838" : "#e5e5e5"
    readonly property color headerRule2: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color headerVDiv: dark ? "#424242" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"

    onDarkChanged: searchIcon.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Search capsule (x: 23.5, y: 19, w: 439, h: 26, r: 13)
    Rectangle {
        x: 23.5
        y: 19
        width: 439
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchIcon
            x: 8
            y: 6.5
            width: 13
            height: 13
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.placeholderInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.2, 5.2, 4.0, 0, Math.PI * 2, false)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.3, 8.3)
                ctx.lineTo(11.6, 11.6)
                ctx.stroke()
            }
        }

        Text {
            x: 25
            anchors.verticalCenter: parent.verticalCenter
            text: "Search"
            visible: root.query.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.placeholderInk
            renderType: Text.NativeRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 25
            anchors.rightMargin: 12
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            clip: true
            selectByMouse: true
            renderType: Text.NativeRendering
            onTextEdited: root.query = text
        }
    }

    // Name | Kind zebra table (x: 24, y: 52, w: 438, h: 320)
    Rectangle {
        x: 24
        y: 52
        width: 438
        height: 320
        color: root.rowEven
        border.width: 1
        border.color: root.tableBorder

        // Column header (y: 1..28 inside border)
        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            Text {
                x: 10.5
                y: 8
                text: "Name"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.labelInk
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 300
                y: 6
                width: 1
                height: 15
                color: root.headerVDiv
            }

            Text {
                x: 306.5
                y: 8
                text: "Kind"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.labelInk
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 407
                y: 6
                width: 1
                height: 15
                color: root.headerVDiv
            }
        }

        // Header bottom rule
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            z: 2
            color: root.headerRule1
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            z: 2
            color: root.headerRule2
        }

        // Zebra rows (y: 29..319, h: 16 each)
        Item {
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true

            Repeater {
                model: 19
                Rectangle {
                    x: 0
                    y: index * 16
                    width: parent.width
                    height: 16
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd

                    Text {
                        x: 10.5
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.items.length ? root.items[index].name : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.variableAxes: ({ opsz: 11 })
                        color: root.labelInk
                        elide: Text.ElideRight
                        width: 285
                        renderType: Text.NativeRendering
                    }

                    Text {
                        x: 306.5
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.items.length ? root.items[index].kind : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.variableAxes: ({ opsz: 11 })
                        color: root.labelInk
                        elide: Text.ElideRight
                        width: 100
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: index < root.items.length
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }
}
