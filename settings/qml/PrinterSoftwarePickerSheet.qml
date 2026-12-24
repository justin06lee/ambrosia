import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 430
    implicitHeight: 337
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string filterText: ""
    property var drivers: []
    property int selectedIndex: -1
    signal canceled()
    signal accepted(int index)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderInk: dark ? "#9e9e9e" : "#969696"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: searchIcon.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Filter pill search field (x: 210.5, y: 19, w: 200, h: 22, r: 11)
    Rectangle {
        x: 210.5
        y: 19
        width: 200
        height: 22
        radius: 11
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchIcon
            x: 6
            y: 5
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.placeholderInk
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(4.8, 4.8, 3.6, 0, Math.PI * 2, false)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(7.6, 7.6)
                ctx.lineTo(10.6, 10.6)
                ctx.stroke()
            }
        }

        Text {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: "Filter"
            visible: root.filterText.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.placeholderInk
            renderType: Text.NativeRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.filterText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.labelInk
            clip: true
            selectByMouse: true
            renderType: Text.NativeRendering
            onTextEdited: root.filterText = text
        }
    }

    // Zebra-striped driver table (x: 20, y: 48, w: 390, h: 225)
    Rectangle {
        x: 20
        y: 48
        width: 390
        height: 225
        color: root.rowEven
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            clip: true

            Repeater {
                model: 12
                Rectangle {
                    x: 0
                    y: index * 19
                    width: parent.width
                    height: 19
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd

                    Text {
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.drivers.length ? root.drivers[index] : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.variableAxes: ({ opsz: 12 })
                        color: root.labelInk
                        elide: Text.ElideRight
                        width: parent.width - 16
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: index < root.drivers.length
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    Rectangle {
        x: 260
        y: 293
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.btnInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.canceled()
        }
    }

    Rectangle {
        x: 338
        y: 293
        width: 72
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.btnInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.selectedIndex)
        }
    }
}
