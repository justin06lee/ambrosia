import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 514
    implicitHeight: 391
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string timeText: "4:01 AM"
    property bool isPm: false
    property var repeatDays: [false, false, false, false, false, false, false]
    property string alarmLabel: "Alarm"
    property string soundName: matchNib ? "" : "Radial"
    property bool snoozeEnabled: true
    property var snoozeOptions: matchNib ? ["Item 1"] : ["5 minutes", "9 minutes", "15 minutes"]
    property int snoozeIndex: 0

    signal deleteClicked()
    signal cancelClicked()
    signal saveClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color timeBoxBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color timeTextColor: dark ? "#dedede" : "#262626"
    readonly property color segTrackBg: dark ? "#353333" : "#ebebeb"
    readonly property color segActiveBg: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"
    readonly property color chevronColor: dark ? "#dcdcdc" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Time display box (170, 32, 174.5, 51)
    Rectangle {
        x: 170
        y: 32
        width: 174.5
        height: 51
        radius: 10
        color: root.timeBoxBg

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 2
            text: root.timeText
            font.family: Theme.uiFont
            font.pixelSize: 41
            font.weight: Font.Light
            color: root.timeTextColor
        }
    }

    // AM / PM segmented control (170, 87, 174.5, 24)
    Rectangle {
        x: 170
        y: 87
        width: 174.5
        height: 24
        radius: 6
        color: root.segTrackBg

        Rectangle {
            x: root.isPm ? 87 : 0
            y: 0
            width: root.isPm ? 87.5 : 87
            height: 24
            radius: 6
            color: root.segActiveBg
        }

        Item {
            x: 0; y: 0; width: 87; height: 24
            Text {
                anchors.centerIn: parent
                text: "AM"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.primaryText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.isPm = false
            }
        }

        Item {
            x: 87; y: 0; width: 87.5; height: 24
            Text {
                anchors.centerIn: parent
                text: "PM"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.primaryText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.isPm = true
            }
        }
    }

    // Repeat row
    Text {
        x: 111.5
        y: 150
        width: 50.5
        height: 16
        text: "Repeat:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Repeater {
        model: ["S", "M", "T", "W", "T", "F", "S"]
        delegate: Rectangle {
            required property int index
            required property string modelData
            x: 170 + index * 32
            y: 143
            width: 30
            height: 30
            radius: 15
            color: root.repeatDays[index] ? root.segActiveBg : (dayMa.pressed ? root.btnPressedBg : root.btnBg)

            Text {
                anchors.centerIn: parent
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.controlText
            }
            MouseArea {
                id: dayMa
                anchors.fill: parent
                onClicked: {
                    var next = root.repeatDays.slice()
                    next[index] = !next[index]
                    root.repeatDays = next
                }
            }
        }
    }

    // Label row
    Text {
        x: 121
        y: 209
        width: 41
        height: 16
        text: "Label:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // AppKitTextField outer-1pt rim (169, 204, 224, 26)
    Canvas {
        id: labelFieldCanvas
        x: 169
        y: 204
        width: 224
        height: 26
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldBg
            ctx.beginPath()
            ctx.roundedRect(1, 1, width - 2, height - 2, 6, 6)
            ctx.fill()
            ctx.strokeStyle = root.fieldRim
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 6.5, 6.5)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { labelFieldCanvas.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    TextInput {
        x: 174
        y: 209
        width: 214
        height: 16
        text: root.alarmLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
        clip: true
        onTextEdited: root.alarmLabel = text
    }

    // Sound row
    Text {
        x: 115
        y: 239
        width: 47
        height: 16
        text: "Sound:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        visible: root.soundName.length > 0
        x: 170
        y: 239
        width: 222
        height: 16
        text: root.soundName
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.controlText
    }

    // Snooze checkbox (170, 267, 67, 16)
    Item {
        x: 170
        y: 267
        width: 72
        height: 16

        Rectangle {
            x: 0
            y: 1
            width: 14
            height: 14
            radius: 3.5
            color: root.snoozeEnabled ? root.chkOnBg : root.chkOffBg

            Canvas {
                id: snoozeCheck
                anchors.fill: parent
                visible: root.snoozeEnabled
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.chkGlyph
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { snoozeCheck.requestPaint() }
                }
                Component.onCompleted: requestPaint()
            }
        }

        Text {
            x: 20
            y: 0
            height: 16
            text: "Snooze"
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.snoozeEnabled = !root.snoozeEnabled
        }
    }

    // Snooze Duration row
    Text {
        x: 54
        y: 295
        width: 108
        height: 16
        text: "Snooze Duration:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 170
        y: 291
        width: 86
        height: 24
        radius: 6
        color: popMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            x: 10
            y: 0
            width: parent.width - 26
            height: parent.height
            text: root.snoozeOptions[root.snoozeIndex] || ""
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: popChev
            x: parent.width - 18
            y: 6
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.8); ctx.lineTo(9, 4.5)
                ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.2); ctx.lineTo(9, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { popChev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: root.snoozeIndex = (root.snoozeIndex + 1) % root.snoozeOptions.length
        }
    }

    // Footer action buttons
    Rectangle {
        x: 20
        y: 347
        width: 63.5
        height: 24
        radius: 6
        color: delMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Delete"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: delMa
            anchors.fill: parent
            onClicked: root.deleteClicked()
        }
    }

    Rectangle {
        x: 350
        y: 347
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 428
        y: 347
        width: 66
        height: 24
        radius: 6
        color: saveMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: saveMa
            anchors.fill: parent
            onClicked: root.saveClicked()
        }
    }
}
