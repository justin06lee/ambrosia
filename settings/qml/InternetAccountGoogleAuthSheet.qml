import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string providerName: "Google"
    property bool canFinish: false

    signal helpClicked()
    signal cancelClicked()
    signal doneClicked()

    implicitWidth: 650
    implicitHeight: 450
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color boxBorder: "#cbcbcb"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color btnDisFill: root.dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnDisText: root.dark ? "#605f5f" : "#b7b7b7"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 18; y: 20; width: 460; height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.providerName + " requires verification to set up your account:"
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }

    // Embedded OAuth web view box (20, 44, 610x342)
    Rectangle {
        x: 20; y: 44; width: 610; height: 342
        color: "#ffffff"
        border.width: 1
        border.color: root.boxBorder
    }

    // Circular ? help button
    Rectangle {
        x: 20; y: 406; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 486; y: 406; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            text: "Cancel"; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 564; y: 406; width: 66; height: 24; radius: 6
        color: root.canFinish ? root.btnFill : root.btnDisFill
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            text: "Done"; color: root.canFinish ? root.btnText : root.btnDisText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canFinish
            onClicked: root.doneClicked()
        }
    }
}
