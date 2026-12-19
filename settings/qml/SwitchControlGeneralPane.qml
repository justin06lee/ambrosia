// macOS 26 Accessibility Switch Control General tab pane (SwitchControl-General_t0i0-412x331).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 412
    implicitHeight: 331

    property bool isDark: Theme.dark
    property bool enableSwitchControl: false
    property bool hidePanelAfterInactivity: false
    property string inactivitySeconds: ""
    property bool allowPlatformSwitching: false

    signal switchControlToggled(bool enabled)
    signal hidePanelToggled(bool enabled)
    signal platformSwitchingToggled(bool enabled)
    signal panelEditorRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 20
        y: 20.5
        width: 372
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        text: "Switch Control allows the computer to be controlled\nusing one or more switches. These can be mouse, keyboard,\ngamepad buttons or dedicated devices."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }

    component CheckItem: Item {
        id: ci
        property string label: ""
        property bool checked: false
        signal toggled(bool next)
        x: 20
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: ci.checked
                   ? (root.isDark ? "#484848" : "#e2e2e2")
                   : (root.isDark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: cTick
                anchors.fill: parent
                visible: ci.checked
                property bool dk: root.isDark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = dk ? "#efefef" : "#222222"
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0.5
            text: ci.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fbfbfb" : "#000000"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: ci.toggled(!ci.checked)
        }
    }

    CheckItem {
        y: 76
        width: 180
        label: "Enable Switch Control"
        checked: root.enableSwitchControl
        onToggled: function(next) {
            root.enableSwitchControl = next
            root.switchControlToggled(next)
        }
    }

    CheckItem {
        y: 233
        width: 184
        label: "Hide panel after inactivity:"
        checked: root.hidePanelAfterInactivity
        onToggled: function(next) {
            root.hidePanelAfterInactivity = next
            root.hidePanelToggled(next)
        }
    }

    Rectangle {
        x: 208
        y: 228
        width: 62
        height: 26
        radius: 6
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            text: root.inactivitySeconds
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fbfbfb" : "#000000"
            selectByMouse: true
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.inactivitySeconds = text
        }
    }

    Item {
        id: scStepBox
        readonly property bool canDec: {
            var v = parseInt(root.inactivitySeconds || "0", 10)
            return !isNaN(v) && v > 0
        }
        x: 272
        y: 229
        width: 20
        height: 24

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: root.isDark ? "#363636" : "#efefef"
        }

        // Bottom half dims to #2b2b2b/#f7f7f7 when at minimum
        Item {
            visible: !scStepBox.canDec
            x: 0; y: 12; width: 20; height: 12
            clip: true
            Rectangle {
                x: 0; y: -12; width: 20; height: 24; radius: 6
                color: root.isDark ? "#2b2b2b" : "#f7f7f7"
            }
        }

        Rectangle {
            x: 3.5
            y: 11.5
            width: 13
            height: 1
            color: scStepBox.canDec
                   ? (root.isDark ? "#5b5b5b" : "#d5d5d5")
                   : (root.isDark ? "#515151" : "#dddddd")
        }

        Canvas {
            id: scStepChev
            anchors.fill: parent
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = dk ? "#aeaeae" : "#898989"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.2, 7.6); ctx.lineTo(10.0, 4.1); ctx.lineTo(13.8, 7.6)
                ctx.moveTo(6.2, 16.4); ctx.lineTo(10.0, 19.9); ctx.lineTo(13.8, 16.4)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 20; height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var v = parseInt(root.inactivitySeconds || "0", 10)
                root.inactivitySeconds = String(Math.min(999, (isNaN(v) ? 0 : v) + 1))
            }
        }

        MouseArea {
            x: 0; y: 12; width: 20; height: 12
            enabled: scStepBox.canDec
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var v = parseInt(root.inactivitySeconds || "0", 10)
                root.inactivitySeconds = String(Math.max(0, (isNaN(v) ? 0 : v) - 1))
            }
        }
    }

    Text {
        x: 295.5
        y: 233.5
        text: "seconds"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }

    CheckItem {
        y: 261
        width: 340
        label: "Allow platform switching to control your computer"
        checked: root.allowPlatformSwitching
        onToggled: function(next) {
            root.allowPlatformSwitching = next
            root.platformSwitchingToggled(next)
        }
    }

    Rectangle {
        x: 286
        y: 287
        width: 106
        height: 24
        radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Panel Editor..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.panelEditorRequested()
        }
    }
}
