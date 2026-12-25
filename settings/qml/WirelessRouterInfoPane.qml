// macOS 27.3 Wireless Diagnostics Router Information pane (WDRouterInfo-view-446x302).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 302
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string routerText: ""
    property string placeholderText: "Apple / Time Capsule (4th Generation)"
    signal routerEdited(string value)

    Rectangle {
        x: 0
        y: 0
        width: 446
        height: 302
        color: root.dark ? "#242222" : "#ffffff"

        Text {
            x: 20
            y: 20.5
            width: 406
            text: "Optionally, enter the make and model of your wireless router(s)\nand any other devices on your network below."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }

        Text {
            x: 20
            y: 60.5
            width: 406
            text: "When you are finished, click 'Continue' to move onto the\nnext screen."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }

        // Rounded multiline text field: x=19..427 (w=408), y=99..283 (h=184), r=6
        Rectangle {
            id: routerBox
            x: 19
            y: 99
            width: 408
            height: 184
            radius: 6
            color: root.dark ? "#181818" : "#ffffff"
            border.width: 1
            border.color: root.dark ? "#383636" : "#d9d9d9"

            Text {
                x: 7
                y: 5.5
                visible: routerEdit.text.length === 0
                text: root.placeholderText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#a8a8a8" : "#828282"
                renderType: Text.NativeRendering
            }

            TextEdit {
                id: routerEdit
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                anchors.topMargin: 6
                anchors.bottomMargin: 6
                wrapMode: TextEdit.Wrap
                text: root.routerText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#fafafa" : "#060606"
                selectByMouse: true
                onTextChanged: {
                    if (root.routerText !== text) {
                        root.routerText = text
                        root.routerEdited(text)
                    }
                }
            }
        }
    }
}
