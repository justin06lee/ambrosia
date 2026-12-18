// MarkupCreateSignaturePopover.qml — macOS 26 AnnotationKit Markup Create Signature popover
// Nib: AnnotationKit.framework/AKSignaturesView_old-view-200x126 (200x126)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 200
    implicitHeight: 126
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal createSignatureClicked()

    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Rectangle {
        x: 37; y: 98; width: 126; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Create Signature"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.createSignatureClicked() }
    }
}
