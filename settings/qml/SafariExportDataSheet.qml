// SafariExportDataSheet.qml — macOS 27.3 Safari Browser Data Export panel
// Nib: Safari.framework/BrowserDataExportPanel.nib (460x242)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 460
    implicitHeight: 242
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string title: "Export Browsing Data"
    property string detail: "Choose which Safari data to export to a ZIP archive."
    property string secondaryLabel: "Cancel"
    property string primaryLabel: "Export"

    signal helpClicked()
    signal secondaryClicked()
    signal primaryClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color helpGlyph: dark ? "#e0e0e0" : "#242424"

    color: bgColor

    Text {
        x: 20; y: 20; width: 420
        horizontalAlignment: Text.AlignHCenter
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 26
        color: root.labelColor
    }

    Text {
        x: 20; y: 71; width: 420
        horizontalAlignment: Text.AlignHCenter
        text: root.matchNib ? "Informative text (do not localize)" : root.detail
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Bottom-left circular ? help button
    Rectangle {
        x: 20; y: 198; width: 24; height: 24; radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.helpGlyph
        }
        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    // Large capsule pill action buttons
    Rectangle {
        x: 354; y: 194; width: 38; height: 28; radius: 14
        color: secMa.pressed ? root.btnPressed : root.btnFill
        Text {
            visible: !root.matchNib
            anchors.centerIn: parent
            text: root.secondaryLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: secMa
            anchors.fill: parent
            onClicked: root.secondaryClicked()
        }
    }

    Rectangle {
        x: 402; y: 194; width: 38; height: 28; radius: 14
        color: priMa.pressed ? root.btnPressed : root.btnFill
        Text {
            visible: !root.matchNib
            anchors.centerIn: parent
            text: root.primaryLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: priMa
            anchors.fill: parent
            onClicked: root.primaryClicked()
        }
    }
}
