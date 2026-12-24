import QtQuick
import Ambrosia

// Image Correction panel, pixel-matched to macOS 27.3
// ColorSync Utility ImageCorrection.nib content area (310×351 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 310
    implicitHeight: 351
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property real exposure: 0.50
    property color whitePoint: "#ffffff"
    property color blackPoint: "#000000"
    property real gamma: 0.31
    property real saturation: 0.33
    property real contrast: 0.50
    property real brightness: 0.20
    property real sharpness: 0.50
    property real sepia: 1.00

    signal whitePointClicked()
    signal blackPointClicked()
    signal resetClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color divColor: dark ? "#474646" : "#eaeaea"
    readonly property color wellRing: dark ? "#403f3f" : "#ebebeb"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color tickColor: dark ? "#5a5959" : "#bdbdbd"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    component CorrSliderRow: Item {
        property string label: ""
        property real value: 0.5
        property bool centerTick: true

        x: 0; width: 310; height: 18

        Text {
            x: 18; y: 0; width: 96; height: 14
            text: parent.label; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }

        Item {
            id: sld
            x: 122; y: 0; width: 162; height: 18
            readonly property real thumbX: Math.round((162 - 10) * Math.max(0, Math.min(1, parent.value)) * 2) / 2

            Rectangle {
                x: 0; y: 7; width: 162; height: 4; radius: 2
                color: root.trackEmpty
                Rectangle {
                    x: 0; y: 0; width: Math.min(162, sld.thumbX + 5); height: 4; radius: 2
                    color: root.trackFill
                }
            }
            Rectangle {
                visible: parent.parent.centerTick
                x: 80.25; y: 15.5; width: 1.5; height: 1.5; radius: 0.75
                color: root.tickColor
            }
            Rectangle {
                x: sld.thumbX; y: 0; width: 10; height: 18; radius: 5
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5; border.color: "#ebebeb"
            }
            MouseArea {
                anchors.fill: parent
                onPressed: (m) => { parent.parent.value = Math.max(0, Math.min(1, (m.x - 5) / 152)) }
                onPositionChanged: (m) => { if (pressed) parent.parent.value = Math.max(0, Math.min(1, (m.x - 5) / 152)) }
            }
        }
    }

    CorrSliderRow { y: 20; label: "Exposure:"; value: root.exposure; centerTick: false; onValueChanged: root.exposure = value }
    Rectangle { x: 12; y: 45.5; width: 286; height: 1; color: root.divColor }

    // White-Point color well
    Text { x: 18; y: 60; width: 96; height: 14; text: "White-Point:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 122; y: 55; width: 40; height: 24; radius: 12; color: root.wellRing
        Rectangle { x: 3; y: 3; width: 34; height: 18; radius: 9; color: root.whitePoint; border.width: 0.5; border.color: "#c8c8c8" }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.whitePointClicked() }
    }

    // Black-Point color well
    Text { x: 18; y: 92; width: 96; height: 14; text: "Black-Point:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 122; y: 87; width: 40; height: 24; radius: 12; color: root.wellRing
        Rectangle { x: 3; y: 3; width: 34; height: 18; radius: 9; color: root.blackPoint }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.blackPointClicked() }
    }

    Rectangle { x: 12; y: 118.5; width: 286; height: 1; color: root.divColor }
    CorrSliderRow { y: 128; label: "Gamma:"; value: root.gamma; onValueChanged: root.gamma = value }

    Rectangle { x: 12; y: 153.5; width: 286; height: 1; color: root.divColor }
    CorrSliderRow { y: 163; label: "Saturation:"; value: root.saturation; onValueChanged: root.saturation = value }
    CorrSliderRow { y: 189; label: "Contrast:"; value: root.contrast; centerTick: false; onValueChanged: root.contrast = value }
    CorrSliderRow { y: 215; label: "Brightness:"; value: root.brightness; onValueChanged: root.brightness = value }

    Rectangle { x: 12; y: 240.5; width: 286; height: 1; color: root.divColor }
    CorrSliderRow { y: 250; label: "Sharpness:"; value: root.sharpness; centerTick: false; onValueChanged: root.sharpness = value }

    Rectangle { x: 12; y: 275.5; width: 286; height: 1; color: root.divColor }
    CorrSliderRow { y: 285; label: "Sepia:"; value: root.sepia; onValueChanged: root.sepia = value }

    Rectangle {
        x: 110.5; y: 311; width: 89; height: 20; radius: 5; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Reset Sliders"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.exposure = 0.50; root.gamma = 0.31; root.saturation = 0.33
                root.contrast = 0.50; root.brightness = 0.20; root.sharpness = 0.50; root.sepia = 1.00
                root.resetClicked()
            }
        }
    }
}
