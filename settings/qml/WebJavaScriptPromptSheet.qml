// WebJavaScriptPromptSheet.qml — macOS 27.3 WebKit JavaScript text input prompt sheet
// Nib: WebKitLegacy.framework/WebJavaScriptTextInputPanel.nib (426x161)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 426
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string promptMessage: "A message from JavaScript will be here.\nIt can be any number of lines long."
    property string responseText: ""

    signal cancelled()
    signal accepted(string value)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    color: bgColor

    Text {
        x: 17; y: 20; width: 392
        text: root.promptMessage
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    Canvas {
        id: promptBox
        x: 19; y: 61; width: 388; height: 41
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, 387.0, 40.0, 6.5, 6.5)
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { promptBox.requestPaint() }
        }

        TextEdit {
            x: 6; y: 6; width: 376; height: 29
            text: root.responseText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            wrapMode: TextEdit.Wrap
            clip: true
            onTextChanged: root.responseText = text
        }
    }

    Rectangle {
        x: 232; y: 121; width: 90; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 322; y: 121; width: 90; height: 24; radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted(root.responseText)
        }
    }
}
