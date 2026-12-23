import QtQuick
import Ambrosia

// Contacts text encoding file-panel accessory, pixel-matched to macOS 27.3
// Contacts.app's ABEncodingAccessory.nib (349×34 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string encodingText: "DO NOT LOCALIZE"
    property var encodings: ["Automatic", "Unicode (UTF-8)", "Western (Mac OS Roman)", "Western (ISO Latin 1)"]
    signal encodingChanged(string encoding)

    implicitWidth: 349
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color labelInk: dark ? "#fbfbfb" : "#242424"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // Right-aligned 13pt "Text Encoding:" (17, 8, 93.5×16)
    Text {
        x: 17; y: 8; width: 93.5; height: 16
        text: "Text Encoding:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Regular popup (114.5, 4, 214.5×24, r=7)
    Rectangle {
        x: 114.5; y: 4; width: 214.5; height: 24; radius: 7
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 12; y: 0; width: parent.width - 34; height: parent.height
            text: root.encodingText
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 20; y: 6; width: 12; height: 12
            property color ink: root.ctrlInk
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
                c.moveTo(3.2, 4.5); c.lineTo(6.0, 1.8); c.lineTo(8.8, 4.5);
                c.moveTo(3.2, 7.5); c.lineTo(6.0, 10.2); c.lineTo(8.8, 7.5);
                c.stroke();
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                const i = root.encodings.indexOf(root.encodingText);
                const next = root.encodings[(i + 1) % root.encodings.length];
                root.encodingText = next;
                root.encodingChanged(next);
            }
        }
    }
}
