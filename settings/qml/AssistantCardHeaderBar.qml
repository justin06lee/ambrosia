// macOS 27.3 Golden Gate Assistant summary card navigation header bar (SiriUICardHeaderViewController-view-344x28).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 344
    implicitHeight: 28

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string title: "SUMMARY TITLE"
    signal backClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Canvas {
        id: backChev
        x: 12; y: 11; width: 12; height: 16
        property bool darkMode: root.isDark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.isDark ? "#9a9a9a" : "#7b7b7b"
            ctx.lineWidth = 1.3
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(8.5, 2.5)
            ctx.lineTo(3.5, 7.75)
            ctx.lineTo(8.5, 13.0)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: root.backClicked()
        }
    }

    Text {
        x: 55.0
        y: 12.0
        width: parent.width - 66
        elide: Text.ElideRight
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.NativeRendering
    }
}
