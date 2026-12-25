import QtQuick
import Ambrosia

// AirPort Utility Unsupported Base Station Popover (AUUnsupportedPopoverViewController.nib, 300x124).
// Pixel-matched against macOS 27.3 Golden Gate AirPort Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 300
    implicitHeight: 124
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string deviceTitle: "NO LOC"
    property string ipAddress: ""
    property string descriptionText: "NO LOC"
    property bool showUpdateButton: false

    signal continueClicked()
    signal updateClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textMuted: dk ? "#d2d2d2" : "#404040"
    readonly property color pillBorder: dk ? "#2f2d2d" : "#f2f2f2"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 18
        y: 20
        width: 264
        height: 16
        text: root.deviceTitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 18
        y: 44
        width: 124
        height: 14
        text: "IP address"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        color: root.textMuted
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 150
        y: 44
        width: 132
        height: 14
        text: root.ipAddress
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 18
        y: 66
        width: 264
        height: 14
        text: root.descriptionText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Optional hidden Update inline button (x=20, y=88, w=60, h=16)
    Rectangle {
        visible: root.showUpdateButton
        x: 20
        y: 88
        width: 60
        height: 16
        radius: 4
        color: updMa.pressed ? root.pillBorder : "transparent"
        border.width: 1
        border.color: root.pillBorder

        Text {
            anchors.centerIn: parent
            text: "Update"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textMuted
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: updMa
            anchors.fill: parent
            onClicked: root.updateClicked()
        }
    }

    // Inline Continue button (x=220, y=88, w=60, h=16, 1pt #2f2d2d/#f2f2f2 border)
    Rectangle {
        x: 220
        y: 88
        width: 60
        height: 16
        radius: 4
        color: contMa.pressed ? root.pillBorder : "transparent"
        border.width: 1
        border.color: root.pillBorder

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textMuted
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: contMa
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
