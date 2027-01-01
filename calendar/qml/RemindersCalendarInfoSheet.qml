import QtQuick
import QtQuick.Effects
import Ambrosia

// Scheduled Reminders Calendar Get Info sheet, pixel-matched to macOS 27.3 Calendar's
// RemindersCalendarInspector.nib (525×145 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 525
    implicitHeight: 145

    property string headingText: matchNib ? "<<do not localize>>" : qsTr("Scheduled Reminders")
    signal openRemindersRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color defaultFill: activeControls ? "#017aff" : ctrlFill
    readonly property color defaultPressed: activeControls ? "#0066d6" : ctrlPressed
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color defaultInk: activeControls ? "#ffffff" : btnInk

    function open(title) {
        headingText = title || qsTr("Scheduled Reminders");
        visible = true;
    }

    function dismiss() {
        visible = false;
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
        width: 525
        height: 145
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 64×64 icon slot (20, 20)
        Canvas {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 64
            height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath();
                c.roundedRect(3, 8, 22, 11, 3, 3);
                c.fill();
                c.beginPath();
                c.roundedRect(3, 12, 58, 42, 4, 4);
                c.fill();
                const g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8");
                g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath();
                c.roundedRect(3, 17, 58, 39, 4, 4);
                c.fill();
            }
        }

        // Bold 14pt heading (91, 20.5, 414×17)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 91
            y: 20.5
            width: 414
            height: 17
            text: sheet.headingText
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 14 })
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // 11pt description (104, 45, 400×14)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 104
            y: 45
            width: 400
            height: 14
            text: qsTr("This calendar automatically displays scheduled reminders.")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            verticalAlignment: Text.AlignVCenter
        }

        // Open Reminders… button (20, 101, 135×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 101
            width: 135
            height: 24
            radius: 7
            color: openArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.matchNib ? "Open Reminders..." : qsTr("Open Reminders…")
                color: sheet.btnInk
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: openArea
                anchors.fill: parent
                onClicked: {
                    sheet.dismiss();
                    sheet.openRemindersRequested();
                }
            }
        }

        // OK button (433, 101, 72×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 433
            y: 101
            width: 72
            height: 24
            radius: 7
            color: okArea.pressed ? sheet.defaultPressed : sheet.defaultFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: sheet.defaultInk
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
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
