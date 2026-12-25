import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 507
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var viewModes: ["Review All Changes", "Additions Only", "Modifications Only", "Deletions Only"]
    property int viewModeIndex: 0
    signal viewModeSelected(int index)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color chevCol: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 105; y: 2.5
        text: "View:"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Popup button (160, -1, 231x24, r=6 clipped to 22pt height)
    Rectangle {
        x: 160; y: -1; width: 231; height: 24; radius: 6; color: root.btnBg
        Text {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            text: root.viewModes[root.viewModeIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        Canvas {
            id: viewChev; x: 210; y: 4; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.5, 6.2); ctx.lineTo(7.0, 2.8); ctx.lineTo(10.5, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.5, 9.8); ctx.lineTo(7.0, 13.2); ctx.lineTo(10.5, 9.8); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.viewModeIndex = (root.viewModeIndex + 1) % root.viewModes.length; root.viewModeSelected(root.viewModeIndex) }
        }
    }

    onDarkChanged: viewChev.requestPaint()
}
