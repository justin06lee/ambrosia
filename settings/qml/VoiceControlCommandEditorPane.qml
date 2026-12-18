// VoiceControlCommandEditorPane.qml — macOS 26 Accessibility Voice Control command editor pane
// Nib: AccessibilitySettingsExtension.appex/CommandEditingView-view-280x240 (293x240)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 293
    implicitHeight: 240
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias phrase: phraseInput.text
    property string targetApp: "Any Application"
    property string actionName: "Choose…"
    signal targetAppClicked()
    signal actionClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text {
        x: -1; y: 7; width: 78; height: 16
        text: "When I say:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 82; y: 2; width: 211; height: 26; radius: 6
        color: root.fieldFill; border.color: root.fieldBorder; border.width: 1
        TextInput {
            id: phraseInput
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; clip: true
        }
    }

    Text {
        x: -1; y: 41; width: 78; height: 16
        text: "While using:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 83; y: 37; width: 209; height: 24; radius: 6; color: root.btnFill
        Text { x: 12; y: 0; height: 24; text: root.targetApp; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk; verticalAlignment: Text.AlignVCenter }
        Canvas {
            id: appChev
            x: parent.width - 18; y: 4; width: 12; height: 16
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.btnInk; ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 6.2); ctx.lineTo(6.0, 3.2); ctx.lineTo(9.0, 6.2)
                ctx.moveTo(3.0, 9.8); ctx.lineTo(6.0, 12.8); ctx.lineTo(9.0, 9.8)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { appChev.requestPaint() } }
        }
        MouseArea { anchors.fill: parent; onClicked: root.targetAppClicked() }
    }

    Text {
        x: -1; y: 75; width: 78; height: 16
        text: "Perform:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 83; y: 71; width: 209; height: 24; radius: 6; color: root.btnFill
        Text { x: 12; y: 0; height: 24; text: root.actionName; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk; verticalAlignment: Text.AlignVCenter }
        Canvas {
            id: actChev
            x: parent.width - 18; y: 4; width: 12; height: 16
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.btnInk; ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 6.2); ctx.lineTo(6.0, 3.2); ctx.lineTo(9.0, 6.2)
                ctx.moveTo(3.0, 9.8); ctx.lineTo(6.0, 12.8); ctx.lineTo(9.0, 9.8)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { actChev.requestPaint() } }
        }
        MouseArea { anchors.fill: parent; onClicked: root.actionClicked() }
    }
}
