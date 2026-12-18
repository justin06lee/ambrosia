// AssistiveControlTypingPane.qml — macOS 26 Accessibility Assistive Control Typing options pane
// Nib: AccessibilitySettingsExtension.appex/UAPAssistiveControlTypingViewController-view-370x170 (370x170)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 370
    implicitHeight: 170
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool autoSpaces: false
    property bool autoCapitalize: false
    signal keyboardSettingsClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"

    component TypingCheck: Item {
        id: tc
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: tc.checked ? root.cbOnFill : root.cbOffFill
            Canvas {
                id: tcCv
                anchors.fill: parent
                visible: tc.checked
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.ctrlInk
                    ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                    ctx.stroke()
                }
                Connections { target: Theme; function onDarkChanged() { tcCv.requestPaint() } }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: tc.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: tc.toggled() }
    }

    TypingCheck {
        x: 0; y: 0; width: 262
        label: "Insert and remove spaces automatically"
        checked: root.autoSpaces
        onToggled: root.autoSpaces = !root.autoSpaces
    }
    TypingCheck {
        x: 0; y: 22; width: 232
        label: "Capitalize sentences automatically"
        checked: root.autoCapitalize
        onToggled: root.autoCapitalize = !root.autoCapitalize
    }

    Text {
        x: 0; y: 110; width: 370
        text: "Additional typing features, such as automatic correction and text substitutions, can be enabled in Keyboard settings:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }

    Rectangle {
        x: 112.5; y: 146; width: 145.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Keyboard Settings…"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.keyboardSettingsClicked() }
    }
}
