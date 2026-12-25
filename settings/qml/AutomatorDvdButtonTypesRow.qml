import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 316
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool folderChecked: false
    property bool movieChecked: false
    property bool slideshowChecked: false

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbTickInk: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    component InlineCheck: Rectangle {
        id: cb
        property bool checked: false
        signal toggled()
        y: 10
        width: 14
        height: 14
        radius: 4.5
        color: checked ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: tickCanvas
            anchors.fill: parent
            visible: cb.checked
            onVisibleChanged: if (visible) requestPaint()
            Connections {
                target: root
                function onDkChanged() { tickCanvas.requestPaint() }
            }
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.cbTickInk
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.6, 7.2)
                ctx.lineTo(6.0, 9.6)
                ctx.lineTo(10.5, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: cb.toggled()
        }
    }

    Text {
        x: 10.5
        y: 10.5
        text: "Set:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    InlineCheck {
        x: 39
        checked: root.folderChecked
        onToggled: root.folderChecked = !root.folderChecked
    }

    Text {
        x: 57.5
        y: 10.5
        text: "Folder"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    InlineCheck {
        x: 98.5
        checked: root.movieChecked
        onToggled: root.movieChecked = !root.movieChecked
    }

    Text {
        x: 117
        y: 10.5
        text: "Movie"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    InlineCheck {
        x: 156
        checked: root.slideshowChecked
        onToggled: root.slideshowChecked = !root.slideshowChecked
    }

    Text {
        x: 174.5
        y: 10.5
        text: "Slideshow"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 236
        y: 10.5
        text: "button types"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }
}
