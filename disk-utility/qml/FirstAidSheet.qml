import QtQuick
import Ambrosia

// Disk Utility First Aid progress / completion sheet, pixel-matched to
// macOS 27.3 Golden Gate Disk Utility (475×142 pt collapsed, 475×260 pt with Details).
Item {
    id: root

    property bool dark: Theme.dark
    property string diskName: "Disk"
    property string diskKind: "image"
    property real progress: 0.0
    property bool done: false
    property bool showDetails: false
    property string statusText: done ? "First Aid process is complete. Click Done to continue." : "Checking file system…"
    property string detailsLog: ""

    signal cancelled()
    signal finished()

    implicitWidth: 475
    implicitHeight: showDetails ? 260 : 142

    readonly property color ground: dark ? "#2b2828" : "#ffffff"
    readonly property color headingInk: dark ? "#e2e2e2" : "#2c2c2c"
    readonly property color ink: dark ? "#e2e2e2" : "#2c2c2c"
    readonly property color trackBg: dark ? "#3f3e3e" : "#f2f2f2"
    readonly property color trackRim: dark ? "#474645" : "#e3e3e3"
    readonly property color fillBg: "#007aff"
    readonly property color chevronInk: dark ? "#a09f9e" : "#8b8b8b"
    readonly property color btnBg: done ? "#007aff" : (dark ? "#3e3b3b" : "#efefef")
    readonly property color btnPressed: done ? "#0066d6" : (dark ? "#4c4948" : "#dcdcdc")
    readonly property color btnInk: done ? "#ffffff" : (dark ? "#e4e4e4" : "#282828")

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: root.ground
        border.width: root.dark ? 1 : 0
        border.color: "#454242"

        DiskIcon {
            x: 20
            y: 20
            kind: root.diskKind
        }

        // Green checkmark completion badge at bottom-right of disk icon
        Rectangle {
            visible: root.done
            x: 53
            y: 53
            width: 28
            height: 28
            radius: 14
            color: "#00c800"
            border.width: 0.5
            border.color: Qt.rgba(0, 0, 0, 0.15)
            Canvas {
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = "#ffffff";
                    ctx.lineWidth = 2.6;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(7.5, 14.5);
                    ctx.lineTo(12.0, 19.5);
                    ctx.lineTo(20.5, 9.0);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 92
            y: 20
            width: parent.width - 112
            text: "Running First Aid on \u201c" + root.diskName + "\u201d"
            textFormat: Text.PlainText
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            elide: Text.ElideRight
        }

        // Progress bar (92, 50, 363×8 pt, r=4)
        Rectangle {
            x: 92
            y: 50
            width: 363
            height: 8
            radius: 4
            color: root.trackBg
            border.width: 0.5
            border.color: root.trackRim
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: root.progress > 0 ? Math.max(4, parent.width * Math.min(1, root.progress)) : (root.done ? 4 : 0)
                height: parent.height
                radius: 4
                color: root.fillBg
            }
        }

        // Status line ("First Aid process is complete. Click Done to continue.", x=92, y=72, 11pt)
        Text {
            x: 92
            y: 72
            width: parent.width - 112
            text: root.statusText
            textFormat: Text.PlainText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            elide: Text.ElideRight
        }

        // Disclosure chevron + "Show Details" (x=21, y=102)
        Item {
            x: 21
            y: 102
            width: 110
            height: 18
            Canvas {
                x: 0
                y: 2.5
                width: 12
                height: 12
                property bool exp: root.showDetails
                property color s: root.chevronInk
                onExpChanged: requestPaint()
                onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = s;
                    c.lineWidth = 1.5;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    if (exp) {
                        c.moveTo(2.5, 4.0); c.lineTo(6.0, 8.0); c.lineTo(9.5, 4.0);
                    } else {
                        c.moveTo(4.0, 2.5); c.lineTo(8.0, 6.0); c.lineTo(4.0, 9.5);
                    }
                    c.stroke();
                }
            }
            Text {
                x: 20
                y: 1
                text: root.showDetails ? "Hide Details" : "Show Details"
                textFormat: Text.PlainText
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 11
            }
            MouseArea { anchors.fill: parent; onClicked: root.showDetails = !root.showDetails }
        }

        // Expandable details log
        Rectangle {
            visible: root.showDetails
            x: 20
            y: 126
            width: parent.width - 40
            height: 82
            radius: 6
            color: root.dark ? "#191919" : "#ffffff"
            border.width: 1
            border.color: root.dark ? "#363332" : "#e8e8e8"
            Flickable {
                anchors.fill: parent
                anchors.margins: 6
                clip: true
                contentWidth: width
                contentHeight: logTxt.implicitHeight
                Text {
                    id: logTxt
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: root.detailsLog
                    color: root.ink
                    font.family: Theme.monoFont
                    font.pixelSize: 11
                }
            }
        }

        // Done / Cancel button (385, 98, 70×24 pt, r=6)
        Rectangle {
            x: 385
            y: root.showDetails ? 216 : 98
            width: 70
            height: 24
            radius: 6
            color: actionMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: root.done ? "Done" : "Cancel"
                textFormat: Text.PlainText
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }
            MouseArea {
                id: actionMa
                anchors.fill: parent
                onClicked: root.done ? root.finished() : root.cancelled()
            }
        }
    }
}
