import QtQuick
import Ambrosia

// ColorSync Utility ICC Profile mmod (Make & Model) tag inspector pane (MmodTag, 392x158).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app (MmodTag.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 392
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string manufacturer: ""
    property string model: ""
    property string serialNumber: ""
    property string manufactureDate: ""

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"

    Repeater {
        model: [
            { label: "Manufacturer:",     value: root.manufacturer,    y: 20 },
            { label: "Model:",            value: root.model,           y: 44 },
            { label: "Serial Number:",    value: root.serialNumber,    y: 68 },
            { label: "Manufacture Date:", value: root.manufactureDate, y: 92 }
        ]

        Item {
            width: root.width
            height: 16
            y: modelData.y

            Text {
                x: 80
                width: 116.5
                horizontalAlignment: Text.AlignRight
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelText
            }
            Text {
                x: 200.5
                width: 175
                text: modelData.value
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelText
                elide: Text.ElideRight
            }
        }
    }
}
