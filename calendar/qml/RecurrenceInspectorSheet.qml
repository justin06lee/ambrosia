import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate CalendarUI.framework/RecInspector.nib (250x286).
Item {
    id: root
    implicitWidth: 250
    implicitHeight: 286
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string frequencyText: "Yearly"
    property string intervalText: "1"
    property string unitText: "day(s)<no loc>"
    signal cancelRequested()
    signal okRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chevronColor: dark ? "#d8d7d7" : "#3a3a3a"

    onDarkChanged: chevronCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 7; y: 18; width: 60.5; height: 14
        text: "Frequency:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Rectangle {
        x: 74.5; y: 15; width: 165.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: 135; height: 20
            text: root.frequencyText
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        Canvas {
            id: chevronCanvas
            x: 148; y: 4; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 4.5); ctx.lineTo(6, 2.0); ctx.lineTo(8.5, 4.5)
                ctx.moveTo(3.5, 7.5); ctx.lineTo(6, 10.0); ctx.lineTo(8.5, 7.5)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 9; y: 56; width: 32; height: 14
        text: "Every"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Rectangle {
        x: 44.5; y: 51; width: 29; height: 24; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter
            text: root.intervalText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 11
            onTextEdited: root.intervalText = text
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
    }

    Text {
        x: 79.5; y: 56; width: 110; height: 14
        text: root.unitText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Rectangle {
        x: 67; y: 256; width: 56; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    Rectangle {
        x: 127; y: 256; width: 56; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "OK"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okRequested() }
    }
}
