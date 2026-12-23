// ColorPickerSlidersHeaderPane.qml — AppKit Color Panel slider mode selector and color profile menu header
// Nib: AppKit.framework/NSColorPickerSliders-view-220x208 (220x208)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 220
    implicitHeight: 208
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int modeIndex: 1

    signal colorProfileClicked()

    readonly property var modes: ["Grayscale Slider", "RGB Sliders", "CMYK Sliders", "HSB Sliders"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color popupBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Mode popup button
    Item {
        x: 0; y: 0; width: 187; height: 24
        Rectangle { anchors.fill: parent; radius: 6; color: root.popupBg }
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.modes[root.modeIndex]
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlText
        }
        Canvas {
            id: slModeChev
            width: 12; height: 16
            anchors.right: parent.right; anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            Connections { target: root; function onDarkChanged() { slModeChev.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.modeIndex = (root.modeIndex + 1) % root.modes.length
        }
    }

    // Color space action (...) button
    Rectangle {
        x: 195; y: 0; width: 25; height: 24; radius: 6
        color: root.popupBg
        Row {
            anchors.centerIn: parent
            spacing: 2.5
            Rectangle { width: 2.5; height: 2.5; radius: 1.25; color: root.ctrlText }
            Rectangle { width: 2.5; height: 2.5; radius: 1.25; color: root.ctrlText }
            Rectangle { width: 2.5; height: 2.5; radius: 1.25; color: root.ctrlText }
        }
        MouseArea { anchors.fill: parent; onClicked: root.colorProfileClicked() }
    }
}
