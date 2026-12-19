import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 295
    implicitHeight: 54
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property bool currentSlideOnly: true
    property bool useImageDescriptions: true
    signal currentSlideOnlyToggled(bool checked)
    signal useImageDescriptionsToggled(bool checked)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color cbOff: dk ? "#343434" : "#dedede"
    readonly property color cbOn: dk ? "#3e3e3e" : "#d4d4d4"
    readonly property color tickCol: dk ? "#e1e1e1" : "#202020"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Row 1 checkbox (10, 10, 14x14, r=4)
    Rectangle {
        x: 10; y: 10; width: 14; height: 14; radius: 4
        color: root.currentSlideOnly ? root.cbOn : root.cbOff
        Canvas {
            id: cb1; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                if (!root.currentSlideOnly) return
                ctx.strokeStyle = root.tickCol; ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 10.2); ctx.lineTo(10.7, 3.8); ctx.stroke()
            }
        }
    }
    Text {
        x: 29; y: 10
        text: "Update images only on current slide"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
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
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                if (!root.useImageDescriptions) return
                ctx.strokeStyle = root.tickCol; ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 10.2); ctx.lineTo(10.7, 3.8); ctx.stroke()
            }
        }
    }
    Text {
        x: 29; y: 30
        text: "Use image descriptions for slide presenter notes"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }
    MouseArea {
        x: 10; y: 28; width: 278; height: 18; cursorShape: Qt.PointingHandCursor
        onClicked: { root.useImageDescriptions = !root.useImageDescriptions; cb2.requestPaint(); root.useImageDescriptionsToggled(root.useImageDescriptions) }
    }

    onDkChanged: { cb1.requestPaint(); cb2.requestPaint() }
}
