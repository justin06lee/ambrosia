import QtQuick
import Ambrosia

// Exchange Quota Limits pane, pixel-matched to macOS 27.3 Mail's
// EWSQuota.nib (511×356 pt).
Rectangle {
    id: pane

    property bool activeControls: true
    property bool matchNib: false
    property string progressText: "progress... <noloc>"
    property bool canShowMessages: false
    property var rows: []
    property int selectedRow: -1
    signal showMessagesRequested(int row)

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#3b3a3a" : "#efefef")
        : (Theme.dark ? "#3b3a3a" : "#efefef")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color disabledBtnFill: Theme.dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disabledBtnInk: Theme.dark ? "#6f6e6e" : "#9a9a9a"
    readonly property color tableBorder: Theme.dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerBottom: Theme.dark ? "#393939" : "#e5e5e5"
    readonly property color headerBottomSub: Theme.dark ? "#343434" : "#eaeaea"
    readonly property color headerTick: Theme.dark ? "#414141" : "#e5e5e5"
    readonly property color rowEven: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: Theme.dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color accentBlue: Theme.dark ? "#0d7eff" : "#0078fb"
    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color btnInk: Theme.dark ? "#e5e5e5" : "#303030"

    width: 511
    height: 356
    color: ground

    // 3-column zebra table (17, 17, 477×295)
    Rectangle {
        x: 17
        y: 17
        width: 477
        height: 295
        color: pane.rowEven
        border.width: 1
        border.color: pane.tableBorder
        clip: true

        // Header bar (28pt tall)
        Rectangle {
            x: 1
            y: 1
            z: 2
            width: parent.width - 2
            height: 28
            color: pane.headerBg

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

            // Column ticks at global x = 321, 409.5 (relative to x=18: 303, 391.5)
            Repeater {
                model: [303, 391.5]
                Rectangle {
                    required property real modelData
                    x: modelData
                    y: 7
                    width: 1
                    height: 14
                    color: pane.headerTick
                }
            }

            Text { x: 10; y: 0; width: 290; height: 27; text: "Mailbox"; color: pane.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
            Text { x: 308; y: 0; width: 78; height: 27; text: "Messages"; color: pane.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
            Text { x: 396; y: 0; width: 78; height: 27; text: "Size"; color: pane.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
        }

        // 16pt alternating zebra rows (y=29 .. 294)
        Item {
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true

            Repeater {
                model: 17
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 16
                    width: parent.width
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

    // Bottom progress caption (39, 323, 344×14, 11pt)
    Text {
        x: 39
        y: 323
        width: 344
        height: 14
        text: pane.progressText
        color: pane.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Small Show Messages button (389.5, 320, 104.5×20, r=5)
    Rectangle {
        x: 389.5
        y: 320
        width: 104.5
        height: 20
        radius: 5
        color: !pane.canShowMessages
            ? pane.disabledBtnFill
            : (showArea.pressed ? pane.ctrlPressed : pane.ctrlFill)

        Text {
            anchors.centerIn: parent
            text: "Show Messages"
            color: pane.canShowMessages ? pane.btnInk : pane.disabledBtnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: showArea
            anchors.fill: parent
            enabled: pane.canShowMessages && pane.selectedRow >= 0
            onClicked: pane.showMessagesRequested(pane.selectedRow)
        }
    }
}
