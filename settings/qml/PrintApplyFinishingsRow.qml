import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 496
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var finishings: ["", "Staple", "Punch", "Fold", "Booklet"]
    property int finishingIndex: 0
    signal finishingSelected(int index)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color cardBg: dark ? "#242424" : "#efefef"
    readonly property color cardBorder: dark ? "#2a2a2a" : "#e8e8e8"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnBg: dark ? "#353535" : "#dddddd"
    readonly property color chevCol: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Rounded card (0, 0, 496x34, r=12)
    Rectangle {
        anchors.fill: parent; radius: 12
        color: root.cardBg
        border.width: 1; border.color: root.cardBorder

        Text {
            x: 13; anchors.verticalCenter: parent.verticalCenter
            text: "Apply Finishings"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // Popup button (425.5, 5, 57.5x24, r=6)
        Rectangle {
            x: 425.5; y: 5; width: 57.5; height: 24; radius: 6; color: root.btnBg
            Text {
                x: 8; anchors.verticalCenter: parent.verticalCenter
                text: root.finishings[root.finishingIndex]
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            Canvas {
                id: finChev; x: 37.5; y: 4; width: 14; height: 16
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 6.2); ctx.lineTo(7.0, 2.8); ctx.lineTo(10.5, 6.2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(3.5, 9.8); ctx.lineTo(7.0, 13.2); ctx.lineTo(10.5, 9.8); ctx.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: { root.finishingIndex = (root.finishingIndex + 1) % root.finishings.length; root.finishingSelected(root.finishingIndex) }
            }
        }
    }

    onDarkChanged: finChev.requestPaint()
}
