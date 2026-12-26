import QtQuick
import Ambrosia

// Mail Extension enablement confirmation sheet, pixel-matched to macOS 27.3
// Mail's ExtensionEnablementConfirmation.nib (602×383 pt).
Rectangle {
    id: root

    implicitWidth: 602
    implicitHeight: 383
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string extensionName: "Name"
    property string reasonText: "Reason"
    property string confirmationText: "Confirmation"
    property string cancelLabel: "Cancel"
    property string enableLabel: "Enable"

    signal cancelled()
    signal enabledConfirmed()

    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color divCol: dark ? "#474646" : "#eaeaea"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 20; y: 20; width: 562; height: 17
        text: root.extensionName
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 44.5; width: 562; height: 17
        text: root.reasonText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 71; width: 562; height: 17
        text: root.confirmationText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Horizontal divider (x=43, y=94.5, w=517, h=1)
    Rectangle {
        x: 43; y: 94.5; width: 517; height: 1
        color: root.divCol
    }

    // Cancel button (x=20, y=343, w=66, h=24, r=7)
    Rectangle {
        x: 20; y: 343; width: 66; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.cancelLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Enable button (x=517, y=339, w=65, h=24, r=7)
    Rectangle {
        x: 517; y: 339; width: 65; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.enableLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.enabledConfirmed()
        }
    }
}
