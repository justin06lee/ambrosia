import QtQuick
import QtQuick.Effects
import Ambrosia

// Sidebar Annotations Options panel, pixel-matched to macOS 26 Preview's
// PVSidebarAnnotationsParams.nib (280×102 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property bool limitLines: true
    property string lineCount: "3"

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color chkFill: limitLines
        ? (activeControls ? (Theme.dark ? "#067eff" : "#0078f9") : (Theme.dark ? "#3e3e3e" : "#cbcbcb"))
        : (Theme.dark ? "#343434" : "#d5d5d5")
    readonly property color chkMark: activeControls ? "#ffffff" : (Theme.dark ? "#dfdfdf" : "#212121")
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#c8c8c8"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    function open() {
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 280
        height: 102
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        MouseArea { anchors.fill: parent; onClicked: {} }

        // "Show" checkbox (x=20, y=16, 16×16) + label (x=42, y=16)
        Item {
            x: 20
            y: 16
            width: 58
            height: 16

            Rectangle {
                width: 16
                height: 16
                radius: 4.5
                color: sheet.chkFill

                Canvas {
                    anchors.fill: parent
                    visible: sheet.limitLines
                    property color ink: sheet.chkMark
                    onInkChanged: requestPaint()
                    onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = ink;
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
                text: "Show"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.limitLines = !sheet.limitLines
            }
        }

        // Outer-rim numeric field (83.5-1=82.5, 12-1=11, 36+2=38, 24+2=26, radius=7)
        Rectangle {
            x: 82.5
            y: 11
            width: 38
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                text: sheet.lineCount
                onTextChanged: sheet.lineCount = text
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: TextInput.AlignVCenter
                clip: true
            }
        }

        // "lines of note content" (NSTextField x=125.5 + 2pt = 127.5, y=16)
        Text {
            x: 127.5
            y: 16
            height: 16
            text: "lines of note content"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        // Status note when unchecked (x=65.5, y=66)
        Text {
            visible: !sheet.limitLines && !sheet.matchNib
            x: 65.5
            y: 66
            height: 16
            text: "Showing all note content"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
    }

    Keys.onEscapePressed: dismiss()
}
