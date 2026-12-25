// macOS 27.3 Print Panel Printer Features selector pane (PrinterFeaturesPDE-view-520x76).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 520
    implicitHeight: 87

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var featureSets: []
    property int currentIndex: -1
    signal featureSetSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 28.5
        width: 266
        text: "Feature Sets:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 275.5
        y: 24
        width: 57.5
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            visible: root.currentIndex >= 0 && root.currentIndex < root.featureSets.length
            x: 8
            width: parent.width - 24
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.featureSets.length) ? root.featureSets[root.currentIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevCanvas
            x: parent.width - 18
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0)
                ctx.lineTo(6.5, 13.0)
                ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.featureSets.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.featureSets.length
                    root.featureSetSelected(root.currentIndex)
                }
            }
        }
    }
}
