// ShareAccountEmptySheet.qml — macOS 27.3 ShareKit unconfigured account sheet
// Nib: ShareKit.framework/NSSharingAccountConfigurationViewController (328x166)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 328
    implicitHeight: 166
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string message: "No account is configured"
    signal cancelClicked()
    signal addAccountClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPressedFill: dark ? "#3e3e3e" : "#d4d4d4"

    Text {
        x: 10; y: 86; width: 308; height: 20
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignTop
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 133.5; y: 132; width: 66; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressedFill : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 205.5; y: 132; width: 112.5; height: 24; radius: 6
        color: addMa.pressed ? root.btnPressedFill : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Add Account\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addAccountClicked()
        }
    }
}
