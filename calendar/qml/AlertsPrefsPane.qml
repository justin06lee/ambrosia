import QtQuick
import Ambrosia

// Calendar Settings Alerts preference pane, pixel-matched to macOS 27.3
// Calendar's PreferencesPanel.nib Alerts tab (537×391 pt).
Rectangle {
    id: root

    implicitWidth: 537
    implicitHeight: 391
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property string accountLabel: ""
    property string eventsAlert: ""
    property string allDayAlert: ""
    property bool thisComputerOnly: true
    property string birthdaysAlert: ""
    property bool timeToLeave: false
    property bool showSharedMessages: false
    property bool showInvitationMessages: false

    signal helpClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color cbInk: dark ? "#e3e3e3" : "#343434"
    readonly property color cardFill: dark ? "#2b2929" : "#f8f8f8"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color cardCtrlFill: dark ? "#3e3c3c" : "#e8e8e8"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color cardCheckOnFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#dcdcdc")
    readonly property color checkOnFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

    component CalPopup: Rectangle {
        property string label: ""
        property bool inCard: false
        signal clicked()
        width: 181; height: 24; radius: 7
        color: inCard ? root.cardCtrlFill : root.ctrlFill

        Text {
            visible: parent.label.length > 0
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    component CalCheck: Item {
        property bool checked: false
        property bool inCard: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: parent.checked ? (parent.inCard ? root.cardCheckOnFill : root.checkOnFill) : root.checkOffFill

            Canvas {
                visible: parent.parent.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.cbInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    Text { x: 111; y: 24.5; width: 90; height: 16; text: "Account:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    CalPopup { x: 209; y: 20; label: root.accountLabel }

    // Default alerts card (x=20, y=64, w=497, h=134, r=10)
    Rectangle {
        x: 20; y: 64; width: 497; height: 134; radius: 10
        color: root.cardFill

        Text { x: 81; y: 24.5; width: 118; height: 16; text: "Events:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
        CalPopup { x: 207; y: 20; inCard: true; label: root.eventsAlert }

        Text { x: 81; y: 58.5; width: 118; height: 16; text: "All Day Events:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
        CalPopup { x: 207; y: 54; inCard: true; label: root.allDayAlert }

        CalCheck {
            x: 98; y: 98; width: 320; inCard: true
            checked: root.thisComputerOnly
            label: "Use these default alerts on only this computer"
            onToggled: root.thisComputerOnly = !root.thisComputerOnly
        }
    }

    Text { x: 101; y: 222.5; width: 118; height: 16; text: "Birthdays:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    CalPopup { x: 227; y: 218; label: root.birthdaysAlert }

    CalCheck { x: 36; y: 254; width: 150; checked: root.timeToLeave; label: "Time to Leave"; onToggled: root.timeToLeave = !root.timeToLeave }
    Text {
        x: 36; y: 275.5; width: root.dark ? 485 : 469
        text: "Calendar uses your location, locations of upcoming events, and traffic conditions to tell\nyou when you need to leave to arrive on time at your destination. You will not receive\nalerts for events with destinations that take more than three hours to reach."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
    }

    CalCheck { x: 36; y: 333; width: 390; checked: root.showSharedMessages; label: "Show shared calendar messages in Notification Center"; onToggled: root.showSharedMessages = !root.showSharedMessages }
    CalCheck { x: 36; y: 355; width: 350; checked: root.showInvitationMessages; label: "Show invitation messages in Notification Center"; onToggled: root.showInvitationMessages = !root.showInvitationMessages }

    // Help button (x=493, y=347, 24×24, r=12)
    Rectangle {
        x: 493; y: 347; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
