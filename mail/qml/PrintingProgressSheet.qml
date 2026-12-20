import QtQuick
import QtQuick.Effects
import Ambrosia

// Printing progress sheet, pixel-matched to macOS 27.3 Mail's
// PrintingProgressPanel.nib (310×88 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string statusText: "Generating content to print…"
    property real progress: 0.0
    property var onCancel: null

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#3b3a3a" : "#efefef")
        : (Theme.dark ? "#3b3a3a" : "#efefef")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color accentBlue: Theme.dark ? "#0d7eff" : "#0078fb"
    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color btnInk: Theme.dark ? "#e5e5e5" : "#303030"

    function open(text, cb) {
        statusText = text || "Generating content to print…";
        progress = 0.0;
        onCancel = cb || null;
        visible = true;
    }

    function dismiss() {
        const cb = onCancel;
        visible = false;
        onCancel = null;
        if (cb)
            cb();
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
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
        width: 310
        height: 88
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Status label (20, 20, 270×16)
        Text {
            x: 20
            y: 20
            width: 270
            height: 16
            text: sheet.statusText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Progress bar (20, 52, 196×8, r=4, 0.5pt rim)
        Rectangle {
            x: 20
            y: 52
            width: 196
            height: 8
            radius: 4
            color: Theme.dark ? "#3b3a3a" : "#f3f3f3"
            border.width: 0.5
            border.color: Theme.dark ? "#454444" : "#e5e5e5"

            Rectangle {
                x: 0
                y: 0
                width: Math.max(4, Math.round(196 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8
                radius: 4
                color: sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
            }
        }

        // Cancel button (224, 44, 66×24, r=6)
        Rectangle {
            x: 224
            y: 44
            width: 66
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
