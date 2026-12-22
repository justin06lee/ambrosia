import QtQuick
import Ambrosia

// macOS 27.3 DictationServices.framework SOActionsPopoverView.nib (290x160):
// Voice Control contextual actions popover with heading, borderless action list well, and footer hint.
Item {
    id: root
    implicitWidth: 290
    implicitHeight: 160

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "<<DO NOT LOCALIZE>>" : "Available Actions"
    property string footerText: matchNib ? "<<DO NOT LOCALIZE>>" : "Speak an action name"
    property var actions: []

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color textSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 250
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
    }

    // Borderless actions list well (x=20, y=44, w=250, h=74)
    Rectangle {
        x: 20
        y: 44
        width: 250
        height: 74
        color: root.listBg
        clip: true

        Column {
            anchors.fill: parent
            Repeater {
                model: root.actions
                Text {
                    width: 240
                    height: 20
                    leftPadding: 8
                    verticalAlignment: Text.AlignVCenter
                    text: modelData
                    color: root.textPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }
        }
    }

    Text {
        x: 20
        y: 126
        width: 250
        text: root.footerText
        color: root.textSecondary
        font.family: Theme.uiFont
        font.pixelSize: 11
        elide: Text.ElideRight
    }
}
