// SiriLanguageSelectRow.qml — macOS 26 Siri setup language selection row
// Nib: SiriUI.framework/SiriUISetupAlert-view-228x30 (228x34)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 228
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string labelText: "Ask Siri in:"
    property var languages: []
    property int currentIndex: -1
    signal languageSelected(int index)

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    onIsDarkChanged: chevronCanvas.requestPaint()

    Text {
        x: 49.5
        y: 10
        text: root.labelText
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Rectangle {
        id: popupBtn
        x: 121
        y: 5
        width: 57.5
        height: 24
        radius: 6
        color: popupArea.pressed
               ? (root.isDark ? "#3c3c3c" : "#d5d5d5")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 24
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.languages.length)
                  ? root.languages[root.currentIndex]
                  : ""
            color: root.isDark ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            id: chevronCanvas
            x: 39
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#dfdfdf" : "#232323"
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
