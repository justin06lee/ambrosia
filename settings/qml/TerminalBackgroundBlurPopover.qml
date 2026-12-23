import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 257
    implicitHeight: 160
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property real blurAmount: 0.5
    property bool inactiveEnabled: true
    property real inactiveOpacity: 1.0
    property real inactiveBlur: 0.5
    property string blurText: ""
    property string inactiveOpacityText: ""
    property string inactiveBlurText: ""

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color cbLabelInk: dark ? "#dedddd" : "#272727"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color trackLeft: dark ? "#565454" : "#c5c5c5"
    readonly property color trackRight: dark ? "#393838" : "#e6e6e6"
    readonly property color tickCol: dark ? "#5a5959" : "#bdbdbd"
    readonly property color cbOff: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dark ? "#434141" : "#dbdbdb"
    readonly property color cbTick: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // === Row 0: Blur ===
    Text {
        x: 9; y: 3
        text: "Blur"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }
    Item {
        x: 9.5; y: 16; width: 185; height: 22
        Rectangle { x: 0; y: 7; width: 185; height: 4; radius: 2; color: root.trackRight }
        Rectangle { x: 0; y: 7; width: Math.max(4, Math.round(root.blurAmount * 175) + 5); height: 4; radius: 2; color: root.trackLeft }
        Rectangle { x: 4; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: 179.5; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: Math.round(root.blurAmount * 175); y: 0; width: 10; height: 18; radius: 5; color: "#ffffff" }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            function setVal(mx) { root.blurAmount = Math.max(0, Math.min(1, (mx - 5) / 175.0)) }
            onPressed: function(m) { setVal(m.x) }
            onPositionChanged: function(m) { if (pressed) setVal(m.x) }
        }
    }
    Rectangle {
        x: 200; y: 13; width: 46; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.margins: 4; verticalAlignment: TextInput.AlignVCenter
            text: root.blurText; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; clip: true
            renderType: Text.QtRendering
            onTextEdited: root.blurText = text
        }
    }

    // === Checkbox: Inactive Windows ===
    Item {
        x: 9; y: 51; width: 130; height: 14
        Rectangle {
            width: 14; height: 14; radius: 4
            color: root.inactiveEnabled ? root.cbOn : root.cbOff
            Canvas {
                id: inactiveTick; anchors.fill: parent; visible: root.inactiveEnabled
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbTick; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.6, 7.2); ctx.lineTo(6.0, 9.7); ctx.lineTo(10.4, 4.4); ctx.stroke()
                }
            }
        }
        Text {
            x: 18.5; y: 0; height: 14; verticalAlignment: Text.AlignVCenter
            text: "Inactive Windows"
            color: root.cbLabelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.inactiveEnabled = !root.inactiveEnabled; inactiveTick.requestPaint() }
        }
    }

    // === Row 1: Opacity ===
    Text {
        x: 9; y: 74
        text: "Opacity"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }
    Item {
        x: 9.5; y: 87; width: 185; height: 22
        Rectangle { x: 0; y: 7; width: 185; height: 4; radius: 2; color: root.trackRight }
        Rectangle { x: 0; y: 7; width: Math.max(4, Math.round(root.inactiveOpacity * 175) + 5); height: 4; radius: 2; color: root.trackLeft }
        Rectangle { x: 4; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: 91.5; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: 179.5; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: Math.round(root.inactiveOpacity * 175); y: 0; width: 10; height: 18; radius: 5; color: "#ffffff" }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            function setVal(mx) { root.inactiveOpacity = Math.max(0, Math.min(1, (mx - 5) / 175.0)) }
            onPressed: function(m) { setVal(m.x) }
            onPositionChanged: function(m) { if (pressed) setVal(m.x) }
        }
    }
    Rectangle {
        x: 200; y: 84; width: 46; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.margins: 4; verticalAlignment: TextInput.AlignVCenter
            text: root.inactiveOpacityText; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; clip: true
            renderType: Text.QtRendering
            onTextEdited: root.inactiveOpacityText = text
        }
    }

    // === Row 2: Blur ===
    Text {
        x: 9; y: 114
        text: "Blur"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }
    Item {
        x: 9.5; y: 127; width: 185; height: 22
        Rectangle { x: 0; y: 7; width: 185; height: 4; radius: 2; color: root.trackRight }
        Rectangle { x: 0; y: 7; width: Math.max(4, Math.round(root.inactiveBlur * 175) + 5); height: 4; radius: 2; color: root.trackLeft }
        Rectangle { x: 4; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: 179.5; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: Math.round(root.inactiveBlur * 175); y: 0; width: 10; height: 18; radius: 5; color: "#ffffff" }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            function setVal(mx) { root.inactiveBlur = Math.max(0, Math.min(1, (mx - 5) / 175.0)) }
            onPressed: function(m) { setVal(m.x) }
            onPositionChanged: function(m) { if (pressed) setVal(m.x) }
        }
    }
    Rectangle {
        x: 200; y: 124; width: 46; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.margins: 4; verticalAlignment: TextInput.AlignVCenter
            text: root.inactiveBlurText; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; clip: true
            renderType: Text.QtRendering
            onTextEdited: root.inactiveBlurText = text
        }
    }

    onDarkChanged: inactiveTick.requestPaint()
}
