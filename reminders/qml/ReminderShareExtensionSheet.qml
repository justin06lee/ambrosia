import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 468
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string appTitle: "Reminders"
    property string reminderBody: ""
    onReminderBodyChanged: if (bodyEdit.text !== reminderBody) bodyEdit.text = reminderBody
    property string reminderNotes: ""
    onReminderNotesChanged: if (notesInput.text !== reminderNotes) notesInput.text = reminderNotes
    property var lists: matchNib ? ["Item 1"] : ["Reminders", "Work", "Personal"]
    property int selectedListIndex: 0

    signal infoClicked()
    signal cancelClicked()
    signal addClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"
    readonly property color iconColor: dark ? "#9c9b9b" : "#707070"
    readonly property color chevronColor: dark ? "#dcdcdc" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Header bar (y=0..39.5)
    Text {
        x: 216
        y: 12
        width: 80
        height: 16
        text: root.appTitle
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.primaryText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Top rule (y=39.5, h=1)
    Rectangle {
        x: 0; y: 39.5; width: parent.width; height: 1
        color: root.ruleColor
    }

    // Main reminder content area
    TextEdit {
        id: bodyEdit
        x: 20
        y: 49
        width: 405
        height: 161
        text: root.reminderBody
        wrapMode: TextEdit.Wrap
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
        clip: true
        onTextChanged: root.reminderBody = text
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Info (i) icon button (433, 61, 15x15)
    Canvas {
        id: infoIcon
        x: 433
        y: 61
        width: 15
        height: 15
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.iconColor
            ctx.fillStyle = root.iconColor
            ctx.lineWidth = 1.15
            ctx.beginPath()
            ctx.arc(7.5, 7.5, 6.2, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(7.5, 4.6, 0.85, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillRect(6.9, 6.5, 1.2, 4.4)
        }
        Connections {
            target: root
            function onDarkChanged() { infoIcon.requestPaint() }
        }
        Component.onCompleted: requestPaint()

        MouseArea {
            anchors.fill: parent
            onClicked: root.infoClicked()
        }
    }

    // Middle rule (y=217.5, h=1)
    Rectangle {
        x: 0; y: 217.5; width: parent.width; height: 1
        color: root.ruleColor
    }

    // Optional attachment/note line (18, 227, 376, 16)
    TextInput {
        id: notesInput
        x: 18
        y: 227
        width: 376
        height: 16
        text: root.reminderNotes
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
        clip: true
        onTextEdited: root.reminderNotes = text
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Bottom rule (y=258.5, h=1)
    Rectangle {
        x: 0; y: 258.5; width: parent.width; height: 1
        color: root.ruleColor
    }

    // Footer bar (y=259.5..300)
    Text {
        x: 18
        y: 272
        width: 82.5
        height: 16
        text: "Choose List:"
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: root.primaryText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Item {
        x: 99.5
        y: 272
        width: 56
        height: 16

        Text {
            x: 0
            y: 0
            width: 41
            height: 16
            text: root.lists[root.selectedListIndex] || ""
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        Canvas {
            id: listChev
            x: 42
            y: 2
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.8); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.2); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { listChev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.selectedListIndex = (root.selectedListIndex + 1) % root.lists.length
        }
    }

    Rectangle {
        x: 304
        y: 268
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
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 382
        y: 268
        width: 66
        height: 24
        radius: 6
        color: addMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addClicked()
        }
    }
}
