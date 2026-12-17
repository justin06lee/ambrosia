import QtQuick
import Ambrosia

// Calendar Settings Advanced preference pane, pixel-matched to macOS 26
// Calendar's PreferencesPanel.nib Advanced tab (537×330 pt).
Rectangle {
    id: root

    implicitWidth: 537
    implicitHeight: 330
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool naturalLanguage: false
    property bool timeZoneSupport: false
    property bool eventsInYearView: false
    property bool showWeekNumbers: false
    property bool showInviteeDeclines: false
    property bool openInSeparateWindows: false
    property bool askBeforeSending: false
    property bool canRemoveRecents: false

    signal removeRecentsClicked()
    signal helpClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color disCtrlFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disCtrlInk: Theme.dark ? "#6d6d6d" : "#a1a1a1"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#484848" : "#dbdbdb"
    readonly property color checkOnTick: Theme.dark ? "#dedede" : "#3a3a3a"
    readonly property color dividerColor: Theme.dark ? "#393939" : "#dddddd"

    component AdvCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 36; width: 481; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.checkOnFill : root.checkOffFill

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

    AdvCheck { y: 20; label: "Create using Natural Language"; checked: root.naturalLanguage; onToggled: root.naturalLanguage = !root.naturalLanguage }
    Rectangle { x: 36; y: 51.5; width: 481; height: 1; color: root.dividerColor }

    AdvCheck { y: 69; label: "Turn on time zone support"; checked: root.timeZoneSupport; onToggled: root.timeZoneSupport = !root.timeZoneSupport }
    Rectangle { x: 36; y: 100.5; width: 481; height: 1; color: root.dividerColor }

    AdvCheck { y: 118; label: "Show events in year view"; checked: root.eventsInYearView; onToggled: root.eventsInYearView = !root.eventsInYearView }
    AdvCheck { y: 140; label: "Show week numbers"; checked: root.showWeekNumbers; onToggled: root.showWeekNumbers = !root.showWeekNumbers }
    AdvCheck { y: 162; label: "Show invitee declines"; checked: root.showInviteeDeclines; onToggled: root.showInviteeDeclines = !root.showInviteeDeclines }
    Rectangle { x: 36; y: 193.5; width: 481; height: 1; color: root.dividerColor }

    AdvCheck { y: 211; label: "Open events in separate windows"; checked: root.openInSeparateWindows; onToggled: root.openInSeparateWindows = !root.openInSeparateWindows }
    AdvCheck { y: 233; label: "Ask before sending changes to events"; checked: root.askBeforeSending; onToggled: root.askBeforeSending = !root.askBeforeSending }
    Rectangle { x: 36; y: 264.5; width: 481; height: 1; color: root.dividerColor }

    Rectangle {
        x: 36; y: 286; width: 280.5; height: 24; radius: 6
        color: root.canRemoveRecents ? root.ctrlFill : root.disCtrlFill
        Text {
            anchors.centerIn: parent
            text: "Remove all recent locations and attendees"
            color: root.canRemoveRecents ? root.ctrlInk : root.disCtrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canRemoveRecents
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.removeRecentsClicked()
        }
    }

    Rectangle {
        x: 493; y: 286; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
