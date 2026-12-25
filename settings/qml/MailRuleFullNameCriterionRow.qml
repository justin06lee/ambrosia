import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 435
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property var criteria: [
        "Message is addressed to my full name",
        "Message is not addressed to my full name",
        "Message is junk mail",
        "Message is encrypted",
        "Message is signed"
    ]
    property int criterionIndex: 0
    signal criterionSelected(int index)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#dfdfdf" : "#232323"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"
    readonly property color chevCol: dark ? "#dfdfdf" : "#232323"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Criterion popup (10, 4, 260x20, r=5)
    Rectangle {
        x: 10; y: 4; width: 260; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.criteria[root.criterionIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
        Canvas {
            id: critChev; x: 241.5; y: 2; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 6.4); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.0, 9.6); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.6); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.criterionIndex = (root.criterionIndex + 1) % root.criteria.length; root.criterionSelected(root.criterionIndex) }
        }
    }

    onDarkChanged: critChev.requestPaint()
}
