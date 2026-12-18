// OnboardingEnableTogglePane — macOS 26 UAOnboardingImageEnableViewController-view-450x342
// Centered Enable checkbox toggle for accessibility/onboarding image setup.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 342
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property bool checked: true
    signal toggled(bool checked)

    onIsDarkChanged: checkGlyph.requestPaint()
    onCheckedChanged: checkGlyph.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Item {
        x: 193.5; y: 4; width: 64; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.checked
                ? (root.isDark ? "#3e3e3e" : "#d4d4d4")
                : (root.isDark ? "#2a2a2a" : "#e5e5e5")

            Canvas {
                id: checkGlyph
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    if (!root.checked) return
                    ctx.strokeStyle = root.isDark ? "#dfdfdf" : "#232323"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.2)
                    ctx.lineTo(6.9, 11.2)
                    ctx.lineTo(11.8, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0
            text: "Enable"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.checked = !root.checked
                root.toggled(root.checked)
            }
        }
    }
}
