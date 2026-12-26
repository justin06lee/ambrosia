import QtQuick
import Ambrosia

// POP Account Messages on Server pane, pixel-matched to macOS 27.3 Mail's
// POPQuota.nib (511×356 pt).
Rectangle {
    id: pane

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property string selectedFilter: "All messages on POP server"
    property var filterOptions: [
        "All messages on POP server",
        "That have been removed from my Mac",
        "That have been downloaded to my Mac"
    ]
    property string progressText: "progress... <noloc>"
    property bool canRemove: false
    property var rows: []
    property int selectedRow: -1
    signal removeFromServerRequested(int row)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#464545" : "#dfdfdf"
    readonly property color disabledBtnFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disabledBtnInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerBottom: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerBottomSub: dark ? "#323232" : "#e8e8e8"
    readonly property color headerTick: dark ? "#444444" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color accentBlue: "#017aff"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color headerInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    implicitWidth: 511
    implicitHeight: 356
    width: implicitWidth
    height: implicitHeight
    color: ground

    // Top filter row: "Show Messages:" (15, 19, 92×14) + SmallPopUp (131, 16, 245×20)
    Text {
        x: 15
        y: 19
        width: 90
        height: 14
        text: "Show Messages:"
        color: pane.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 131
        y: 16
        width: 245
        height: 20
        radius: 5
        color: popArea.pressed ? pane.ctrlPressed : pane.ctrlFill

        Text {
            x: 10
            y: 0
            width: parent.width - 28
            height: parent.height
            text: pane.selectedFilter
            color: pane.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            property color ink: pane.btnInk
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
                c.moveTo(3.5, 4.7);
                c.lineTo(6.0, 2.2);
                c.lineTo(8.5, 4.7);
                c.moveTo(3.5, 7.3);
                c.lineTo(6.0, 9.8);
                c.lineTo(8.5, 7.3);
                c.stroke();
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                const idx = pane.filterOptions.indexOf(pane.selectedFilter);
                pane.selectedFilter = pane.filterOptions[(idx + 1) % pane.filterOptions.length];
            }
        }
    }

    // 5-column zebra table (17, 42, 477×270)
    Rectangle {
        x: 17
        y: 42
        width: 477
        height: 270
        color: pane.rowEven
        border.width: 1
        border.color: pane.tableBorder
        clip: true

        // Header bar (28pt tall)
        Rectangle {
            x: 1
            y: 1
            width: parent.width - 2
            height: 28
            z: 2
            color: pane.headerBg

            // Bottom hairline (1pt #393939 + 0.5pt blend #343434 in Dark)
            Rectangle {
                x: 0
                y: 27
                width: parent.width
                height: 1
                color: pane.headerBottom
            }
            Rectangle {
                x: 0
                y: 28
                width: parent.width
                height: 0.5
                color: pane.headerBottomSub
            }

            // Column ticks at global x = 49, 169.5, 295, 385.5, 475.5 (relative to x=18: 31, 151.5, 277, 367.5, 457.5)
            Repeater {
                model: [31, 151.5, 277, 367.5, 457.5]
                Rectangle {
                    required property real modelData
                    x: modelData
                    y: 7
                    width: 1
                    height: 14
                    color: pane.headerTick
                }
            }

            // Dot status column header
            Rectangle {
                x: 17
                y: 13
                width: 3
                height: 3
                radius: 1.5
                color: pane.headerInk
            }

            Text { x: 37; y: 0.5; width: 110; height: 27; text: "From"; color: pane.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Text { x: 158; y: 0.5; width: 115; height: 27; text: "Subject"; color: pane.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Text { x: 284; y: 0.5; width: 80; height: 27; text: "Date Received"; color: pane.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Text { x: 372; y: 0.5; width: 75; height: 27; text: "Size"; color: pane.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
        }

        // 16pt alternating zebra rows (y=29 .. 269)
        Item {
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true

            Repeater {
                model: 16
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 16
                    width: pane.dark ? parent.width : (parent.width - 16)
                    height: 16
                    color: index === pane.selectedRow
                        ? pane.accentBlue
                        : (index % 2 === 0 ? pane.rowEven : pane.rowOdd)

                    MouseArea {
                        anchors.fill: parent
                        enabled: index < pane.rows.length
                        onClicked: pane.selectedRow = index
                    }
                }
            }
        }
    }

    // Bottom progress caption (41.5, 323, 320×14, 11pt)
    Text {
        x: 41.5
        y: 323
        width: 320
        height: 14
        text: pane.progressText
        textFormat: Text.PlainText
        color: pane.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Small Remove From Server button (365, 320, 129×20, r=5)
    Rectangle {
        x: 365
        y: 320
        width: 129
        height: 20
        radius: 5
        color: !pane.canRemove
            ? pane.disabledBtnFill
            : (rmArea.pressed ? pane.ctrlPressed : pane.ctrlFill)

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Remove From Server"
            color: pane.canRemove ? pane.btnInk : pane.disabledBtnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: rmArea
            anchors.fill: parent
            enabled: pane.canRemove && pane.selectedRow >= 0
            onClicked: pane.removeFromServerRequested(pane.selectedRow)
        }
    }
}
