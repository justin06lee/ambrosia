import QtQuick
import Ambrosia

// macOS 27.3 Grapher.app Evaluator -> Surface Display card
// (Evaluator.nib -> Position / Tangent Plane / Tangent / Tangent / Normal, 304x232).
Item {
    id: root
    implicitWidth: 304
    implicitHeight: 232

    property bool dark: Theme.dark
    property bool showPosition: true
    property bool showTangentPlane: true
    property bool showTangent1: true
    property bool showTangent2: true
    property bool showNormal: true

    signal strokeClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color ctrlOn: dark ? "#484646" : "#d5d5d5"
    readonly property color ctrlMark: dark ? "#e3e3e3" : "#212121"
    readonly property color btnBg: dark ? "#3b3939" : "#e4e4e4"
    readonly property color btnPressed: dark ? "#4a4848" : "#d4d4d4"
    readonly property color cwRing: dark ? "#3f3e3e" : "#dfdfdf"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 29; y: 10; width: 65; height: 16
        text: "Display"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 24; width: 264; height: 188; radius: 12
        color: root.cardBg
    }

    component CardCheck: Item {
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.ctrlOn : root.ctrlOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.ctrlMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.7, 11.2)
                    ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: parent.label
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    component SwatchPill: Rectangle {
        property color fill: "#ff2600"
        property color rimDark: "#ff5239"
        property color rimLight: "#e50000"
        width: 53; height: 20; radius: 10
        color: root.cwRing
        Rectangle {
            x: 3; y: 3; width: 47; height: 14; radius: 7
            color: parent.fill
            border.width: 1
            border.color: root.dark ? parent.rimDark : parent.rimLight
        }
    }

    CardCheck { x: 34; y: 36; width: 115; checked: root.showPosition; label: "Position"; onToggled: root.showPosition = !root.showPosition }
    SwatchPill { x: 217; y: 34; fill: "#ff2600"; rimDark: "#ff5239"; rimLight: "#e50000" }

    CardCheck { x: 34; y: 64; width: 125; checked: root.showTangentPlane; label: "Tangent Plane"; onToggled: root.showTangentPlane = !root.showTangentPlane }
    SwatchPill { x: 217; y: 62; fill: "#0432ff"; rimDark: "#3d57ff"; rimLight: "#0004e3" }

    CardCheck { x: 34; y: 92; width: 95; checked: root.showTangent1; label: "Tangent"; onToggled: root.showTangent1 = !root.showTangent1 }
    SwatchPill { x: 217; y: 90; fill: "#008f51"; rimDark: "#2dae73"; rimLight: "#006f2b" }

    CardCheck { x: 34; y: 120; width: 95; checked: root.showTangent2; label: "Tangent"; onToggled: root.showTangent2 = !root.showTangent2 }
    SwatchPill { x: 217; y: 118; fill: "#ff9300"; rimDark: "#ffb240"; rimLight: "#e57300" }

    CardCheck { x: 34; y: 148; width: 95; checked: root.showNormal; label: "Normal"; onToggled: root.showNormal = !root.showNormal }
    SwatchPill { x: 217; y: 146; fill: "#fffb00"; rimDark: "#ffff52"; rimLight: "#e3df00" }

    Rectangle {
        x: 115; y: 178; width: 74; height: 20; radius: 5
        color: stMa.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Stroke"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
        }
        MouseArea { id: stMa; anchors.fill: parent; onClicked: root.strokeClicked() }
    }
}
