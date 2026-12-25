import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 464
    implicitHeight: 82
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk

    property int siteSizeIndex: 0
    property var siteSizeOptions: ["Large", "Custom", "iPhone", "iPad", "Desktop"]
    property string customWidth: "0"
    property string customHeight: "0"
    property int userAgentIndex: 0
    property var userAgentOptions: ["Safari", "iPad", "iPhone"]
    property int positionIndex: 0
    property var positionOptions: ["Centered", "At Mouse Pointer", "Top Left"]
    property int outputIndex: 0
    property var outputOptions: ["Selected Text", "Current URL", "Original URL"]

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color popFill: dk ? "#353333" : "#ebebeb"
    readonly property color popInk: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"

    onDkChanged: {
        sizeChev.requestPaint()
        uaChev.requestPaint()
        posChev.requestPaint()
        outChev.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    component PopupChev: Canvas {
        width: 10
        height: 12
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.popInk
            ctx.lineWidth = 1.25
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(2.4, 4.4)
            ctx.lineTo(5.0, 1.8)
            ctx.lineTo(7.6, 4.4)
            ctx.moveTo(2.4, 7.6)
            ctx.lineTo(5.0, 10.2)
            ctx.lineTo(7.6, 7.6)
            ctx.stroke()
        }
    }

    // Row 1: Site Size + [w] x [h] + Reverse
    Text {
        x: 70 - implicitWidth
        y: 13.5
        text: "Site Size:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 78
        y: 10
        width: 156
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.siteSizeOptions[root.siteSizeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        PopupChev {
            id: sizeChev
            x: parent.width - 15.5
            y: 4
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.siteSizeIndex = (root.siteSizeIndex + 1) % root.siteSizeOptions.length
        }
    }

    Rectangle {
        x: 257
        y: 9
        width: 42
        height: 23
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.customWidth
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            clip: true
            selectByMouse: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextEdited: root.customWidth = text
        }
    }

    Text {
        x: 304.5
        y: 14
        text: "x"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 318
        y: 8
        width: 42
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.customHeight
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            clip: true
            selectByMouse: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextEdited: root.customHeight = text
        }
    }

    Rectangle {
        x: 367
        y: 10
        width: 86
        height: 20
        radius: 5
        color: root.popFill

        Text {
            anchors.centerIn: parent
            text: "Reverse"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var tmp = root.customWidth
                root.customWidth = root.customHeight
                root.customHeight = tmp
            }
        }
    }

    // Row 2: User agent + Position
    Text {
        x: 70 - implicitWidth
        y: 35.5
        text: "User agent:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 78
        y: 32.5
        width: 156
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.userAgentOptions[root.userAgentIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        PopupChev {
            id: uaChev
            x: parent.width - 15.5
            y: 4
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.userAgentIndex = (root.userAgentIndex + 1) % root.userAgentOptions.length
        }
    }

    Text {
        x: 302.5 - implicitWidth
        y: 35.5
        text: "Position:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 311.5
        y: 32
        width: 142.5
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.positionOptions[root.positionIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        PopupChev {
            id: posChev
            x: parent.width - 15.5
            y: 4
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.positionIndex = (root.positionIndex + 1) % root.positionOptions.length
        }
    }

    // Row 3: Output
    Text {
        x: 70 - implicitWidth
        y: 57.5
        text: "Output:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 78
        y: 54.5
        width: 156
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.outputOptions[root.outputIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        PopupChev {
            id: outChev
            x: parent.width - 15.5
            y: 4
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.outputIndex = (root.outputIndex + 1) % root.outputOptions.length
        }
    }
}
