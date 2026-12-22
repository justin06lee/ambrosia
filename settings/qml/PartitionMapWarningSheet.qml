import QtQuick
import Ambrosia

// macOS 27.3 DeauthorizationKit.framework DKDiskLayoutWarningWindowController.nib (480x148):
// Partition map warning sheet with Disk Utility..., Cancel, and Continue buttons.
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 148

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib
        ? "<< Partition map warning>>"
        : "Your disk contains multiple partitions or volumes."
    property string detailText: matchNib
        ? "<< partition map info message >>"
        : "Open Disk Utility to review your partition layout before erasing, or choose Continue to proceed."

    signal diskUtilityClicked()
    signal cancelClicked()
    signal continueClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 92
        y: 20
        width: 368
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    Text {
        x: 92
        y: 44
        width: 368
        text: root.detailText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
    }

    // Disk Utility... button
    Rectangle {
        x: 20
        y: 104
        width: 99.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Disk Utility..."
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.diskUtilityClicked()
        }
    }

    // Cancel button
    Rectangle {
        x: 303.5
        y: 104
        width: 66
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // Continue button
    Rectangle {
        x: 381.5
        y: 104
        width: 78.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Continue"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
