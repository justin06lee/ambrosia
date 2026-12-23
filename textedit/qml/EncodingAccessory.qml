import QtQuick
import Ambrosia

// TextEdit Open/Save Plain Text Encoding accessory view, pixel-matched to
// macOS 27.3 TextEdit's EncodingAccessory.nib (462×64 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    property string selectedEncoding: "Unicode (UTF-8)"
    property var encodings: [
        "Automatic", "Unicode (UTF-8)", "Unicode (UTF-16)",
        "Western (Mac OS Roman)", "Western (ISO Latin 1)", "Western (Windows Latin 1)"
    ]
    property string optionLabel: "If no extension is provided, use “.txt”."
    property bool optionChecked: false

    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#454343" : "#dcdcdc"
    readonly property color chkOnFill: activeControls
        ? (dark ? "#067eff" : "#0078f9")
        : (dark ? "#434141" : "#dbdbdb")
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"

    implicitWidth: 462
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    // "Plain Text Encoding:" (x=22, y=12, w=122, h=16)
    Text {
        x: 22; y: 12; width: 122; height: 16
        text: "Plain Text Encoding:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Encoding popup (x=152, y=8, w=288, h=24, radius=7)
    Rectangle {
        x: 152; y: 8; width: 288; height: 24; radius: 7
        color: popA.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 12; width: parent.width - 30; height: parent.height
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
                const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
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

    // Option checkbox (x=152, y=40, 16×16)
    Item {
        x: 152; y: 40; width: 288; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.optionChecked ? root.chkOnFill : root.chkOffFill
            Canvas {
                anchors.fill: parent; visible: root.optionChecked
                property color ink: root.chkMark
                onInkChanged: requestPaint(); onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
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
