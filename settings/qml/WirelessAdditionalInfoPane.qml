// macOS 27.3 Golden Gate Wireless Diagnostics Additional Information pane (WDAdditionalInfo, 446x302).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 302
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string notesText: ""
    property string placeholderText: "Wireless router is located in the upstairs bedroom closet."
    signal notesEdited(string value)

    Rectangle {
        x: 0
        y: 0
        width: 446
        height: 302
        color: root.dark ? "#242222" : "#ffffff"

        Text {
            x: 20
            y: 21
            width: 406
            text: "Optionally, enter any additional information about your wireless\nnetwork below."
            font.family: Theme.uiFont
            font.pixelSize: 13
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        Text {
            x: 20
            y: 61
            width: 406
            text: "When you are finished, click 'Continue' to move onto the\nnext screen."
            font.family: Theme.uiFont
            font.pixelSize: 13
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        // Rounded multiline text field: x=19..427 (w=408), y=103..287 (h=184 -> local y=99), r=6
        Rectangle {
            id: notesBox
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
                y: 6
                visible: notesEdit.text.length === 0
                text: root.placeholderText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.dark ? "#9e9e9e" : "#767676"
                renderType: Text.QtRendering
            }

            TextEdit {
                id: notesEdit
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                anchors.topMargin: 6
                anchors.bottomMargin: 6
                wrapMode: TextEdit.Wrap
                text: root.notesText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.dark ? "#fafafa" : "#060606"
                selectByMouse: true
                onTextChanged: {
                    if (root.notesText !== text) {
                        root.notesText = text
                        root.notesEdited(text)
                    }
                }
            }
        }
    }
}
