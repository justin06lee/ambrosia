// ICloudDocumentSpaceAlertView.qml — macOS 26 AppKit NSDocument non-modal iCloud storage alert
// Nib: AppKit.framework/NSDocumentNonModalAlertView-view-200x90 (214x90)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 214
    implicitHeight: 90
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: "There is not enough space to save this document to iCloud. You can purchase additional storage or remove documents from your iCloud library."

    Text {
        x: 10; y: 9; width: 194
        text: root.message
        font.family: Theme.uiFont; font.pixelSize: 11
        color: Theme.dark ? "#fafafa" : "#060606"
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }
}
