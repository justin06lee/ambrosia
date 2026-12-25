import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 400
    implicitHeight: 110
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property int dictionaryIndex: 0
    property var dictionaries: ["Automatic", "New Oxford American Dictionary", "Oxford Dictionary of English", "Sanseido Super Daijirin", "Apple Dictionary"]
    signal canceled()
    signal accepted()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: dictChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 84.5 - implicitWidth
        y: 20.5
        text: "Dictionary:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 94
        y: 16
        width: 286
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 11.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.dictionaries[root.dictionaryIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.btnInk
            renderType: Text.NativeRendering
        }

        Canvas {
            id: dictChev
            x: parent.width - 18
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.4)
                ctx.lineTo(5.0, 1.6)
                ctx.lineTo(7.8, 4.4)
                ctx.moveTo(2.2, 7.6)
                ctx.lineTo(5.0, 10.4)
                ctx.lineTo(7.8, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dictionaryIndex = (root.dictionaryIndex + 1) % root.dictionaries.length
        }
    }

    Rectangle {
        x: 259.5
        y: 66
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
        x: 337.5
        y: 66
        width: 42.5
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
            onClicked: root.accepted()
        }
    }
}
