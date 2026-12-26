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

    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color chkOnFill: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkMark: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color chkInk: dark ? "#e3e3e3" : "#343434"

    implicitWidth: 462
    implicitHeight: 60
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    // "Plain Text Encoding:" (x=22, y=8.5, w=122, h=16)
    Text {
        x: 22; y: 8.5; width: 122; height: 16
        text: "Plain Text Encoding:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Encoding popup (x=152, y=4, w=288, h=24, radius=7)
    Rectangle {
        x: 152; y: 4; width: 288; height: 24; radius: 7
        color: popA.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 12; y: 0.5; width: parent.width - 30; height: parent.height
            text: root.selectedEncoding
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 18.0; y: 6.5; width: 9; height: 11
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                c.strokeStyle = ink; c.lineWidth = 1.45; c.lineCap = "round"; c.lineJoin = "round";
                c.beginPath();
                c.moveTo(1.7, 3.8); c.lineTo(4.5, 1.1); c.lineTo(7.3, 3.8);
                c.moveTo(1.7, 7.2); c.lineTo(4.5, 9.9); c.lineTo(7.3, 7.2);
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
                    const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                }
            }
        }
        Text {
            x: 22; y: 0.5; height: 16
            text: root.optionLabel
            color: root.chkInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: root.optionChecked = !root.optionChecked }
    }
}
