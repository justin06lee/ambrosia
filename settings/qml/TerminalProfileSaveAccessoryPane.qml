import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool useForNewShell: false
    property bool useOnStart: false
    property bool runCommand: false
    property string commandText: ""
    property bool runInsideShell: false

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#424141" : "#dbdbdb"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"

    implicitWidth: 342
    implicitHeight: 192

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 18; y: 20; width: 180; height: 16; verticalAlignment: Text.AlignVCenter
        text: "Use window settings when:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
    }

    component ProfCheck: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        height: 16; width: 240
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent; visible: parent.parent.checked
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
            text: parent.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    ProfCheck { x: 38; y: 44; label: "I create a new shell"; checked: root.useForNewShell; onToggled: root.useForNewShell = !root.useForNewShell }
    ProfCheck { x: 38; y: 66; label: "Terminal starts"; checked: root.useOnStart; onToggled: root.useOnStart = !root.useOnStart }
    ProfCheck { x: 20; y: 100; label: "Run command when using settings"; checked: root.runCommand; onToggled: root.runCommand = !root.runCommand }

    Text {
        x: 36; y: 125; width: 70; height: 16; verticalAlignment: Text.AlignVCenter
        text: "Command:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
    }
    Rectangle {
        x: 111; y: 123; width: 212; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.commandText; onTextEdited: root.commandText = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
        }
    }

    ProfCheck { x: 112; y: 156; label: "Run inside shell"; checked: root.runInsideShell; onToggled: root.runInsideShell = !root.runInsideShell }
}
