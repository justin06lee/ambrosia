import QtQuick
import Ambrosia

// Calendar Account Availability weekly hours sheet, pixel-matched to macOS 26
// Calendar's PreferencesPanel.nib Availability panel (377×265 pt).
Rectangle {
    id: root

    implicitWidth: 377
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var dayLabels: [
        "<<do not localize>>", "<<do not localize>>", "<<do not localize>>",
        "<<do not localize>>", "<<do not localize>>", "<<do not localize>>",
        "<<do not localize>>"
    ]
    property var dayEnabled: [false, false, false, true, false, false, false]
    property string startTime: "1:00 AM"
    property string endTime: "11:00 AM"

    signal cancelled()
    signal accepted()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color ctrlInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"
    readonly property color checkOffFill: Theme.dark ? "#3d3d3d" : "#e3e3e3"
    readonly property color checkOnFill: Theme.dark ? "#484848" : "#dbdbdb"
    readonly property color checkOnTick: Theme.dark ? "#dedede" : "#3a3a3a"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#2d2d2d" : "#e7e7e7"
    readonly property color stepDiv: Theme.dark ? "#5b5b5b" : "#cdcdcd"

    component TimeStepper: Rectangle {
        width: 17; height: 20; radius: 5
        color: root.ctrlFill
        Rectangle { x: 2; y: 9.5; width: 13; height: 1; color: root.stepDiv }
        Canvas {
            anchors.fill: parent
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.8, 6.2); ctx.lineTo(8.5, 3.5); ctx.lineTo(11.2, 6.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(5.8, 13.8); ctx.lineTo(8.5, 16.5); ctx.lineTo(11.2, 13.8)
                ctx.stroke()
            }
        }
    }

    Text { x: 20; y: 20; text: "Availability:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }

    // 7 weekday checkboxes (y = 44 + i*21)
    Repeater {
        model: 7
        Item {
            x: 20; y: 44 + index * 21; width: 145; height: 14
            Rectangle {
                width: 14; height: 14; radius: 4
                color: root.dayEnabled[index] ? root.checkOnFill : root.checkOffFill
                Canvas {
                    visible: root.dayEnabled[index]
                    anchors.fill: parent
                    property color tick: root.checkOnTick
                    onTickChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.strokeStyle = tick
                        ctx.lineWidth = 1.7
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(3.4, 7.2); ctx.lineTo(5.9, 9.9); ctx.lineTo(10.8, 4.1)
                        ctx.stroke()
                    }
                }
            }
            Text {
                x: 19; y: 0; height: 14
                text: root.dayLabels[index] || ""
                color: root.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // 7 time range picker rows (y = 43, 67.5, 92.5, 117.5, 142.5, 167.5, 192)
    Repeater {
        model: 7
        Item {
            x: 173.5; y: index === 0 ? 42.5 : (42.5 + index * 25); width: 184; height: 22

            Rectangle {
                x: 0; y: 0; width: 56.5; height: 21.5; radius: 5
                color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
                Text { anchors.fill: parent; anchors.rightMargin: 4; text: root.startTime; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
            }
            TimeStepper { x: 59.5; y: 0.5 }

            Text { x: 86; y: 0; height: 21.5; text: "to"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

            Rectangle {
                x: 107.5; y: 0; width: 56; height: 21.5; radius: 5
                color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
                Text { anchors.fill: parent; anchors.rightMargin: 4; text: root.endTime; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
            }
            TimeStepper { x: 166.5; y: 0.5 }
        }
    }

    // Small Cancel & OK buttons (y=225, w=72, h=20, r=5)
    Rectangle {
        x: 205; y: 225; width: 72; height: 20; radius: 5
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 285; y: 225; width: 72; height: 20; radius: 5
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
