import QtQuick
import Ambrosia

// Calendar Settings Alerts preference pane, pixel-matched to macOS 26
// Calendar's PreferencesPanel.nib Alerts tab (537×407 pt).
Rectangle {
    id: root

    implicitWidth: 537
    implicitHeight: 407
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string accountLabel: ""
    property string eventsAlert: ""
    property string allDayAlert: ""
    property bool thisComputerOnly: true
    property string birthdaysAlert: ""
    property bool timeToLeave: false
    property bool showSharedMessages: false
    property bool showInvitationMessages: false

    signal helpClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color cardFill: Theme.dark ? "#282828" : "#f0f0f0"
    readonly property color ctrlFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color cardCtrlFill: Theme.dark ? "#3f3f3f" : "#e1e1e1"
    readonly property color ctrlInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"
    readonly property color checkOffFill: Theme.dark ? "#3d3d3d" : "#e3e3e3"
    readonly property color cardCheckOnFill: Theme.dark ? "#4f4f4f" : "#d5d5d5"
    readonly property color checkOnFill: Theme.dark ? "#484848" : "#dbdbdb"
    readonly property color checkOnTick: Theme.dark ? "#dedede" : "#3a3a3a"

    component CalPopup: Rectangle {
        property string label: ""
        property bool inCard: false
        signal clicked()
        width: 181; height: 24; radius: 6
        color: inCard ? root.cardCtrlFill : root.ctrlFill

        Text {
            visible: parent.label.length > 0
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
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
            x: 22; y: 0; height: 16
            text: parent.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    Text { x: 110; y: 24; width: 90; height: 16; text: "Account:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    CalPopup { x: 209; y: 20; label: root.accountLabel }

    // Default alerts card (x=20, y=64, w=497, h=134, r=10)
    Rectangle {
        x: 20; y: 64; width: 497; height: 134; radius: 10
        color: root.cardFill

        Text { x: 80; y: 24; width: 118; height: 16; text: "Events:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
        CalPopup { x: 207; y: 20; inCard: true; label: root.eventsAlert }

        Text { x: 80; y: 58; width: 118; height: 16; text: "All Day Events:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
        CalPopup { x: 207; y: 54; inCard: true; label: root.allDayAlert }

        CalCheck {
            x: 98; y: 98; width: 320; inCard: true
            checked: root.thisComputerOnly
            label: "Use these default alerts on only this computer"
            onToggled: root.thisComputerOnly = !root.thisComputerOnly
        }
    }

    Text { x: 100; y: 222; width: 118; height: 16; text: "Birthdays:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    CalPopup { x: 227; y: 218; label: root.birthdaysAlert }

    CalCheck { x: 36; y: 254; width: 150; checked: root.timeToLeave; label: "Time to Leave"; onToggled: root.timeToLeave = !root.timeToLeave }
    Text {
        x: 36; y: 276; width: 466
        text: "Calendar uses your location, locations of upcoming events, and traffic conditions to tell\nyou when you need to leave to arrive on time at your destination. You will not receive\nalerts for events with destinations that take more than three hours to reach."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        lineHeight: 1.15
    }

    CalCheck { x: 36; y: 341; width: 390; checked: root.showSharedMessages; label: "Show shared calendar messages in Notification Center"; onToggled: root.showSharedMessages = !root.showSharedMessages }
    CalCheck { x: 36; y: 371; width: 350; checked: root.showInvitationMessages; label: "Show invitation messages in Notification Center"; onToggled: root.showInvitationMessages = !root.showInvitationMessages }

    // Help button (x=493, y=363, 24×24, r=12)
    Rectangle {
        x: 493; y: 363; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
