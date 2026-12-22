import QtQuick
import Ambrosia

// AppKit Document Non-Modal Storage Alert Popover (AppKit.framework/NSDocumentNonModalAlertView.nib, 200x90).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 200
    implicitHeight: 90
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string alertMessage: "There is not enough space to save this document to iCloud. You can purchase additional storage or remove documents from your iCloud library."

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 10
        y: 9
        width: 180
        height: 70
        text: root.alertMessage
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 1.05
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.QtRendering
    }
}
