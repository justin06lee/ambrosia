import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string statusHeading: "Screen Sharing is On"
    property string statusDescription: "Other users can view your screen at vnc://ambrosia.local"
    property bool allowAllUsers: true

    signal computerSettingsClicked()

    implicitWidth: 424
    implicitHeight: 287
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color sepColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color radioOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color radioOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: root.dark ? "#e3e2e2" : "#212121"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component RadioRow: Item {
        property bool checked: false
        property string label: ""
        signal clicked()
        height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.checked ? root.radioOn : root.radioOff
            Rectangle {
                visible: parent.parent.checked
                anchors.centerIn: parent
                width: 5.5; height: 5.5; radius: 2.75
                color: root.radioDot
            }
        }
        Text {
            x: 22; y: 0; width: parent.width - 22; height: 16
            verticalAlignment: Text.AlignVCenter
            text: parent.label; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    Text {
        x: 26; y: 0; width: 390; height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.statusHeading; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }

    Text {
        x: 6; y: 24; width: 412; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Multiline Label" : root.statusDescription
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    Rectangle {
        x: 270.5; y: 63; width: 148.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            text: "Computer Settings…"; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.computerSettingsClicked() }
    }

    Rectangle { x: 5; y: 98.5; width: 413; height: 1; color: root.sepColor }

    Text {
        x: 5; y: 115; width: 106.5; height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Allow access for:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }

    RadioRow { x: 114.5; y: 115; width: 140; checked: root.allowAllUsers; label: "All users"; onClicked: root.allowAllUsers = true }
    RadioRow { x: 114.5; y: 133; width: 160; checked: !root.allowAllUsers; label: "Only these users:"; onClicked: root.allowAllUsers = false }

    Rectangle {
        x: 136.5; y: 155; width: 281.5; height: 102
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }
}
