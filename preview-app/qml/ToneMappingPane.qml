import QtQuick
import Ambrosia

// HDR Tone Mapping panel, pixel-matched to macOS 27.3
// ColorSync Utility ToneMapping.nib (375×186 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 375
    implicitHeight: 186
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property real kneeHigh: 0.0
    property real kneeLow: 0.5634
    property real defog: 0.0
    property real exposure: 0.50

    signal resetClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color trackEmpty: dark ? "#403f3f" : "#ebebeb"
    readonly property color trackFill: dark ? "#616060" : "#d0d0d0"
    readonly property color tickColor: dark ? "#5a5959" : "#bdbdbd"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    component ToneRow: Item {
        property string label: ""
        property int labelSize: 13
        property real value: 0.0
        property real fieldYOffset: -4
        property string fieldText: ""

        x: 0; width: 375; height: 24

        Text {
            x: 18; y: parent.labelSize === 11 ? 1 : 0; width: 68.5; height: parent.labelSize === 11 ? 14 : 16
            text: parent.label; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: parent.labelSize; font.variableAxes: ({ opsz: parent.labelSize }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }

        // Slider (92.5, 0, 162×16) with 3 tick dots and 20×16 pill thumb
        Item {
            id: sld
            x: 92.5; y: 0; width: 162; height: 16
            readonly property real thumbX: Math.round((162 - 20) * Math.max(0, Math.min(1, parent.value)) * 2) / 2

            // Track (6pt tall at y=5, radius 3)
            Rectangle {
                x: 0; y: 5; width: 162; height: 6; radius: 3
                color: root.trackEmpty
                Rectangle {
                    x: 0; y: 0; width: Math.min(162, sld.thumbX + 10); height: 6; radius: 3
                    color: root.trackFill
                }
            }
            // 3 tick marks
            Rectangle { x: 9.5; y: 14.5; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
            Rectangle { x: 80.25; y: 14.5; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
            Rectangle { x: 151.0; y: 14.5; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
            // Horizontal pill thumb (20×16, radius 8)
            Rectangle {
                x: sld.thumbX; y: 0; width: 20; height: 16; radius: 8
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5; border.color: "#f0f0f0"
            }
            MouseArea {
                anchors.fill: parent
                onPressed: (m) => { parent.parent.value = Math.max(0, Math.min(1, (m.x - 10) / (162 - 20))) }
                onPositionChanged: (m) => { if (pressed) parent.parent.value = Math.max(0, Math.min(1, (m.x - 10) / (162 - 20))) }
            }
        }

        // Numeric field (290, -5, 66×26 outer border around 291, -4, 64×24)
        Rectangle {
            x: 290; y: parent.fieldYOffset - 1; width: 66; height: 26; radius: 7
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
                text: parent.parent.fieldText; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: TextInput.NativeRendering
                verticalAlignment: TextInput.AlignVCenter; clip: true
            }
        }
    }

    ToneRow { y: 24; label: "Knee High:"; labelSize: 13; value: root.kneeHigh; onValueChanged: root.kneeHigh = value }
    ToneRow { y: 56; label: "Knee Low:"; labelSize: 11; value: root.kneeLow; onValueChanged: root.kneeLow = value }
    ToneRow { y: 88; label: "Defog:"; labelSize: 13; value: root.defog; onValueChanged: root.defog = value }
    ToneRow { y: 120; label: "Exposure:"; labelSize: 13; value: root.exposure; onValueChanged: root.exposure = value }

    Rectangle {
        x: 136; y: 142; width: 103.5; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Reset Sliders"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.kneeHigh = 0; root.kneeLow = 0.5634; root.defog = 0; root.exposure = 0.50; root.resetClicked() }
        }
    }
}
