import QtQuick
import Ambrosia

// Calendar Settings Advanced preference pane, pixel-matched to macOS 27.3
// Calendar's PreferencesPanel.nib Advanced tab (537×330 pt).
Rectangle {
    id: root

    implicitWidth: 537
    implicitHeight: 330
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool naturalLanguage: false
    property bool timeZoneSupport: false
    property bool eventsInYearView: false
    property bool showWeekNumbers: false
    property bool showInviteeDeclines: false
    property bool openInSeparateWindows: false
    property bool askBeforeSending: true
    property bool canRemoveRecents: false

    signal removeRecentsClicked()
    signal helpClicked()

    readonly property color labelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color disCtrlFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disCtrlInk: dark ? "#6d6d6d" : "#b8b8b8"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#434141" : "#dbdbdb")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color dividerColor: dark ? "#3f3d3d" : "#e5e5e5"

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
        x: 36; y: 286; width: 280.5; height: 24; radius: 7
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
