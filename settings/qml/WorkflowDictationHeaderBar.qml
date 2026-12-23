import QtQuick
import Ambrosia

// Workflow Dictation Command header bar, pixel-matched to macOS 27.3
// Automator.framework AMDictationCommandWorkflowHeaderView.nib (469×48 pt).
Rectangle {
    id: root

    implicitWidth: 469
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string commandText: ""
    property string placeholderText: "place spoken command here"
    property bool commandEnabled: true

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color placeholderInk: dark ? "#adadad" : "#8a8a8a"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    Text {
        x: 2; y: 6; width: 112; height: 14
        text: "Dictation Command:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 119; y: 1; width: 349; height: 24; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text {
            visible: root.commandText.length === 0
            x: 6; anchors.verticalCenter: parent.verticalCenter
            text: root.placeholderText; color: root.placeholderInk
            font.family: Theme.uiFont; font.pixelSize: 11
        }
        TextInput {
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.commandText; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.commandText = text
        }
    }

    Item {
        x: 120; y: 32; width: 125; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.commandEnabled ? root.chkOn : root.chkOff
            Canvas {
                visible: root.commandEnabled; anchors.fill: parent
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.chkGlyph.toString(); ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.0); ctx.stroke()
                }
            }
        }
        Text { x: 19; y: 0; height: 14; text: "Command Enabled"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.commandEnabled = !root.commandEnabled }
    }
}
