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
    property string statusText: done ? qsTr("First Aid process is complete. Click Done to continue.") : qsTr("Checking file system…")
    property string detailsLog: ""

    signal cancelled()
    signal finished()

    implicitWidth: 475
    implicitHeight: showDetails ? 260 : 142

    readonly property color ground: dark ? "#2b2828" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#262626"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color trackBg: dark ? "#3f3e3e" : "#f2f2f2"
    readonly property color trackRim: dark ? "#464545" : "#e5e5e5"
    readonly property color fillBg: Theme.accent.bg
    readonly property color chevronInk: dark ? "#888888" : "#8b8b8b"
    readonly property color btnBg: done ? Theme.accent.bg : (dark ? "#3e3b3b" : "#efefef")
    readonly property color btnPressed: done ? Theme.accent.pressed : (dark ? "#4c4949" : "#dcdcdc")
    readonly property color btnInk: done ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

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
            x: 53.5
            y: 53
            width: 29
            height: 29
            radius: 14.5
            color: "#00c800"
            border.width: 0.5
            border.color: Qt.rgba(0, 0, 0, 0.15)
            Canvas {
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = "#ffffff";
                    ctx.lineWidth = 2.6;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(7.5, 15.0);
                    ctx.lineTo(12.2, 20.0);
                    ctx.lineTo(21.2, 9.2);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 92
            y: 20.5
            width: parent.width - 112
            text: qsTr("Running First Aid on “%1”").arg(root.diskName)
            textFormat: Text.PlainText
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            elide: Text.ElideRight
        }

        // Progress bar (92, 50, 363×8 pt, r=4)
        Rectangle {
            x: 92
            y: 50
            width: 363
            height: 8
            radius: 4
            color: root.trackRim
            clip: true

            Rectangle {
                x: 0.5
                y: 0.5
                width: parent.width - 1
                height: parent.height - 1
                radius: 3.5
                color: root.trackBg
            }

            Rectangle {
                x: 0
                y: 0
                width: root.progress > 0 ? Math.max(4, parent.width * Math.min(1, root.progress)) : (root.done ? 4 : 0)
                height: parent.height
                radius: 4
                color: root.fillBg
            }
        }

        // Status line ("First Aid process is complete. Click Done to continue.", x=92, y=72.5, 11pt)
        Text {
            x: 92
            y: 72.5
            width: parent.width - 112
            text: root.statusText
            textFormat: Text.PlainText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            elide: Text.ElideRight
        }

        // Disclosure chevron + "Show Details" (x=21, y=102)
        Item {
            x: 21
            y: 102
            width: 110
            height: 18
            Canvas {
                x: 0.5
                y: 1.5
                width: 10
                height: 11
                property bool exp: root.showDetails
                property color s: root.chevronInk
                onExpChanged: requestPaint()
                onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = s;
                    c.lineWidth = 1.4;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    if (exp) {
                        c.moveTo(2.0, 3.6); c.lineTo(5.0, 7.2); c.lineTo(8.0, 3.6);
                    } else {
                        c.moveTo(3.2, 2.0); c.lineTo(6.8, 5.5); c.lineTo(3.2, 9.0);
                    }
                    c.stroke();
                }
            }
            Text {
                x: 20
                y: 0.5
                text: root.showDetails ? qsTr("Hide Details") : qsTr("Show Details")
                textFormat: Text.PlainText
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.letterSpacing: Theme.trackingFor(11, text)
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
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
                    font.weight: Font.Normal
                    font.variableAxes: ({ "opsz": 11 })
                    renderType: Text.NativeRendering
                }
            }
        }

        // Done / Cancel button (385, 98, 70×24 pt, r=6.5)
        Rectangle {
            x: 385
            y: root.showDetails ? 216 : 98
            width: 70
            height: 24
            radius: 6.5
            color: actionMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: root.done ? qsTr("Done") : qsTr("Cancel")
                textFormat: Text.PlainText
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: root.done ? Font.Medium : Font.Normal
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: actionMa
                anchors.fill: parent
                onClicked: root.done ? root.finished() : root.cancelled()
            }
        }
    }
}
