// InputMethodLookupSheet — Chinese input method code lookup table (macOS 26 SimplifiedWindow-win-454x278).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 454
    implicitHeight: 278
    width: 454
    height: 278
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string queryText: ""
    property int selectedRow: -1
    property var rowsData: []

    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color dividerInk: Theme.dark ? "#424242" : "#e5e5e5"
    readonly property color rowEven: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: Theme.dark ? "#292929" : "#f4f5f5"

    // Query input field
    Rectangle {
        x: 19
        y: 17
        width: 416
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            text: root.queryText
            onTextChanged: root.queryText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.headerInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Lookup results table
    Rectangle {
        id: tableBox
        x: 20
        y: 44
        width: 414
        height: 214
        color: root.rowEven
        border.width: 1
        border.color: root.tableBorder

        // Column header band
        Rectangle {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27
            color: root.headerBg

            // Vertical column separators (x in window coords: 74.0, 135.0, 195.5, 316.0 => local -21)
            Rectangle { x: 53; y: 6; width: 1; height: 16; color: root.dividerInk }
            Rectangle { x: 114; y: 6; width: 1; height: 16; color: root.dividerInk }
            Rectangle { x: 174.5; y: 6; width: 1; height: 16; color: root.dividerInk }
            Rectangle { x: 295; y: 6; width: 1; height: 16; color: root.dividerInk }

            Text {
                x: 59.5
                y: 6.5
                text: "Pinyin"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.headerInk
            }
            Text {
                x: 120.5
                y: 6.5
                text: "Wubi"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.headerInk
            }
            Text {
                x: 181
                y: 6.5
                text: "Stroke"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.headerInk
            }
            Text {
                x: 301.5
                y: 6.5
                text: "Structural"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.headerInk
            }
        }

        // Header bottom hairline (y=72..73.5 in window => local 28..29.5)
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: Theme.dark ? "#383838" : "#e5e5e5"
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: Theme.dark ? "#2e2e2e" : "#e5e5e5"
        }

        // Alternating 19pt rows (y=73.5..257 in window => local 29.5..213)
        Item {
            x: 1
            y: 29.5
            width: parent.width - 2
            height: 183.5
            clip: true

            Repeater {
                model: 10
                delegate: Rectangle {
                    x: 0
                    y: index === 0 ? 0 : (18.5 + (index - 1) * 19)
                    width: parent.width
                    height: index === 0 ? 18.5 : 19
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedRow = index
                    }
                }
            }
        }
    }
}
