import QtQuick
import Ambrosia

// Disk Utility image save accessory (Format + Encryption), pixel-matched to
// macOS 27.3 Disk Utility.app's SUImageSheetController.nib (370×64 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string formatText: ""
    property string encryptionText: ""
    property var formatOptions: ["read/write", "compressed", "read-only", "DVD/CD master"]
    property var encryptionOptions: ["none", "128-bit AES encryption (recommended)", "256-bit AES encryption (more secure, but slower)"]
    signal formatChanged(string format)
    signal encryptionChanged(string encryption)

    implicitWidth: 370
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color labelInk: dark ? "#fbfbfb" : "#242424"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // "Format:" (6, 10, 94×14, right-aligned 11pt)
    Text {
        x: 6; y: 10; width: 94; height: 14
        text: "Format:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Format small popup (106, 7, 256×20, r=5)
    Rectangle {
        x: 106; y: 7; width: 256; height: 20; radius: 5
        color: fmtMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            x: 10; y: 0; width: parent.width - 28; height: parent.height
            text: root.formatText
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
        Canvas {
            x: parent.width - 17; y: 5; width: 10; height: 10
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink;
                c.lineWidth = 1.25;
                c.lineCap = "round";
                c.lineJoin = "round";
                c.beginPath();
                c.moveTo(2.4, 3.8); c.lineTo(5.0, 1.3); c.lineTo(7.6, 3.8);
                c.moveTo(2.4, 6.2); c.lineTo(5.0, 8.7); c.lineTo(7.6, 6.2);
                c.stroke();
            }
        }
        MouseArea {
            id: fmtMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                const i = root.formatOptions.indexOf(root.formatText);
                const next = root.formatOptions[(i + 1) % root.formatOptions.length];
                root.formatText = next;
                root.formatChanged(next);
            }
        }
    }

    // "Encryption:" (6, 38, 94×14, right-aligned 11pt)
    Text {
        x: 6; y: 38; width: 94; height: 14
        text: "Encryption:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Encryption small popup (106, 35, 256×20, r=5)
    Rectangle {
        x: 106; y: 35; width: 256; height: 20; radius: 5
        color: encMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            x: 10; y: 0; width: parent.width - 28; height: parent.height
            text: root.encryptionText
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
        Canvas {
            x: parent.width - 17; y: 5; width: 10; height: 10
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink;
                c.lineWidth = 1.25;
                c.lineCap = "round";
                c.lineJoin = "round";
                c.beginPath();
                c.moveTo(2.4, 3.8); c.lineTo(5.0, 1.3); c.lineTo(7.6, 3.8);
                c.moveTo(2.4, 6.2); c.lineTo(5.0, 8.7); c.lineTo(7.6, 6.2);
                c.stroke();
            }
        }
        MouseArea {
            id: encMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                const i = root.encryptionOptions.indexOf(root.encryptionText);
                const next = root.encryptionOptions[(i + 1) % root.encryptionOptions.length];
                root.encryptionText = next;
                root.encryptionChanged(next);
            }
        }
    }
}
