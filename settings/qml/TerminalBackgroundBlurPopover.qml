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

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color cbLabelInk: dark ? "#dedddd" : "#272727"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color trackLeft: dark ? "#515151" : "#bfbfbf"
    readonly property color trackRight: dark ? "#343434" : "#dedede"
    readonly property color tickCol: dark ? "#5a5959" : "#bdbdbd"
    readonly property color cbOff: dark ? "#343434" : "#dedede"
    readonly property color cbOn: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbTick: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // === Row 0: Blur ===
    Text {
        x: 9; y: 5
        text: "Blur"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Item {
        x: 9.5; y: 18; width: 185; height: 22
        Rectangle { x: 0; y: 7; width: 185; height: 4; radius: 2; color: root.trackRight }
        Rectangle { x: 0; y: 7; width: Math.max(4, Math.round(root.blurAmount * 175) + 5); height: 4; radius: 2; color: root.trackLeft }
        Rectangle { x: 4; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: 179.5; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: Math.round(root.blurAmount * 175); y: 0; width: 10; height: 18; radius: 5; color: "#ffffff"; border.width: root.dark ? 0 : 0.5; border.color: "#d4d4d4" }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            function setVal(mx) { root.blurAmount = Math.max(0, Math.min(1, (mx - 5) / 175.0)) }
            onPressed: function(m) { setVal(m.x) }
            onPositionChanged: function(m) { if (pressed) setVal(m.x) }
        }
    }
    Rectangle {
        x: 200; y: 15; width: 46; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.margins: 4; verticalAlignment: TextInput.AlignVCenter
            text: root.blurText; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); clip: true
            renderType: Text.NativeRendering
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
            color: root.cbLabelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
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
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Item {
        x: 9.5; y: 87; width: 185; height: 22
        Rectangle { x: 0; y: 7; width: 185; height: 4; radius: 2; color: root.trackRight }
        Rectangle { x: 0; y: 7; width: Math.max(4, Math.round(root.inactiveOpacity * 175) + 5); height: 4; radius: 2; color: root.trackLeft }
        Rectangle { x: 4; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: 91.5; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: 179.5; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: Math.round(root.inactiveOpacity * 175); y: 0; width: 10; height: 18; radius: 5; color: "#ffffff"; border.width: root.dark ? 0 : 0.5; border.color: "#d4d4d4" }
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
            text: root.inactiveOpacityText; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.inactiveOpacityText = text
        }
    }

    // === Row 2: Blur ===
    Text {
        x: 9; y: 114
        text: "Blur"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Item {
        x: 9.5; y: 127; width: 185; height: 22
        Rectangle { x: 0; y: 7; width: 185; height: 4; radius: 2; color: root.trackRight }
        Rectangle { x: 0; y: 7; width: Math.max(4, Math.round(root.inactiveBlur * 175) + 5); height: 4; radius: 2; color: root.trackLeft }
        Rectangle { x: 4; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: 179.5; y: 13.5; width: 2; height: 2; radius: 1; color: root.tickCol }
        Rectangle { x: Math.round(root.inactiveBlur * 175); y: 0; width: 10; height: 18; radius: 5; color: "#ffffff"; border.width: root.dark ? 0 : 0.5; border.color: "#d4d4d4" }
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
            text: root.inactiveBlurText; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.inactiveBlurText = text
        }
    }

    onDarkChanged: inactiveTick.requestPaint()
}
