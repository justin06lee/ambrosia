import QtQuick
import Ambrosia
import FontBook

// How large the fonts are shown: a small A, a track 68.5 long with a knob
// 16 by 12, a large A. A press on either A steps a tenth; the knob follows
// the pointer.
Item {
    id: slider

    required property var window
    // 0 to 1.
    property real value: 0.5
    signal moved(real value)

    readonly property real trackX: 25
    readonly property real trackWidth: 70
    readonly property real knobWidth: 16
    readonly property color ink: window.looksActive ? Look.subtitle : Look.glyphInactive

    width: 117
    height: Look.control
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: "Font Size"

    function set(to) {
        slider.moved(Math.max(0, Math.min(1, to)));
    }
    Keys.onLeftPressed: (event) => { set(value - 0.1); event.accepted = true; }
    Keys.onRightPressed: (event) => { set(value + 0.1); event.accepted = true; }
    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Minus) { set(value - 0.1); event.accepted = true; }
        else if (event.key === Qt.Key_Plus || event.key === Qt.Key_Equal) { set(value + 0.1); event.accepted = true; }
        else if (event.key === Qt.Key_Home) { set(0); event.accepted = true; }
        else if (event.key === Qt.Key_End) { set(1); event.accepted = true; }
    }

    Label {
        x: 11
        anchors.verticalCenter: parent.verticalCenter
        text: "A"
        font.pixelSize: 9
        font.weight: 500
        color: Qt.alpha(slider.ink, 0.78)
        MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: slider.set(slider.value - 0.1) }
    }
    Rectangle {
        x: slider.trackX
        anchors.verticalCenter: parent.verticalCenter
        width: slider.trackWidth
        height: 4
        radius: 2
        color: Look.track
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24)
        Rectangle {
            visible: slider.value > 0.001
            width: knob.x - slider.trackX + slider.knobWidth / 2
            height: parent.height
            radius: 2
            color: slider.window.looksActive ? Look.trackFilledActive : Look.trackFilled
        }
    }
    Rectangle {
        id: knob
        x: slider.trackX + slider.value * (slider.trackWidth - slider.knobWidth)
        anchors.verticalCenter: parent.verticalCenter
        width: slider.knobWidth
        height: 12
        radius: 6
        color: Look.knob
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : (Look.dark ? 0 : 0.5)
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Look.dark ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(0, 0, 0, 0.35))
            : "#12000000"
    }
    Rectangle {
        visible: slider.activeFocus
        x: knob.x - 2
        y: knob.y - 2
        width: knob.width + 4
        height: knob.height + 4
        radius: height / 2
        color: "transparent"
        border.width: 2
        border.color: Theme.accent.bg
    }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: (wheel) => {
            if (wheel.angleDelta.y !== 0) {
                slider.set(slider.value + (wheel.angleDelta.y > 0 ? 0.08 : -0.08));
                wheel.accepted = true;
            }
        }
    }
    MouseArea {
        x: slider.trackX - 4
        width: slider.trackWidth + 8
        height: parent.height
        function at(mouseX) {
            slider.set((mouseX - 4 - slider.knobWidth / 2) / (slider.trackWidth - slider.knobWidth));
        }
        onPressed: (mouse) => at(mouse.x)
        onPositionChanged: (mouse) => { if (pressed) at(mouse.x); }
    }
    Label {
        x: 101
        anchors.verticalCenter: parent.verticalCenter
        text: "A"
        font.pixelSize: 13
        font.weight: 500
        color: Qt.alpha(slider.ink, 0.78)
        MouseArea { anchors.fill: parent; anchors.margins: -5; onClicked: slider.set(slider.value + 0.1) }
    }
}
