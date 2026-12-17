import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar operation progress sheet, pixel-matched to macOS 26 Calendar's
// OperationPanel.nib (535×158 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string operationName: "Operation name (do not localize)"
    property string statusText: "Status (Do not localize)"
    property real progress: 0.0
    property var onCancel: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    function open(opName, status, cb) {
        operationName = opName || "Updating Calendars…";
        statusText = status || "";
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
        width: 535
        height: 158
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold 13pt operation name (20, 20, 495×16)
        Text {
            x: 20
            y: 20
            width: 495
            height: 16
            text: sheet.operationName
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // 11pt status text (20, 44, 495×14)
        Text {
            x: 20
            y: 44
            width: 495
            height: 14
            text: sheet.statusText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Progress bar (20, 84, 495×8, r=4, 0.5pt rim)
        Rectangle {
            x: 20
            y: 84
            width: 495
            height: 8
            radius: 4
            color: Theme.dark ? "#303030" : "#dedede"
            border.width: 0.5
            border.color: Theme.dark ? "#383838" : "#cecece"

            Rectangle {
                x: 0
                y: 0
                width: Math.max(4, Math.round(495 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8
                radius: 4
                color: sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
            }
        }

        // Cancel button (443, 114, 72×24, r=6)
        Rectangle {
            x: 443
            y: 114
            width: 72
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
