import QtQuick
import Ambrosia

// TextEdit Print Panel Accessory view, pixel-matched to macOS 26 TextEdit's
// PrintPanelAccessory.nib (406×49 pt).
Rectangle {
    id: root

    property bool activeControls: true
    property bool printHeaderAndFooter: false
    property bool rewrapToFitPage: false
    property bool showRewrap: false

    readonly property color chkOnFill: activeControls
        ? (Theme.dark ? "#067eff" : "#0078f9")
        : (Theme.dark ? "#3e3e3e" : "#cbcbcb")
    readonly property color chkOffFill: Theme.dark ? "#343434" : "#d5d5d5"
    readonly property color chkMark: activeControls ? "#ffffff" : (Theme.dark ? "#dfdfdf" : "#212121")
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    width: 406
    height: 49
    color: Theme.dark ? "#1e1e1e" : "#ececec"

    // "Print header and footer" (x=108.5, y=5, 16×16)
    Item {
        x: 108.5; y: 5; width: 200; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.printHeaderAndFooter ? root.chkOnFill : root.chkOffFill
            Canvas {
                anchors.fill: parent; visible: root.printHeaderAndFooter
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
            text: "Print header and footer"
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: root.printHeaderAndFooter = !root.printHeaderAndFooter }
    }

    // "Rewrap contents to fit page" (x=108.5, y=27, 16×16)
    Item {
        visible: root.showRewrap
        x: 108.5; y: 27; width: 220; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.rewrapToFitPage ? root.chkOnFill : root.chkOffFill
            Canvas {
                anchors.fill: parent; visible: root.rewrapToFitPage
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
            text: "Rewrap contents to fit page"
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: root.rewrapToFitPage = !root.rewrapToFitPage }
    }
}
