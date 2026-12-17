import QtQuick
import Ambrosia

// Certificate Assistant Subject Information pane, pixel-matched to macOS 26
// Certificate Assistant.app CertInfo.nib (418×325 pt).
Rectangle {
    id: root

    implicitWidth: 418
    implicitHeight: 325
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color phInk: Theme.dark ? "#8b8b8b" : "#787878"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text {
        x: 14; y: 11; width: 387; height: 54
        text: "Please specify some personal information below to be used in the certificate:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    Text { x: 18; y: 84; width: 130; height: 14; text: "Email Address:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Repeater {
        model: [
            { ly: 110, fy: 106, label: "Name (Common Name):" },
            { ly: 137, fy: 133, label: "Organization:" },
            { ly: 164, fy: 160, label: "Organizational Unit:" },
            { ly: 191, fy: 187, label: "City (Locality):" },
            { ly: 218, fy: 214, label: "State/Province:" }
        ]
        Item {
            x: 0; y: 0; width: root.width; height: root.height
            Text { x: 18; y: modelData.ly; width: 130; height: 14; text: modelData.label; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
            Rectangle {
                x: 152; y: modelData.fy - 1; width: 233; height: 24; radius: 6; color: root.fieldBorder
                Rectangle {
                    x: 1; y: 1; width: 231; height: 22; radius: 5; color: root.fieldBg
                    Text { x: 6; anchors.verticalCenter: parent.verticalCenter; text: "No Selection"; color: root.phInk; font.family: Theme.uiFont; font.pixelSize: 11 }
                }
            }
        }
    }

    Text { x: 18; y: 245; width: 130; height: 14; text: "Country or Region:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
}
