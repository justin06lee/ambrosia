import QtQuick
import Ambrosia

// App Store settings checkbox with subtitle row, pixel-matched to macOS 27.3
// App Store.app's SettingsCheckbox.nib (61×32 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool checked: true
    property string titleText: "Check"
    property string subtitleText: "Subtitle"

    implicitWidth: 61
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: activeControls
        ? (dark ? "#0d7eff" : "#0078fb")
        : (dark ? "#424141" : "#dbdbdb")
    readonly property color checkGlyph: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color subInk: dark ? "#c8c8c8" : "#5c5c5c"

    // 16×16 checkbox (0, 0)
    Rectangle {
        x: 0; y: 0; width: 16; height: 16; radius: 4.5
        color: root.checked ? root.checkOnFill : root.checkOffFill
        Canvas {
            anchors.fill: parent
            visible: root.checked
            property color ink: root.checkGlyph
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink; c.lineWidth = 1.7;
                c.lineCap = "round"; c.lineJoin = "round";
                c.beginPath();
                c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8);
                c.stroke();
            }
        }
    }

    // 13pt title (22, 0)
    Text {
        x: 22; y: 0; height: 16
        text: root.titleText
        color: root.ink
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // 11pt subtitle (20, 18)
    Text {
        x: 20; y: 18; height: 14
        text: root.subtitleText
        color: root.subInk
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.checked = !root.checked
    }
}
