import QtQuick
import Ambrosia

// What the Programmer view has between its display and its keys, measured
// from macOS 27's (2026-12-03, its window behind others): a row 24 tall of
// ASCII | Unicode (the character the value is, shown at the display's
// left), Hide Binary and the base (8 | 10 | 16); under it, unless hidden,
// the value's 64 bits in two rows of eight fours, each bit 9 across, with
// the places of the first, the middle and the last written under each row.
// A click on a bit turns it over.
Item {
    id: panel

    // The window: `base`, `charMode`, `binaryShown`, `looksActive`, the
    // value's `bitList`, and `setBase`, `toggleBit`.
    required property var window
    readonly property color ink: window.looksActive ? "#ffffff" : "#e7e7e7"
    // Where each four begins (measured from macOS 27.3 Programmer).
    readonly property var starts: [10, 71.5, 133.5, 195, 257, 318.5, 380.5, 442]

    width: 488
    height: window.binaryShown ? 117 : 40

    // A row of choices on one ground, the chosen one lit.
    component Segments: Rectangle {
        id: segments
        // [{ name, label, width }]
        property var choices: []
        property string chosen: ""
        property bool accent: false
        signal picked(string name)
        height: 24
        radius: 6
        color: "#3a3837"
        width: row.width
        Row {
            id: row
            Repeater {
                model: segments.choices
                Item {
                    id: cell
                    required property var modelData
                    required property int index
                    readonly property bool on: segments.chosen === modelData.name
                    width: modelData.width
                    height: 24
                    Rectangle {
                        anchors.fill: parent
                        radius: 6
                        color: segments.accent && panel.window.looksActive ? "#ff9614" : "#545454"
                        visible: cell.on
                    }
                    // A rule between two that are both unchosen.
                    Rectangle {
                        visible: cell.index > 0 && !cell.on && segments.chosen !== segments.choices[cell.index - 1].name
                        y: 4
                        width: 1
                        height: 16
                        color: "#72706f"
                    }
                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: 0.5
                        text: cell.modelData.label
                        color: panel.ink
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: 400
                        font.letterSpacing: Theme.trackingFor(13, text)
                        font.variableAxes: ({ "opsz": 13 })
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: segments.picked(cell.modelData.name)
                    }
                }
            }
        }
    }

    Segments {
        x: 10
        choices: [{ name: "ascii", label: "ASCII", width: 74 }, { name: "unicode", label: "Unicode", width: 75 }]
        chosen: panel.window.charMode
        // The chosen one clicked again is neither.
        onPicked: (name) => panel.window.charMode = panel.window.charMode === name ? "none" : name
        Accessible.name: qsTr("Character")
    }
    Rectangle {
        // Centered at x=260.8 pt (w=94 pt, matching macOS 27.3 Programmer).
        x: Math.round(261 - width / 2)
        width: Math.max(94, hide.implicitWidth + 18)
        height: 24
        radius: 6
        color: hideArea.pressed ? "#4c4a49" : "#3a3837"
        Accessible.role: Accessible.Button
        Accessible.name: hide.text
        Text {
            id: hide
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: panel.window.binaryShown ? qsTr("Hide Binary") : qsTr("Show Binary")
            color: panel.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: hideArea
            anchors.fill: parent
            onClicked: panel.window.binaryShown = !panel.window.binaryShown
        }
    }
    Segments {
        x: 362.5
        accent: true
        choices: [{ name: "8", label: "8", width: 38.5 }, { name: "10", label: "10", width: 38.5 }, { name: "16", label: "16", width: 38.5 }]
        chosen: String(panel.window.base)
        onPicked: (name) => panel.window.setBase(Number(name))
        Accessible.name: qsTr("Base")
    }

    Item {
        visible: panel.window.binaryShown
        y: 40.5

        Repeater {
            model: 64
            Text {
                id: digit
                required property int index
                readonly property int place: 63 - index
                x: panel.starts[Math.floor((index % 32) / 4)] + (index % 4) * 9
                y: index < 32 ? 0 : 33
                width: 9
                height: 15
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: panel.window.bitList[index] ? "1" : "0"
                color: "#b4b3b2"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: 500
                font.variableAxes: ({ "opsz": 12 })
                renderType: Text.NativeRendering
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Bit %1").arg(place)
                MouseArea {
                    anchors.fill: parent
                    onClicked: panel.window.toggleBit(digit.place)
                }
            }
        }
        Repeater {
            model: [
                { text: "63", x: 11, y: 14.5 }, { text: "47", x: 256.5, y: 14.5 }, { text: "32", right: 476.5, y: 14.5 },
                { text: "31", x: 11, y: 47.5 }, { text: "15", x: 256.5, y: 47.5 }, { text: "0", right: 476.5, y: 47.5 },
            ]
            Text {
                required property var modelData
                x: modelData.right !== undefined ? modelData.right - width : modelData.x
                y: modelData.y
                height: 13
                verticalAlignment: Text.AlignVCenter
                text: modelData.text
                color: "#f0f0f0"
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.weight: 500
                font.letterSpacing: Theme.trackingFor(10, text)
                font.variableAxes: ({ "opsz": 10 })
                renderType: Text.NativeRendering
            }
        }
    }
}
