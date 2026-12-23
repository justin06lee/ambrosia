import QtQuick
import Ambrosia

// Photos Parallax Settings sheet (IPXParallaxSettingsWindowController-win-452x127, 452x127pt).
// Measured against macOS 27.3 Golden Gate Photos IPXParallaxSettingsWindowController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 452
    implicitHeight: 127
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string method: "Pan"
    property real travel: 0.1
    property string travelPercent: "100%"
    property bool moveOverlays: true

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkText: dark ? "#e0e0e0" : "#242424"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color trackFill: dark ? "#393838" : "#e6e6e6"
    readonly property color activeTrackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color checkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color checkChecked: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 63
        y: 24
        width: 54.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Method:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 123.5
        y: 20
        width: 250.5
        height: 24
        radius: 6
        color: root.popupFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.method
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: methodChevron
            x: 230
            y: 5
            width: 12
            height: 14
            property color col: root.controlText
            onColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = col;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2);
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 73.5
        y: 57
        width: 44
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Travel:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // Horizontal slider with macOS 26 pill thumb
    Item {
        id: travelSlider
        x: 123.5
        y: 56
        width: 250.5
        height: 20

        Rectangle {
            x: 0
            y: 7
            width: parent.width
            height: 6
            radius: 3
            color: root.trackFill

            Rectangle {
                visible: root.travel > 0
                x: 0
                y: 0
                width: Math.max(6, (parent.width - 25) * root.travel + 12.5)
                height: 6
                radius: 3
                color: root.activeTrackFill
            }
        }

        Rectangle {
            x: (parent.width - width) * root.travel
            y: 2
            width: 20
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(e) { root.travel = Math.max(0, Math.min(1, (e.x - 12.5) / (width - 25))) }
            onPositionChanged: function(e) { if (pressed) root.travel = Math.max(0, Math.min(1, (e.x - 12.5) / (width - 25))) }
        }
    }

    Text {
        x: 380
        y: 59
        width: 33.5
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.travelPercent
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    Rectangle {
        x: 123.5
        y: 91
        width: 16
        height: 16
        radius: 4.5
        color: root.moveOverlays ? root.checkChecked : root.checkUnchecked

        Canvas {
            id: overlayCheck
            anchors.fill: parent
            visible: root.moveOverlays
            property color glyphColor: root.checkGlyph
            onGlyphColorChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = glyphColor;
                ctx.lineWidth = 1.9;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.0, 8.2);
                ctx.lineTo(6.8, 11.2);
                ctx.lineTo(12.2, 4.8);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 146
        y: 91
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Move overlays with photo/video"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.checkText
    }

    MouseArea {
        x: 123.5
        y: 89
        width: 220
        height: 20
        onClicked: root.moveOverlays = !root.moveOverlays
    }
}
