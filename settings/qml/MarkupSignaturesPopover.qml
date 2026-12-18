// MarkupSignaturesPopover.qml — Markup saved signatures list and Create Signature popover
// Nib: AnnotationKit.framework/AKSignaturesView-view-200x126 (200x126)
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

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Rectangle { anchors.fill: parent; color: root.windowBg }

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
