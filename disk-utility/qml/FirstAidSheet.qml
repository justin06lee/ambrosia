import QtQuick
import Ambrosia

// Disk Utility First Aid progress sheet (480x174 pt, measured offscreen
// from macOS 26 Disk Utility.app SUFirstAidSheet.nib).
Item {
    id: root

    property bool dark: false
    property string diskName: "Disk"
    property real progress: 0.0
    property bool showDetails: false
    property string detailsLog: ""

    signal cancelled()

    implicitWidth: 480
    implicitHeight: showDetails ? 284 : 174

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color headingInk: dark ? "#ffffff" : "#000000"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color trackBg: dark ? "#303030" : "#dedede"
    readonly property color fillBg: dark ? "#a8a8a8" : "#767676"
    readonly property color chevronInk: dark ? "#8e8e93" : "#767676"
    readonly property color btnBg: dark ? "#303030" : "#dadada"
    readonly property color btnPressed: dark ? "#404040" : "#c8c8c8"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 92; y: 20
            text: "Running First Aid on \"" + root.diskName + "\""
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            renderType: Text.NativeRendering
        }

        // Progress bar (92.5, 67, 366.5x8, r=4)
        Rectangle {
            x: 92.5; y: 67
            width: 366.5; height: 8
            radius: 4
            color: root.trackBg
            clip: true

            Rectangle {
                x: 0; y: 0
                width: Math.max(4, parent.width * Math.max(0, Math.min(1, root.progress)))
                height: parent.height
                radius: 4
                color: root.fillBg
            }
        }

        // Disclosure chevron + "Show Details"
        Item {
            x: 20; y: 88
            width: 110; height: 18
            Canvas {
                x: 0; y: 2; width: 13; height: 13
                property bool exp: root.showDetails
                property color s: root.chevronInk
                onExpChanged: requestPaint()
                onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = s;
                    c.lineWidth = 1.6;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    if (exp) {
                        c.moveTo(3, 4.5); c.lineTo(6.5, 8.5); c.lineTo(10, 4.5);
                    } else {
                        c.moveTo(4.5, 3); c.lineTo(8.5, 6.5); c.lineTo(4.5, 10);
                    }
                    c.stroke();
                }
            }
            Text {
                x: 23; y: 1
                text: root.showDetails ? "Hide Details" : "Show Details"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: root.showDetails = !root.showDetails }
        }

        // Expandable details log
        Rectangle {
            visible: root.showDetails
            x: 20; y: 113; width: 440; height: 110
            color: root.dark ? "#161616" : "#ffffff"
            border.width: 1; border.color: root.dark ? "#353535" : "#d4d4d4"
            Flickable {
                anchors.fill: parent; anchors.margins: 6; clip: true
                contentWidth: width; contentHeight: logTxt.implicitHeight
                Text {
                    id: logTxt; width: parent.width; wrapMode: Text.WordWrap
                    text: root.detailsLog; color: root.ink
                    font.family: Theme.monoFont; font.pixelSize: 11; renderType: Text.NativeRendering
                }
            }
        }

        // Cancel button (394, 130, 66x24, r=6)
        Rectangle {
            x: 394; y: root.showDetails ? 240 : 130
            width: 66; height: 24; radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }
    }
}
