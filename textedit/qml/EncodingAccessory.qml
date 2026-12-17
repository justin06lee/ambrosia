import QtQuick
import Ambrosia

// TextEdit Open/Save Plain Text Encoding accessory view, pixel-matched to
// macOS 26 TextEdit's EncodingAccessory.nib (462×60 pt).
Rectangle {
    id: root

    property bool activeControls: true
    property string selectedEncoding: "Unicode (UTF-8)"
    property var encodings: [
        "Automatic", "Unicode (UTF-8)", "Unicode (UTF-16)",
        "Western (Mac OS Roman)", "Western (ISO Latin 1)", "Western (Windows Latin 1)"
    ]
    property string optionLabel: "If no extension is provided, use “.txt”."
    property bool optionChecked: false

    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color chkOnFill: activeControls
        ? (Theme.dark ? "#067eff" : "#0078f9")
        : (Theme.dark ? "#3e3e3e" : "#cbcbcb")
    readonly property color chkOffFill: Theme.dark ? "#343434" : "#d5d5d5"
    readonly property color chkMark: activeControls ? "#ffffff" : (Theme.dark ? "#dfdfdf" : "#212121")
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    width: 462
    height: 60
    color: Theme.dark ? "#1e1e1e" : "#ececec"

    // "Plain Text Encoding:" (x=22, y=8, w=122, h=16)
    Text {
        x: 22; y: 8; width: 122; height: 16
        text: "Plain Text Encoding:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Encoding popup (x=152, y=4, w=288, h=24, radius=6)
    Rectangle {
        x: 152; y: 4; width: 288; height: 24; radius: 6
        color: popA.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 10; width: parent.width - 28; height: parent.height
            text: root.selectedEncoding
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 17.5; y: 7; width: 8; height: 10
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d"); c.clearRect(0, 0, width, height);
                c.strokeStyle = ink; c.lineWidth = 1.3; c.lineCap = "round"; c.lineJoin = "round";
                c.beginPath();
                c.moveTo(1.2, 3.6); c.lineTo(4.0, 1.0); c.lineTo(6.8, 3.6);
                c.moveTo(1.2, 6.4); c.lineTo(4.0, 9.0); c.lineTo(6.8, 6.4);
                c.stroke();
            }
        }

        MouseArea {
            id: popA; anchors.fill: parent
            onClicked: {
                const i = root.encodings.indexOf(root.selectedEncoding);
                root.selectedEncoding = root.encodings[(i + 1) % root.encodings.length];
            }
        }
    }

    // Option checkbox (x=152, y=36, 16×16)
    Item {
        x: 152; y: 36; width: 288; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.optionChecked ? root.chkOnFill : root.chkOffFill
            Canvas {
                anchors.fill: parent; visible: root.optionChecked
                property color ink: root.chkMark
                onInkChanged: requestPaint(); onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"); c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: root.optionLabel
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: root.optionChecked = !root.optionChecked }
    }
}
