// PrinterSupplyLevelsPane.qml — macOS 27.3 Printer Info Supply Levels group pane
// Nib: PrintingPrivate.framework/PMPrinterInfo-view-452x138 (452x138)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 452
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string heading: "Supply Levels"
    property string disclaimer: ""

    readonly property color labelInk: dark ? "#ffffff" : "#000000"
    readonly property color cardFill: dark ? "#2c2b2b" : "#f9f9f9"
    readonly property color cardBorder: dark ? "#353434" : "#f4f4f4"

    Text {
        x: 8; y: 0; width: 120; height: 16
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        id: supplyCard
        x: 0; y: 20; width: 452; height: 100; radius: 12
        color: root.cardFill
        border.width: 1
        border.color: root.cardBorder
    }

    Text {
        visible: root.disclaimer.length > 0
        x: 8; y: 124; width: root.width - 16; height: 14
        text: root.disclaimer
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#c9c9c9" : "#444444"
        verticalAlignment: Text.AlignVCenter
    }
}
