import QtQuick
import Ambrosia

// Feedback Assistant Preferences pane (FBAPreferencesController, 505x150).
// Pixel-matched against macOS 27.3 Feedback Assistant.app (FBAPreferencesController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 505
    implicitHeight: 150
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool mostRecentAtTop: false

    signal languageSettingsClicked()
    signal resetWarningsClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#222222"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkGlyph: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"

    Text {
        x: 86
        y: 20.5
        width: 138
        horizontalAlignment: Text.AlignRight
        text: "Preferred Language:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 233
        y: 16
        width: 197.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Change in System Settings\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.languageSettingsClicked() }
    }

    Text {
        x: 86
        y: 49.5
        width: 138
        horizontalAlignment: Text.AlignRight
        text: "Viewing feedback:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Item {
        x: 233
        y: 49
        width: 198
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.mostRecentAtTop ? root.checkActiveFill : root.checkFill
            Text {
                visible: root.mostRecentAtTop
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: "Show most recent at the top"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.mostRecentAtTop = !root.mostRecentAtTop }
    }

    Rectangle {
        x: 12
        y: 84.5
        width: 481
        height: 1
        color: root.sepColor
    }

    Text {
        x: 86
        y: 110.5
        width: 138
        horizontalAlignment: Text.AlignRight
        text: "Reset dialog warnings:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 233
        y: 106
        width: 117
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Reset warnings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.resetWarningsClicked() }
    }
}
