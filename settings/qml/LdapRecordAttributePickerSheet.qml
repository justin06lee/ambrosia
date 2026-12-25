import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 353
    implicitHeight: 422
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property int typeMode: 0 // 0 = Record Types, 1 = Attribute Types
    property bool showAll: false
    property string searchText: ""
    property var items: []
    property int selectedIndex: -1
    signal canceled()
    signal accepted(int index)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color placeholderInk: dark ? "#a6a5a5" : "#828282"
    readonly property color radioOff: dark ? "#343434" : "#dedede"
    readonly property color radioOn: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Radio 0: Record Types
    Item {
        x: 20; y: 20; width: 120; height: 16
        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.typeMode === 0 ? root.radioOn : root.radioOff
            Rectangle {
                visible: root.typeMode === 0
                anchors.centerIn: parent
                width: 4.5; height: 4.5; radius: 2.25
                color: root.radioDot
            }
        }
        Text {
            x: 23; y: 0; height: 16
            verticalAlignment: Text.AlignVCenter
            text: "Record Types"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.typeMode = 0
        }
    }

    // Radio 1: Attribute Types
    Item {
        x: 20; y: 38; width: 125; height: 16
        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.typeMode === 1 ? root.radioOn : root.radioOff
            Rectangle {
                visible: root.typeMode === 1
                anchors.centerIn: parent
                width: 4.5; height: 4.5; radius: 2.25
                color: root.radioDot
            }
        }
        Text {
            x: 22; y: 0; height: 16
            verticalAlignment: Text.AlignVCenter
            text: "Attribute Types"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.typeMode = 1
        }
    }

    // Checkbox: Show all
    Item {
        x: 155; y: 37; width: 90; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.showAll ? root.radioOn : root.radioOff
            Canvas {
                id: showAllTick
                anchors.fill: parent
                visible: root.showAll
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.radioDot
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.3)
                    ctx.lineTo(6.9, 11.1)
                    ctx.lineTo(11.9, 5.0)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            verticalAlignment: Text.AlignVCenter
            text: "Show all"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.showAll = !root.showAll
                showAllTick.requestPaint()
            }
        }
    }

    // Pill search field (19, 59, 315x26, radius 13)
    Rectangle {
        x: 19
        y: 59
        width: 315
        height: 26
        radius: 13
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchIcon
            x: 7
            y: 5
            width: 16
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.placeholderInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(6.8, 6.8, 4.4, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(10.0, 10.0)
                ctx.lineTo(13.3, 13.3)
                ctx.stroke()
            }
        }

        Text {
            x: 25
            anchors.verticalCenter: parent.verticalCenter
            visible: searchInput.text.length === 0
            text: "Search"
            color: root.placeholderInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        TextInput {
            id: searchInput
            x: 25
            y: 4
            width: 280
            height: 18
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.searchText = text
        }
    }

    // List box (20, 92, 313x230)
    Rectangle {
        x: 20
        y: 92
        width: 313
        height: 230
        color: root.listBg
        border.width: 1
        border.color: root.listBorder
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            model: root.items
            delegate: Rectangle {
                width: ListView.view.width
                height: 20
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: index === root.selectedIndex ? "#ffffff" : root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // 2-line help text
    Text {
        x: 20
        y: 331
        width: 313
        text: "Select an item to add to the list. Shift or command-click to\nselect multiple items."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.NativeRendering
    }

    // Cancel button (189, 378, 66x24, r=6)
    Rectangle {
        x: 189
        y: 378
        width: 66
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.canceled()
        }
    }

    // OK button (267, 378, 66x24, r=6)
    Rectangle {
        x: 267
        y: 378
        width: 66
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.selectedIndex)
        }
    }

    onDarkChanged: {
        showAllTick.requestPaint()
        searchIcon.requestPaint()
    }
}
