import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar operation progress sheet, pixel-matched to macOS 27.3 Calendar's
// OperationPanel.nib (535×158 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 535
    implicitHeight: 158

    property string operationName: matchNib ? "Operation name (do not localize)" : "Updating Calendars…"
    property string statusText: matchNib ? "Status (Do not localize)" : ""
    property real progress: 0.0
    property var onCancel: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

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
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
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
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold 13pt operation name (20, 20.5, 495×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20.5
            width: 495
            height: 16
            text: sheet.operationName
            textFormat: Text.PlainText
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // 11pt status text (20, 44, 495×14)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 44
            width: 495
            height: 14
            text: sheet.statusText
            color: sheet.labelInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Progress bar (20, 84, 495×8, r=4, nested 0.5pt rim)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 84
            width: 495
            height: 8
            radius: 4
            color: sheet.dark ? "#454444" : "#e5e5e5"

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.dark ? "#3b3a3a" : "#f3f3f3"
            }

            Rectangle {
                anchors.left: parent.left
                y: 0
                width: Math.max(4, Math.round(495 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8
                radius: 4
                color: sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
            }
        }

        // Cancel button (443, 114, 72×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 443
            y: 114
            width: 72
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
