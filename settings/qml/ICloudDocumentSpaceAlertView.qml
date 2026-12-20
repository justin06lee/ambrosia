// ICloudDocumentSpaceAlertView.qml — macOS 27.3 AppKit NSDocument non-modal iCloud storage alert
// Nib: AppKit.framework/NSDocumentNonModalAlertView-view-200x90 (200x90)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 200
    implicitHeight: 90
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string message: "There is not enough space to save this document to iCloud. You can purchase additional storage or remove documents from your iCloud library."

    Text {
        x: 10; y: 9; width: 188
        text: root.message
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.dark ? "#e7e7e7" : "#2c2c2c"
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }
}
