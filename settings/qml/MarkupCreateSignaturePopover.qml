// MarkupCreateSignaturePopover.qml — macOS 27.3 Golden Gate AnnotationKit Markup Create Signature popover
// Nib: AnnotationKit.framework/AKSignaturesView_old.nib (200x126)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 200
    implicitHeight: 126
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    signal createSignatureClicked()

    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color sepColor: dark ? "#454343" : "#d9d9d9"

    Rectangle {
        x: 0; y: 93.5; width: parent.width; height: 0.5
        visible: root.dark
        color: root.sepColor
    }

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
