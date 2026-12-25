// SiriLanguageSelectRow.qml — macOS 27.3 Siri setup language selection row
// Nib: SiriUI.framework/SiriUISetupAlert (228x34)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 228
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string labelText: "Ask Siri in:"
    property var languages: []
    property int currentIndex: -1
    signal languageSelected(int index)

    color: isDark ? "#242222" : "#ffffff"

    onIsDarkChanged: chevronCanvas.requestPaint()

    Text {
        x: 49.5
        y: 9
        text: root.labelText
        color: root.isDark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: popupBtn
        x: 121
        y: 5
        width: 57.5
        height: 24
        radius: 6
        color: popupArea.pressed
               ? (root.isDark ? "#4c4b4b" : "#dedede")
               : (root.isDark ? "#353333" : "#ebebeb")

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 24
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.languages.length)
                  ? root.languages[root.currentIndex]
                  : ""
            color: root.isDark ? "#e5e5e5" : "#303030"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevronCanvas
            x: 39
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e5e5e5" : "#303030"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.3)
                ctx.lineTo(5.0, 1.4)
                ctx.lineTo(8.0, 4.3)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 7.7)
                ctx.lineTo(5.0, 10.6)
                ctx.lineTo(8.0, 7.7)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popupArea
            anchors.fill: parent
            onClicked: {
                if (root.languages.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.languages.length
                    root.languageSelected(root.currentIndex)
                }
            }
        }
    }
}
