import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string primaryServerIp: ""
    property string primarySharedSecret: ""
    property string primaryVerifySecret: ""
    property string primaryPort: ""
    property string secondaryServerIp: ""
    property string secondarySharedSecret: ""
    property string secondaryVerifySecret: ""
    property string secondaryPort: ""

    signal cancelled()
    signal saved()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    width: 510
    height: 356
    implicitWidth: 510
    implicitHeight: 356

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component RadiusFieldRow: Item {
        property string label: ""
        property alias text: inp.text
        property bool secret: false
        x: 0; width: 510; height: 26
        Text { x: 18; y: 5; width: 180; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: parent.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }
        Rectangle {
            x: 205; y: 0; width: 286; height: 26; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
            TextInput {
                id: inp
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: parent.parent.secret ? TextInput.Password : TextInput.Normal
                Accessible.passwordEdit: echoMode === TextInput.Password
                font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
            }
        }
    }

    RadiusFieldRow { y: 19; label: "Primary RADIUS Server IP:"; text: root.primaryServerIp }
    RadiusFieldRow { y: 53; label: "Primary Shared Secret:"; text: root.primarySharedSecret; secret: true }
    RadiusFieldRow { y: 87; label: "Verify Secret:"; text: root.primaryVerifySecret; secret: true }
    RadiusFieldRow { y: 121; label: "Primary Port:"; text: root.primaryPort }

    RadiusFieldRow { y: 165; label: "Secondary RADIUS Server IP:"; text: root.secondaryServerIp }
    RadiusFieldRow { y: 199; label: "Secondary Shared Secret:"; text: root.secondarySharedSecret; secret: true }
    RadiusFieldRow { y: 233; label: "Verify Secret:"; text: root.secondaryVerifySecret; secret: true }
    RadiusFieldRow { y: 267; label: "Secondary Port:"; text: root.secondaryPort }

    // Cancel (346, 312, 66x24) & Save (424, 312, 66x24)
    Rectangle {
        x: 346; y: 312; width: 66; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 424; y: 312; width: 66; height: 24; radius: 6
        color: savMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Save"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: savMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saved() }
    }
}
