import QtQuick
import Ambrosia

// Installer.app Custom Install package selection pane (PackageSelection, 418x330).
// Pixel-matched against macOS 27.3 Golden Gate Installer.app (PackageSelection.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 418
    implicitHeight: 330
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string spaceRequired: "928MB"
    property string spaceRemaining: "928MB"
    property string packageDescription: ""
    property var packages: []

    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e9e9e9"
    readonly property color headerRule: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerTick: dark ? "#454545" : "#e5e5e5"
    readonly property color headerText: dark ? "#ffffff" : "#2c2c2c"
    readonly property color summaryText: dark ? "#e5e5e5" : "#242424"

    // Top package outline table (0, 0, 418x223)
    Rectangle {
        x: 0
        y: 0
        width: 418
        height: 223
        color: root.tableBg
        border.width: 1
        border.color: root.tableBorder

        // Table header bottom rule
        Rectangle {
            x: 1
            y: 28
            width: 416
            height: 1
            color: root.headerRule
        }
        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: 416
            height: 0.5
            color: "#323232"
        }

        // Column header vertical divider ticks (186.5, 301.5, 360.5)
        Repeater {
            model: [186.5, 301.5, 360.5]
            Rectangle {
                x: modelData
                y: 7.5
                width: 1
                height: 15
                color: root.headerTick
            }
        }

        // Column headers
        Text {
            x: 20
            y: 8
            text: "Package Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }
        Text {
            x: 192.5
            y: 8
            text: "Location"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }
        Text {
            x: 307
            y: 8
            text: "Action"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }
        Text {
            x: 363
            y: 8
            width: 52
            horizontalAlignment: Text.AlignRight
            text: "Size"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }

        ListView {
            x: 1
            y: 30
            width: 416
            height: 192
            clip: true
            model: root.packages
            delegate: Row {
                width: 416
                height: 20
                Text {
                    width: 185
                    leftPadding: 19
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.summaryText
                    elide: Text.ElideRight
                }
                Text {
                    width: 115
                    leftPadding: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.location || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.summaryText
                    elide: Text.ElideRight
                }
                Text {
                    width: 59
                    leftPadding: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.action || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.summaryText
                }
                Text {
                    width: 55
                    rightPadding: 4
                    horizontalAlignment: Text.AlignRight
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.size || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.summaryText
                }
            }
        }
    }

    // Space Required / Remaining summary band (y=223..255)
    Text {
        x: 20
        y: 231.5
        text: "Space Required:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.summaryText
    }
    Text {
        x: 114
        y: 231.5
        text: root.spaceRequired
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.summaryText
    }
    Text {
        x: 294
        y: 231.5
        text: "Remaining:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.summaryText
    }
    Text {
        x: 360
        y: 231.5
        text: root.spaceRemaining
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.summaryText
    }

    // Bottom description box (0, 255, 418x75)
    Rectangle {
        x: 0
        y: 255
        width: 418
        height: 75
        color: root.tableBg
        border.width: 1
        border.color: root.tableBorder

        Text {
            anchors.fill: parent
            anchors.margins: 8
            text: root.packageDescription
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.summaryText
        }
    }
}
