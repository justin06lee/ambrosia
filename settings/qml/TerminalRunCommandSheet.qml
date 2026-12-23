import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string commandText: ""
    property bool runInsideShell: false

    signal cancelled()
    signal runRequested()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color comboBtnBg: dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#424141" : "#dbdbdb"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"

    implicitWidth: 499
    implicitHeight: 104

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 18; y: 20; width: 70; height: 16
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Command:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
    }

    // NSComboBox (94, 20, 385x20 -> outer visual 93, 17, 387x26)
    Rectangle {
        x: 93; y: 17; width: 387; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.left: parent.left; anchors.right: comboDrop.left; anchors.top: parent.top; anchors.bottom: parent.bottom
            anchors.leftMargin: 7; anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter
            text: root.commandText; onTextEdited: root.commandText = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
        }
        Rectangle {
            id: comboDrop
            x: parent.width - 26; y: 3.5; width: 22; height: 19; radius: 4.5
            color: root.comboBtnBg
            Canvas {
                anchors.fill: parent
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(7.5, 7.8); ctx.lineTo(11.0, 11.4); ctx.lineTo(14.5, 7.8)
                    ctx.stroke()
                }
            }
        }
    }

    // Run command inside a shell (94, 64, 191x16)
    Item {
        x: 94; y: 64; width: 205; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.runInsideShell ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent; visible: root.runInsideShell
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkMark; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.7)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: -0.5; height: 17; verticalAlignment: Text.AlignVCenter
            text: "Run command inside a shell"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.runInsideShell = !root.runInsideShell }
    }

    // Cancel (335, 60, 66x24) & Run (413, 60, 66x24)
    Rectangle {
        x: 335; y: 60; width: 66; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 413; y: 60; width: 66; height: 24; radius: 6
        color: runMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Run"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: runMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.runRequested() }
    }
}
