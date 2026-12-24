// macOS 27.3 Golden Gate AirPlay 6-digit PIN entry field (AirPlayUIAgentSixDigitPINUI-view-198x28).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 198
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string pin: ""
    signal pinCompleted(string code)

    function updatePin() {
        var s = ""
        for (var i = 0; i < 6; i++) {
            var item = rep.itemAt(i)
            if (item) s += item.digit
        }
        pin = s
        if (s.length === 6) pinCompleted(s)
    }

    Repeater {
        id: rep
        model: 6

        Rectangle {
            id: box
            required property int index
            property alias digit: field.text
            x: index * 34
            y: 0
            width: 28
            height: 28
            radius: 5
            color: root.dark ? "#242222" : "#ffffff"
            border.width: 1
            border.color: "#000000"

            TextInput {
                id: field
                anchors.fill: parent
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                maximumLength: 1
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
                renderType: Text.NativeRendering
                color: root.dark ? "#ffffff" : "#000000"
                selectByMouse: true
                validator: RegularExpressionValidator { regularExpression: /[0-9]?/ }
                onTextEdited: {
                    root.updatePin()
                    if (text.length === 1 && box.index < 5) {
                        var nxt = rep.itemAt(box.index + 1)
                        if (nxt) nxt.focusField()
                    }
                }
                Keys.onPressed: (ev) => {
                    if (ev.key === Qt.Key_Backspace && text.length === 0 && box.index > 0) {
                        var prev = rep.itemAt(box.index - 1)
                        if (prev) prev.focusField()
                    }
                }
            }

            function focusField() { field.forceActiveFocus() }
        }
    }
}
