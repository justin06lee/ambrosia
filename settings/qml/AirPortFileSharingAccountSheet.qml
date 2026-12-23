import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string accountName: ""
    property string accountPassword: ""
    property string verifyPassword: ""
    property string fileSharingAccess: "Item 1"

    signal cancelled()
    signal saved()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    implicitWidth: 480
    implicitHeight: 212

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component AcctFieldRow: Item {
        property string label: ""
        property alias text: inp.text
        property bool secret: false
        x: 0; width: 480; height: 26

        Text {
            x: 18; y: 5; width: 159; height: 16
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            text: parent.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
        }
        Rectangle {
            x: 182; y: 0; width: 279; height: 26; radius: 6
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

    AcctFieldRow { y: 19; label: "Account Name:"; text: root.accountName }
    AcctFieldRow { y: 53; label: "Account Password:"; text: root.accountPassword; secret: true }
    AcctFieldRow { y: 87; label: "Verify Password:"; text: root.verifyPassword; secret: true }

    // File Sharing Access popup (183, 124, 277x24)
    Text {
        x: 18; y: 128; width: 159; height: 16
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "File Sharing Access:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
    }
    Rectangle {
        x: 183; y: 124; width: 277; height: 24; radius: 6
        color: popMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.fileSharingAccess; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 7; anchors.verticalCenter: parent.verticalCenter
            width: 12; height: 14
            property bool isDark: root.dark; onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2)
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8)
                ctx.stroke()
            }
        }
        MouseArea { id: popMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
    }

    // Cancel (316, 168, 66x24) & Save (394, 168, 66x24)
    Rectangle {
        x: 316; y: 168; width: 66; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 394; y: 168; width: 66; height: 24; radius: 6
        color: savMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Save"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: savMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saved() }
    }
}
