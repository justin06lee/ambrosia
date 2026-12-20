// MarkupSignaturesPopover.qml — Markup saved signatures list and Create Signature popover
// Nib: macOS 27.3 Golden Gate AnnotationKit.framework/AKSignaturesView.nib (200x126)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 200
    implicitHeight: 126
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal createSignatureClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#242424"
    readonly property color sepColor: dark ? "#4e4d4d" : "#e0e0e0"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Rectangle {
        x: 0; y: 91.5; width: parent.width; height: 0.5
        color: root.sepColor
    }

    Rectangle {
        x: 37; y: 97; width: 126; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Create Signature"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.createSignatureClicked() }
    }
}
