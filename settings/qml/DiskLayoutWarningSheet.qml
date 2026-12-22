import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string warningTitle: "The disk partition layout will be modified."
    property string warningInfo: "You can inspect or repair volumes in Disk Utility before continuing."

    signal diskUtilityClicked()
    signal cancelClicked()
    signal continueClicked()

    implicitWidth: 480
    implicitHeight: 112
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component ActionBtn: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            text: parent.label; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    Text {
        x: 90; y: 20; width: 372; height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<< Partition map warning>>" : root.warningTitle
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Text {
        x: 90; y: 44; width: 372; height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<< partition map info message >>" : root.warningInfo
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    ActionBtn { x: 20; y: 68; width: 99.5; label: "Disk Utility..."; onClicked: root.diskUtilityClicked() }
    ActionBtn { x: 293.5; y: 68; width: 66; label: "Cancel"; onClicked: root.cancelClicked() }
    ActionBtn { x: 371.5; y: 68; width: 78.5; label: "Continue"; onClicked: root.continueClicked() }
}
