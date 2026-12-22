// SafariExtensionActionBanner.qml — macOS 27.3 Safari Extension Update/Action banner
// Nib: Safari.framework/MagicExtensionBanner.nib (1431x55)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 1431
    implicitHeight: 55
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string statusText: "Updating \u201CExtension\u201D\u2026"
    property string detailText: "Edit or Save this Extension"

    signal tryAgainClicked()
    signal viewClicked()
    signal tryClicked()
    signal editClicked()
    signal saveClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    component CapsuleBtn: Rectangle {
        property string label: ""
        signal clicked()
        y: 13.5; height: 28; radius: 14
        color: ma.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    Text {
        x: 100; y: 19.5; width: 252
        text: root.matchNib ? "Updating \"Extension\"... (Do not localize)" : root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Text {
        x: 359.5; y: 20.5; width: 260
        text: root.matchNib ? "Edit or Save this Extension (Do not localize)" : root.detailText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    CapsuleBtn { x: 1078.0; width: 95.0; label: "Try Again\u2026"; onClicked: root.tryAgainClicked() }
    CapsuleBtn { x: 1181.0; width: 57.5; label: "View";         onClicked: root.viewClicked() }
    CapsuleBtn { x: 1246.5; width: 47.5; label: "Try";          onClicked: root.tryClicked() }
    CapsuleBtn { x: 1302.0; width: 51.5; label: "Edit";         onClicked: root.editClicked() }
    CapsuleBtn { x: 1361.5; width: 57.5; label: "Save";         onClicked: root.saveClicked() }
}
