import QtQuick
import Ambrosia

// Security Certificate Preferences preview (CertificatePrefPreview-view-829x140, 829x140pt).
// Measured against macOS 27.3 Keychain Access CertificatePrefPreview in Dark and Light modes.
Item {
    id: root
    implicitWidth: 829
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string itemName: "Name:"
    property string kindText: ""
    property string whereText: ""
    property string certificateText: ""
    property string modifiedText: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color titleColor: dark ? "#e5e5e5" : "#262626"
    readonly property color labelColor: dark ? "#e5e5e5" : "#262626"
    readonly property color valueColor: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 90
        y: 9
        width: 721
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.itemName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.titleColor
        elide: Text.ElideRight
    }

    Text {
        x: 90
        y: 29
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Kind:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelColor
    }
    Text {
        x: 127.5
        y: 29
        width: 683.5
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.kindText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.valueColor
        elide: Text.ElideRight
    }

    Text {
        x: 90
        y: 45
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Where:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelColor
    }
    Text {
        x: 138.5
        y: 45
        width: 672.5
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.whereText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.valueColor
        elide: Text.ElideRight
    }

    Text {
        x: 90
        y: 62
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Certificate:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelColor
    }
    Text {
        x: 162
        y: 62
        width: 649
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.certificateText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.valueColor
        elide: Text.ElideRight
    }

    Text {
        x: 90
        y: 79
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Modified:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelColor
    }
    Text {
        x: 151
        y: 79
        width: 660
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.modifiedText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.valueColor
        elide: Text.ElideRight
    }
}
