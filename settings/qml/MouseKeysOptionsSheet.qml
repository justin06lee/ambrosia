// macOS 27.3 Golden Gate Accessibility Mouse Keys Options sheet — pixel-matched to
// AccessibilitySettingsExtension PointerControl.nib (416x223) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 416
    implicitHeight: 223
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool hostedInSheet: false
    property bool optionFiveTimesEnabled: true
    property bool ignoreTrackpadEnabled: true
    property bool optionFiveTimes: true
    property bool ignoreBuiltInTrackpad: true
    property real initialDelay: 0.5
    property real maximumSpeed: 0.6667

    signal cancelled()
    signal accepted()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Checkbox 1: Press the Option key five times to toggle Mouse Keys
    Item {
        x: 20
        y: 20
        width: 370
        height: 16
        enabled: root.optionFiveTimesEnabled
        opacity: enabled ? 1.0 : 0.45

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 5
            color: root.optionFiveTimes
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: chk1Canvas
                anchors.fill: parent
                visible: root.optionFiveTimes
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.1)
                    ctx.lineTo(12.1, 4.9)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { chk1Canvas.requestPaint() }
                    function onOptionFiveTimesChanged() { chk1Canvas.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "Press the Option key five times to toggle Mouse Keys"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.optionFiveTimes = !root.optionFiveTimes
        }
    }

    // Checkbox 2: Ignore built-in trackpad when Mouse Keys is on
    Item {
        x: 20
        y: 44
        width: 370
        height: 16
        enabled: root.ignoreTrackpadEnabled
        opacity: enabled ? 1.0 : 0.45

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 5
            color: root.ignoreBuiltInTrackpad
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: chk2Canvas
                anchors.fill: parent
                visible: root.ignoreBuiltInTrackpad
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.1)
                    ctx.lineTo(12.1, 4.9)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { chk2Canvas.requestPaint() }
                    function onIgnoreBuiltInTrackpadChanged() { chk2Canvas.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "Ignore built-in trackpad when Mouse Keys is on"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.ignoreBuiltInTrackpad = !root.ignoreBuiltInTrackpad
        }
    }

    // Initial Delay slider
    Text {
        x: 51
        y: 78.5
        text: "Initial Delay:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Item {
        x: 130.5
        y: 78
        width: 254
        height: 18

        Rectangle {
            x: 0
            y: 5
            width: parent.width
            height: 6
            radius: 3
            color: root.dark ? "#393838" : "#e6e6e6"
        }

        Rectangle {
            x: 0
            y: 5
            width: Math.round(root.initialDelay * (parent.width - 19)) + 9.5
            height: 6
            radius: 3
            color: root.dark ? "#565454" : "#c5c5c5"
        }

        Repeater {
            model: 5
            delegate: Rectangle {
                required property int index
                x: 9.25 + index * (234.5 / 4.0)
                y: 14.5
                width: 1.5
                height: 1.5
                radius: 0.75
                color: root.dark ? "#5b5a5a" : "#bdbdbd"
            }
        }

        Rectangle {
            x: Math.round(root.initialDelay * (parent.width - width))
            y: 0
            width: 19
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            objectName: "mouseKeysDelaySlider"
            anchors.fill: parent
            onPressed: function(m) { root.initialDelay = Math.max(0, Math.min(1, (m.x - 9.5) / (width - 19))) }
            onPositionChanged: function(m) {
                if (pressed) root.initialDelay = Math.max(0, Math.min(1, (m.x - 9.5) / (width - 19)))
            }
        }
    }

    Text {
        x: 124
        y: 96.5
        text: "Short"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 363.5
        y: 96.5
        text: "Long"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Maximum Speed slider
    Text {
        x: 20
        y: 127.5
        text: "Maximum Speed:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Item {
        x: 130.5
        y: 127
        width: 254
        height: 18

        Rectangle {
            x: 0
            y: 5
            width: parent.width
            height: 6
            radius: 3
            color: root.dark ? "#393838" : "#e6e6e6"
        }

        Rectangle {
            x: 0
            y: 5
            width: Math.round(root.maximumSpeed * (parent.width - 19)) + 9.5
            height: 6
            radius: 3
            color: root.dark ? "#565454" : "#c5c5c5"
        }

        Repeater {
            model: 16
            delegate: Rectangle {
                required property int index
                x: 9.25 + index * (234.5 / 15.0)
                y: 14.5
                width: 1.5
                height: 1.5
                radius: 0.75
                color: root.dark ? "#5b5a5a" : "#bdbdbd"
            }
        }

        Rectangle {
            x: Math.round(root.maximumSpeed * (parent.width - width))
            y: 0
            width: 19
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            objectName: "mouseKeysSpeedSlider"
            anchors.fill: parent
            onPressed: function(m) { root.maximumSpeed = Math.max(0, Math.min(1, (m.x - 9.5) / (width - 19))) }
            onPositionChanged: function(m) {
                if (pressed) root.maximumSpeed = Math.max(0, Math.min(1, (m.x - 9.5) / (width - 19)))
            }
        }
    }

    Text {
        x: 126
        y: 145.5
        text: "Slow"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 365.5
        y: 145.5
        text: "Fast"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Cancel & OK buttons
    Rectangle {
        x: 252
        y: 179
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? (root.dark ? "#444242" : "#dadada") : (root.dark ? "#3b3a3a" : "#efefef")
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: cancelMa
            objectName: "mouseKeysCancelBtn"
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 330
        y: 179
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? (root.dark ? "#444242" : "#dadada") : (root.dark ? "#3b3a3a" : "#efefef")
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: okMa
            objectName: "mouseKeysOkBtn"
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
