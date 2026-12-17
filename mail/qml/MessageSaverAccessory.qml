import QtQuick
import Ambrosia

// Save Message format accessory, pixel-matched to macOS 26 Mail's
// MessageSaver.nib (342×83 pt).
Rectangle {
    id: accessory

    property bool activeControls: true
    property bool matchNib: false
    property bool includeAttachments: false
    property string selectedFormat: "Rich Text Format"
    property var formatOptions: [
        "Raw Message Source",
        "Rich Text Format",
        "Plain Text"
    ]

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color checkOnFill: activeControls
        ? accentBlue
        : (Theme.dark ? "#3e3e3e" : "#cbcbcb")
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#d5d5d5"
    readonly property color checkGlyph: activeControls
        ? "#ffffff"
        : (Theme.dark ? "#dfdfdf" : "#212121")
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    width: 342
    height: 83
    color: ground

    // Row 1: Include Attachments checkbox (20, 20, 150×16)
    Item {
        x: 20
        y: 20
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
                property bool dark: Theme.dark
                property bool act: accessory.activeControls
                onDarkChanged: requestPaint()
                onActChanged: requestPaint()
                onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = accessory.checkGlyph;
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
            color: accessory.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: accessory.includeAttachments = !accessory.includeAttachments
        }
    }

    // Row 2: Format: label (20, 45.5, 48×16) + Popup (75, 41.5, 247×24, r=6)
    Text {
        x: 20
        y: 45.5
        width: 48
        height: 16
        text: "Format:"
        color: accessory.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 75
        y: 41.5
        width: 247
        height: 24
        radius: 6
        color: popArea.pressed ? accessory.ctrlPressed : accessory.ctrlFill

        Text {
            x: 11
            y: 0
            width: parent.width - 30
            height: parent.height
            text: accessory.selectedFormat
            color: accessory.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20
            y: 6
            width: 12
            height: 12
            property bool dark: Theme.dark
            onDarkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                c.strokeStyle = accessory.btnInk;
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
