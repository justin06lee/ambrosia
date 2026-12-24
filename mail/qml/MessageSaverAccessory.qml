import QtQuick
import Ambrosia

// Save Message format accessory, pixel-matched to macOS 27.3 Mail's
// MessageSaver.nib (342×83 pt).
Rectangle {
    id: accessory

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool includeAttachments: false
    property string selectedFormat: "Rich Text Format"
    property var formatOptions: [
        "Raw Message Source",
        "Rich Text Format",
        "Plain Text"
    ]

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color checkOnFill: activeControls
        ? accentBlue
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkGlyph: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color chkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    implicitWidth: 342
    implicitHeight: 83
    width: implicitWidth
    height: implicitHeight
    color: ground

    // Row 1: Include Attachments checkbox (20, 15, 155×16)
    Item {
        x: 20
        y: 15
        width: 155
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: accessory.includeAttachments ? accessory.checkOnFill : accessory.checkOffFill

            Canvas {
                anchors.fill: parent
                visible: accessory.includeAttachments
                property color tick: accessory.checkGlyph
                onTickChanged: requestPaint()
                onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = tick;
                    c.lineWidth = 1.7;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.3);
                    c.lineTo(6.8, 11.2);
                    c.lineTo(12.0, 4.8);
                    c.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Include Attachments"
            color: accessory.chkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: accessory.includeAttachments = !accessory.includeAttachments
        }
    }

    // Row 2: Format: label (91, 39.5, 48×16) + Popup (145, 39, 177×24, r=6)
    Text {
        x: 90.5
        y: 39.5
        width: 48
        height: 16
        text: "Format:"
        color: accessory.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 145
        y: 39
        width: 177
        height: 24
        radius: 6
        color: popArea.pressed ? accessory.ctrlPressed : accessory.ctrlFill

        Text {
            x: 12
            y: 0
            width: parent.width - 30
            height: parent.height
            text: accessory.selectedFormat
            color: accessory.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20
            y: 6
            width: 12
            height: 12
            property color ink: accessory.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink;
                c.lineWidth = 1.35;
                c.lineCap = "round";
                c.lineJoin = "round";
                c.beginPath();
                c.moveTo(3.2, 4.5);
                c.lineTo(6.0, 1.8);
                c.lineTo(8.8, 4.5);
                c.moveTo(3.2, 7.5);
                c.lineTo(6.0, 10.2);
                c.lineTo(8.8, 7.5);
                c.stroke();
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                const idx = accessory.formatOptions.indexOf(accessory.selectedFormat);
                accessory.selectedFormat = accessory.formatOptions[(idx + 1) % accessory.formatOptions.length];
            }
        }
    }
}
