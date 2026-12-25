import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 295
    implicitHeight: 54
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property bool currentSlideOnly: false
    property bool useImageDescriptions: false
    signal currentSlideOnlyToggled(bool checked)
    signal useImageDescriptionsToggled(bool checked)

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#dedddd" : "#272727"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dk ? "#434141" : "#dbdbdb"
    readonly property color tickCol: dk ? "#e3e2e2" : "#212121"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Row 1 checkbox (10, 10, 14x14, r=4)
    Rectangle {
        x: 10; y: 10; width: 14; height: 14; radius: 4
        color: root.currentSlideOnly ? root.cbOn : root.cbOff
        Canvas {
            id: cb1; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                if (!root.currentSlideOnly) return
                ctx.strokeStyle = root.tickCol; ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 10.2); ctx.lineTo(10.7, 3.8); ctx.stroke()
            }
        }
    }
    Text {
        x: 28; y: 10.5
        text: "Update images only on current slide"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }
    MouseArea {
        x: 10; y: 8; width: 220; height: 18; cursorShape: Qt.PointingHandCursor
        onClicked: { root.currentSlideOnly = !root.currentSlideOnly; cb1.requestPaint(); root.currentSlideOnlyToggled(root.currentSlideOnly) }
    }

    // Row 2 checkbox (10, 30, 14x14, r=4)
    Rectangle {
        x: 10; y: 30; width: 14; height: 14; radius: 4
        color: root.useImageDescriptions ? root.cbOn : root.cbOff
        Canvas {
            id: cb2; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                if (!root.useImageDescriptions) return
                ctx.strokeStyle = root.tickCol; ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 10.2); ctx.lineTo(10.7, 3.8); ctx.stroke()
            }
        }
    }
    Text {
        x: 28; y: 30.5
        text: "Use image descriptions for slide presenter notes"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }
    MouseArea {
        x: 10; y: 28; width: 278; height: 18; cursorShape: Qt.PointingHandCursor
        onClicked: { root.useImageDescriptions = !root.useImageDescriptions; cb2.requestPaint(); root.useImageDescriptionsToggled(root.useImageDescriptions) }
    }

    onDkChanged: { cb1.requestPaint(); cb2.requestPaint() }
}
