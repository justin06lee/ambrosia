// DateFormatterInspectorPane — Date & Time formatter inspector pane (macOS 27.3 QCDateFormatterUI.nib 300×432).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 432
    width: 300
    height: 432
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool customTimeZone: false
    property int timeZoneIndex: 0
    property int dateStyleIndex: 0
    property int timeStyleIndex: 0
    property string formatPattern: ""
    property var timeZones: ["Item", "UTC", "America/New_York", "America/Los_Angeles", "Europe/London", "Asia/Tokyo"]
    property var formatStyles: ["Custom", "Short", "Medium", "Long", "Full"]

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkLabelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color boxUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color boxChecked: dark ? "#444242" : "#dadada"
    readonly property color checkInk: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupInk: dark ? "#e0e0e0" : "#242424"
    readonly property color dividerInk: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"

    // Custom Time Zone checkbox (sz=1)
    Item {
        x: 17
        y: 18
        width: 127
        height: 18

        Rectangle {
            x: 0
            y: 2
            width: 14
            height: 14
            radius: 4
            color: root.customTimeZone ? root.boxChecked : root.boxUnchecked

            Canvas {
                id: tzCheck
                anchors.fill: parent
                visible: root.customTimeZone
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.6, 4.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18
            y: 2
            height: 14
            text: "Custom Time Zone:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.checkLabelInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.customTimeZone = !root.customTimeZone
        }
    }

    // Time Zone PopUpButton (sz=1, rendered height 20 at y=18)
    Rectangle {
        x: 148
        y: 18
        width: 135
        height: 20
        radius: 5
        color: root.popupFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.timeZones[root.timeZoneIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popupInk
        }

        Canvas {
            id: tzChevron
            x: parent.width - 15
            y: 5
            width: 8
            height: 10
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popupInk
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 3.8); ctx.lineTo(4, 1.3); ctx.lineTo(6.5, 3.8)
                ctx.moveTo(1.5, 6.2); ctx.lineTo(4, 8.7); ctx.lineTo(6.5, 6.2)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.timeZoneIndex = (root.timeZoneIndex + 1) % root.timeZones.length
        }
    }

    // Separator
    Rectangle {
        x: 12
        y: 42.5
        width: 276
        height: 1
        color: root.dividerInk
    }

    // Date Formatting Style:
    Text {
        x: 19
        y: 64
        width: 125
        height: 14
        text: "Date Formatting Style:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 148
        y: 62
        width: 135
        height: 20
        radius: 5
        color: root.popupFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.formatStyles[root.dateStyleIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popupInk
        }

        Canvas {
            id: dateChevron
            x: parent.width - 15
            y: 5
            width: 8
            height: 10
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popupInk
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 3.8); ctx.lineTo(4, 1.3); ctx.lineTo(6.5, 3.8)
                ctx.moveTo(1.5, 6.2); ctx.lineTo(4, 8.7); ctx.lineTo(6.5, 6.2)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.dateStyleIndex = (root.dateStyleIndex + 1) % root.formatStyles.length
        }
    }

    // Time Formatting Style:
    Text {
        x: 19
        y: 89
        width: 125
        height: 14
        text: "Time Formatting Style:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 148
        y: 87
        width: 135
        height: 20
        radius: 5
        color: root.popupFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.formatStyles[root.timeStyleIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popupInk
        }

        Canvas {
            id: timeChevron
            x: parent.width - 15
            y: 5
            width: 8
            height: 10
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popupInk
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 3.8); ctx.lineTo(4, 1.3); ctx.lineTo(6.5, 3.8)
                ctx.moveTo(1.5, 6.2); ctx.lineTo(4, 8.7); ctx.lineTo(6.5, 6.2)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.timeStyleIndex = (root.timeStyleIndex + 1) % root.formatStyles.length
        }
    }

    // Format Pattern header
    Text {
        x: 28
        y: 122
        width: 86
        height: 14
        text: "Format Pattern"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // Format Pattern group card
    Rectangle {
        x: 17
        y: 134
        width: 266
        height: 282
        radius: 10
        color: root.cardFill

        // Pattern input field
        Rectangle {
            x: 13
            y: 13
            width: 236
            height: 21
            radius: 5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                text: root.formatPattern
                onTextChanged: root.formatPattern = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelInk
                verticalAlignment: TextInput.AlignVCenter
                clip: true
            }
        }

        // 20-row ICU pattern legend
        Repeater {
            model: [
                ["G", "Era designator (Text)"],
                ["y", "Year (Number)"],
                ["M", "Month in year (Text and Number)"],
                ["d", "Day in month (Number)"],
                ["h", "Hour in am/pm (1~12) (Number)"],
                ["H", "Hour in day (0~23) (Number)"],
                ["m", "Minute in hour (Number)"],
                ["s", "Second in minute (Number)"],
                ["S", "Millisecond (Number)"],
                ["E", "Day in week (Text)"],
                ["D", "Day in year (Number)"],
                ["F", "Day of week in month (Number)"],
                ["w", "Week in year (Number)"],
                ["W", "Week in month (Number)"],
                ["a", "AM/PM marker (Text)"],
                ["k", "Hour in day (1~24) (Number)"],
                ["K", "Hour in am/pm (0~11) (Number)"],
                ["Z", "Time zone (Text)"],
                ["'", "Escape for text"],
                ["''", "Single quote"]
            ]

            delegate: Item {
                x: 13
                y: 41 + index * 11
                width: 238
                height: 11

                Text {
                    x: 0
                    y: 0
                    height: 11
                    text: modelData[0]
                    font.family: Theme.uiFont
                    font.pixelSize: 9
                    color: "#515151"
                    verticalAlignment: Text.AlignVCenter
                }

                Text {
                    x: 28
                    y: 0
                    height: 11
                    text: modelData[1]
                    font.family: Theme.uiFont
                    font.pixelSize: 9
                    color: "#515151"
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
