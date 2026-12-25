import QtQuick
import Ambrosia

// Calendar Settings General preference pane, pixel-matched to macOS 27.3
// Calendar's PreferencesPanel.nib General tab (629×525 pt).
Rectangle {
    id: root

    implicitWidth: 629
    implicitHeight: 525
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string defaultApp: "Calendar"
    property string daysPerWeek: "7"
    property string startWeekOn: "Sunday"
    property bool startWeekEnabled: true
    property string scrollWeekBy: "Week"
    property string dayStartsAt: "08:00"
    property string dayEndsAt: "18:00"
    property string hoursShown: "12"
    property string defaultDuration: "1 hour"
    property string defaultCalendar: "Home"
    property bool showBirthdays: false
    property bool showHolidays: false
    property bool showAlternate: false
    property string alternateCalendar: ""

    signal helpClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color cbInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color disCtrlFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disCtrlInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color dividerColor: dark ? "#474646" : "#eaeaea"

    component GenPopup: Rectangle {
        property string label: ""
        property bool active: true
        signal clicked()
        width: 181; height: 24; radius: 7
        color: active ? root.ctrlFill : root.disCtrlFill

        Text {
            visible: parent.label.length > 0
            x: 12; y: 0.5; width: parent.width - 30; height: 24
            text: parent.label
            color: parent.active ? root.ctrlInk : root.disCtrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 4.5; width: 12; height: 15
            property color ink: parent.active ? root.ctrlInk : root.disCtrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0)
                ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: parent.active
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.clicked()
        }
    }

    component GenCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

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
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.cbInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    // Group 1: Week & app defaults
    Text { x: 155.5; y: 24.5; width: 134; height: 16; text: "Default calendar app:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    GenPopup { x: 297.5; y: 20; label: root.defaultApp }

    Text { x: 193; y: 57.5; width: 96.5; height: 16; text: "Days per week:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    GenPopup { x: 297.5; y: 53; label: root.daysPerWeek }

    Text { x: 198; y: 90.5; width: 91.5; height: 16; text: "Start week on:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    GenPopup { x: 297.5; y: 86; label: root.startWeekOn; active: root.startWeekEnabled }

    Text { x: 149; y: 120.5; width: 140.5; height: 16; text: "Scroll in week view by:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    GenPopup { x: 297.5; y: 116; label: root.scrollWeekBy }

    Rectangle { x: 36; y: 159.5; width: 557; height: 1; color: root.dividerColor }

    // Group 2: Day hours & event duration
    Text { x: 204.5; y: 185.5; width: 85; height: 16; text: "Day starts at:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    GenPopup { x: 297.5; y: 181; label: root.dayStartsAt }

    Text { x: 210; y: 218.5; width: 79.5; height: 16; text: "Day ends at:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    GenPopup { x: 297.5; y: 214; label: root.dayEndsAt }

    Text { x: 248.5; y: 251.5; width: 41; height: 16; text: "Show:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    GenPopup { x: 297.5; y: 247; width: 63.5; label: root.hoursShown }
    Text { x: 368; y: 251.5; width: 100; height: 16; text: "hours at a time"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }

    Text { x: 147; y: 284.5; width: 142.5; height: 16; text: "Default event duration:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    GenPopup { x: 297.5; y: 280; label: root.defaultDuration }

    Rectangle { x: 36; y: 323.5; width: 557; height: 1; color: root.dividerColor }

    // Group 3: Default Calendar
    Text { x: 180; y: 349.5; width: 109.5; height: 16; text: "Default Calendar:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    GenPopup { x: 297.5; y: 345; label: root.defaultCalendar }

    Rectangle { x: 36; y: 388.5; width: 557; height: 1; color: root.dividerColor }

    // Group 4: Built-in calendars
    GenCheck { x: 36; y: 406; width: 200; label: "Show Birthdays calendar"; checked: root.showBirthdays; onToggled: root.showBirthdays = !root.showBirthdays }
    GenCheck { x: 36; y: 428; width: 200; label: "Show Holidays calendar"; checked: root.showHolidays; onToggled: root.showHolidays = !root.showHolidays }

    Rectangle { x: 36; y: 459.5; width: 557; height: 1; color: root.dividerColor }

    // Group 5: Alternate calendar + Help
    GenCheck { x: 36; y: 485; width: 175; label: "Show alternate calendar:"; checked: root.showAlternate; onToggled: root.showAlternate = !root.showAlternate }
    GenPopup { x: 216.5; y: 481; label: root.alternateCalendar }

    Rectangle {
        x: 585; y: 481; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "?"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 15 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
