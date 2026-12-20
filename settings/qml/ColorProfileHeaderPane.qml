import QtQuick
import Ambrosia

// ICC Color Profile Header inspector pane, pixel-matched to macOS 27.3 Golden Gate
// ColorSync Utility Header.nib (523×279 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 523
    implicitHeight: 279
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property var values: ({
        size: "", cmm: "", version: "", profileClass: "",
        space: "", pcs: "", created: "", platform: "",
        flags: "", manufacturer: "", model: "", attributes: "",
        intent: "", illuminant: "%@, %@, %@", creator: "", md5: ""
    })

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"

    readonly property var rows: [
        { k: "size",         label: "Size:" },
        { k: "cmm",          label: "Preferred CMM:" },
        { k: "version",      label: "Specification Version:" },
        { k: "profileClass", label: "Class:" },
        { k: "space",        label: "Space:" },
        { k: "pcs",          label: "PCS:" },
        { k: "created",      label: "Created:" },
        { k: "platform",     label: "Platform:" },
        { k: "flags",        label: "Flags:" },
        { k: "manufacturer", label: "Device Manufacturer:" },
        { k: "model",        label: "Device Model:" },
        { k: "attributes",   label: "Device Attributes:" },
        { k: "intent",       label: "Rendering Intent:" },
        { k: "illuminant",   label: "PCS Illuminant:" },
        { k: "creator",      label: "Creator:" },
        { k: "md5",          label: "MD5 Signature:" }
    ]

    Repeater {
        model: root.rows
        Item {
            y: 20 + index * 15; width: 523; height: 14
            Text {
                x: 157.5; y: 0; width: 119.5; height: 14
                text: modelData.label
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 285; y: 0; width: 220; height: 14
                text: root.values[modelData.k] || ""
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
