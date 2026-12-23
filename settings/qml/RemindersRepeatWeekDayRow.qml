// RemindersRepeatWeekDayRow — macOS 27.3 TTRMCustomRepeatWeekAndDayView-view-227x24
// Reminders custom recurrence ordinal + weekday selector pair ("first", "Sunday").
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 227
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var ordinals: ["first", "second", "third", "fourth", "fifth", "last"]
    property var weekdays: ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    property int ordinalIndex: 0
    property int weekdayIndex: 0
    signal changed(int ordinalIndex, int weekdayIndex)

    onDarkChanged: {
        ordChev.requestPaint()
        dayChev.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Ordinal popup ("first")
    Rectangle {
        x: 0; y: 0; width: 92; height: 24; radius: 6
        color: ordArea.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.ordinals[root.ordinalIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        Canvas {
            id: ordChev
            x: parent.width - 17; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.5); ctx.lineTo(5.5, 1.5); ctx.lineTo(8.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 7.5); ctx.lineTo(5.5, 10.5); ctx.lineTo(8.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: ordArea
            anchors.fill: parent
            onClicked: {
                root.ordinalIndex = (root.ordinalIndex + 1) % root.ordinals.length
                root.changed(root.ordinalIndex, root.weekdayIndex)
            }
        }
    }

    // Weekday popup ("Sunday")
    Rectangle {
        x: 100; y: 0; width: 127; height: 24; radius: 6
        color: dayArea.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.weekdays[root.weekdayIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        Canvas {
            id: dayChev
            x: parent.width - 17; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.5); ctx.lineTo(5.5, 1.5); ctx.lineTo(8.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 7.5); ctx.lineTo(5.5, 10.5); ctx.lineTo(8.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: dayArea
            anchors.fill: parent
            onClicked: {
                root.weekdayIndex = (root.weekdayIndex + 1) % root.weekdays.length
                root.changed(root.ordinalIndex, root.weekdayIndex)
            }
        }
    }
}
