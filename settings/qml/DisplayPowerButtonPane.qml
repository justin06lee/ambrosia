// macOS 27.3 Apple Display Power Button pane — pixel-matched to
// ExtendedPowerModePanel-win-597x214 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 597
    implicitHeight: 214
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property int selectedAction: -1 // 0 = toggle display, 1 = sleep/wake, 2 = nothing

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color radioLabelColor: dark ? "#e3e3e3" : "#343434"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color radioOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color radioOnFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color radioDotColor: dark ? "#e7e7e7" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 25
        y: 33
        width: 133
        height: 16
        text: "Display Power Button"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
        renderType: Text.QtRendering
    }

    // Section divider rule (161,45.5 373x1)
    Rectangle {
        x: 161
        y: 45.5
        width: 373
        height: 1
        color: root.sepColor
    }

    Text {
        x: 37
        y: 57
        width: 230
        height: 14
        text: "Pressing the display's power button:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
        renderType: Text.QtRendering
    }

    component PowerRadio: Item {
        property int actionValue: 0
        property string label: ""
        x: 37
        width: 360
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: root.selectedAction === parent.actionValue ? root.radioOnFill : root.radioOffFill

            Rectangle {
                visible: root.selectedAction === parent.parent.actionValue
                x: 5.5
                y: 5.5
                width: 5
                height: 5
                radius: 2.5
                color: root.radioDotColor
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioLabelColor
            verticalAlignment: Text.AlignVCenter
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.selectedAction = parent.actionValue
        }
    }

    PowerRadio {
        y: 80
        actionValue: 0
        label: "Turns the display on and off"
    }

    PowerRadio {
        y: 100
        actionValue: 1
        label: "Puts the computer to sleep or wakes it"
    }

    PowerRadio {
        y: 120
        actionValue: 2
        label: "Does nothing"
    }
}
