import QtQuick
import Ambrosia

// Calendar Account Availability weekly hours sheet, pixel-matched to macOS 27.3
// Calendar's PreferencesPanel.nib Availability panel (377×265 pt).
Rectangle {
    id: root

    implicitWidth: 377
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool showSteppers: dark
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

    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e3e3e3" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383737" : "#eaeaea"
    readonly property color stepDiv: dark ? "#585757" : "#c4c4c4"
    readonly property color accentBlue: "#017aff"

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
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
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

    Text {
        x: 20; y: 20.5
        text: "Availability:"
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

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
                        if (!ctx) return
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
                x: 18; y: 0; height: 14
                text: root.dayLabels[index] || ""
                color: root.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }
        }
    }

    // 7 time range picker rows (y = 43 + index * 25)
    Repeater {
        model: 7
        Item {
            x: 173.5; y: 43 + index * 25; width: 184; height: 21

            Rectangle {
                x: 0; y: 0; width: 56.5; height: 21; radius: 5
                color: root.fieldFill
                border.width: root.dark ? 0 : 1
                border.color: root.fieldBorder
                Text {
                    x: 0; y: -0.5; width: parent.width - 2.5; height: parent.height
                    text: root.startTime; color: root.labelInk
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 })
                    horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }
            }
            TimeStepper { visible: root.showSteppers; x: 59.5; y: 0.5 }

            Text {
                x: 86.5; y: -0.5; height: 21; text: "to"; color: root.headingInk
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 })
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 107.5; y: 0; width: 56; height: 21; radius: 5
                color: root.fieldFill
                border.width: root.dark ? 0 : 1
                border.color: root.fieldBorder
                Text {
                    x: 0; y: -0.5; width: parent.width - 2.5; height: parent.height
                    text: root.endTime; color: root.labelInk
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 })
                    horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }
            }
            TimeStepper { visible: root.showSteppers; x: 166.5; y: 0.5 }
        }
    }

    // Small Cancel & OK buttons (y=225, w=72, h=20, r=5)
    Rectangle {
        x: 205; y: 225; width: 72; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5
            text: "Cancel"; color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 285; y: 225; width: 72; height: 20; radius: 5
        color: root.activeControls ? root.accentBlue : root.ctrlFill
        Text {
            anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5
            text: "OK"; color: root.activeControls ? "#ffffff" : root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
