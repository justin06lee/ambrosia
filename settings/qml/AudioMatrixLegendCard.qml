import QtQuick
import Ambrosia

// AVB Audio Connection Matrix Legend card (AACMatrixLegendViewController-view-357x412, 357x412pt).
// Measured against macOS 27.3 Golden Gate AVB Configuration AACMatrixLegendViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 357
    implicitHeight: 412
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property var entries: [
        "Not connectable",
        "Not connected with the same format, not acquired",
        "Not connected, incompatible format, not acquired",
        "Not connected, no compatible format, not acquired",
        "Listener connected, talker not present, not acquired",
        "Talker connected, listener not connected, not acquired",
        "Connected, not acquired",
        "Not connected with the same format, acquired",
        "Not connected, incompatible format, acquired",
        "Not connected, no compatible format, acquired",
        "Listener connected, talker not present, acquired",
        "Talker connected, listener not connected, acquired",
        "Connected and acquired"
    ]

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color primaryText: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 11
        y: 0
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Legend"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    Rectangle {
        x: 0
        y: 12
        width: 357
        height: 400
        radius: 10
        color: root.cardFill

        Repeater {
            model: root.entries
            Text {
                x: 48
                y: 30 + index * 28
                height: 14
                verticalAlignment: Text.AlignVCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.primaryText
            }
        }
    }
}
