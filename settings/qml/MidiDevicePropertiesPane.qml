// macOS 27.3 Golden Gate Audio MIDI Setup MIDI Device Inspector Properties tab pane (MIDIDeviceInspector.nib 521x266).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 521
    implicitHeight: 266

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var transmitChannels: [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false]
    property bool transmitBeatClock: false
    property bool transmitTimeCode: false
    property var receiveChannels: [false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false]
    property bool receiveBeatClock: false
    property bool receiveTimeCode: false
    property bool generalMidi: false
    property bool midiMachineControl: false
    property string sysExId: ""

    signal channelToggled(string direction, int channel, bool active)
    signal featureChanged(string key, var value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component CardCheck: Item {
        id: cc
        property string label: ""
        property bool checked: false
        signal toggled(bool next)
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 3.5
            color: cc.checked
                   ? (root.dark ? "#4e4e4e" : "#dbdbdb")
                   : (root.dark ? "#444444" : "#e5e5e5")

            Canvas {
                id: ccTick
                anchors.fill: parent
                visible: cc.checked
                property bool dk: root.isDark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18
            y: 0
            text: cc.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: cc.toggled(!cc.checked)
        }
    }

    component ChannelStrip: Rectangle {
        id: strip
        property string direction: "tx"
        property var states: []
        signal toggled(int ch)
        readonly property var divXs: [20.5, 42.5, 64.5, 86.5, 108.5, 130.5, 152.0, 174.0, 196.5, 223.0, 248.0, 274.0, 300.5, 327.0, 353.5]
        width: 380
        height: 16
        radius: 4
        color: root.dark ? "#3f3f3f" : "#e9e9e9"

        Repeater {
            model: 16
            Item {
                required property int index
                readonly property real segX: index === 0 ? 0 : strip.divXs[index - 1]
                readonly property real segW: (index === 15 ? 380 : strip.divXs[index]) - segX
                x: segX
                y: 0
                width: segW
                height: 16

                Rectangle {
                    visible: !!strip.states[index]
                    anchors.fill: parent
                    radius: (index === 0 || index === 15) ? 4 : 0
                    color: Theme.accent.bg
                }

                Text {
                    anchors.centerIn: parent
                    text: String(index + 1)
                    font.family: Theme.uiFont
                    font.pixelSize: 10
                    font.variableAxes: ({ opsz: 10 })
                    color: strip.states[index] ? "#ffffff" : (root.isDark ? "#e0e0e0" : "#242424")
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: strip.toggled(index)
                }
            }
        }

        Repeater {
            model: strip.divXs
            Rectangle {
                required property real modelData
                x: modelData
                y: 3
                width: 1
                height: 10
                color: root.dark ? "#6a6868" : "#aeaeae"
            }
        }
    }

    // Transmits section
    Text {
        x: 31
        y: 0.5
        text: "Transmits"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20; y: 12; width: 481; height: 70; radius: 10
        color: root.dark ? "#282828" : "#f9f9f9"

        Text {
            x: 12; y: 13; width: 57
            horizontalAlignment: Text.AlignRight
            lineHeightMode: Text.FixedHeight; lineHeight: 14
            text: "Channels\n(max 16)"
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        ChannelStrip {
            x: 81; y: 11
            direction: "tx"
            states: root.transmitChannels
            onToggled: function(ch) {
                var a = root.transmitChannels.slice()
                a[ch] = !a[ch]
                root.transmitChannels = a
                root.channelToggled("tx", ch + 1, a[ch])
            }
        }

        CardCheck {
            x: 81; y: 39; width: 102
            label: "MIDI Beat Clock"
            checked: root.transmitBeatClock
            onToggled: function(v) { root.transmitBeatClock = v; root.featureChanged("transmitBeatClock", v) }
        }

        CardCheck {
            x: 187; y: 39; width: 112
            label: "MIDI Time Code"
            checked: root.transmitTimeCode
            onToggled: function(v) { root.transmitTimeCode = v; root.featureChanged("transmitTimeCode", v) }
        }
    }

    // Receives section
    Text {
        x: 31
        y: 90.5
        text: "Receives"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20; y: 102; width: 481; height: 73; radius: 10
        color: root.dark ? "#282828" : "#f9f9f9"

        Text {
            x: 12; y: 12; width: 57
            horizontalAlignment: Text.AlignRight
            lineHeightMode: Text.FixedHeight; lineHeight: 14
            text: "Channels\n(max 16)"
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        ChannelStrip {
            x: 81; y: 10
            direction: "rx"
            states: root.receiveChannels
            onToggled: function(ch) {
                var a = root.receiveChannels.slice()
                a[ch] = !a[ch]
                root.receiveChannels = a
                root.channelToggled("rx", ch + 1, a[ch])
            }
        }

        CardCheck {
            x: 81; y: 38; width: 102
            label: "MIDI Beat Clock"
            checked: root.receiveBeatClock
            onToggled: function(v) { root.receiveBeatClock = v; root.featureChanged("receiveBeatClock", v) }
        }

        CardCheck {
            x: 187; y: 38; width: 112
            label: "MIDI Time Code"
            checked: root.receiveTimeCode
            onToggled: function(v) { root.receiveTimeCode = v; root.featureChanged("receiveTimeCode", v) }
        }
    }

    // Features section
    Text {
        x: 31
        y: 183.5
        text: "Features"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20; y: 195; width: 481; height: 59; radius: 10
        color: root.dark ? "#282828" : "#f9f9f9"

        CardCheck {
            x: 52; y: 10; width: 110
            label: "General MIDI"
            checked: root.generalMidi
            onToggled: function(v) { root.generalMidi = v; root.featureChanged("generalMidi", v) }
        }

        CardCheck {
            x: 52; y: 26; width: 140
            label: "MIDI Machine Control"
            checked: root.midiMachineControl
            onToggled: function(v) { root.midiMachineControl = v; root.featureChanged("midiMachineControl", v) }
        }

        Text {
            x: 225
            y: 30
            width: 110
            horizontalAlignment: Text.AlignRight
            text: "System Exclusive ID:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 341
            y: 24
            width: 63
            height: 24
            radius: 6
            color: root.dark ? "#171717" : "#ffffff"
            border.width: 1
            border.color: root.dark ? "#3a3a3a" : "#e0e0e0"

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.sysExId
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.isDark ? "#fbfbfb" : "#050505"
                selectByMouse: true
                clip: true
                renderType: Text.NativeRendering
                onTextEdited: {
                    root.sysExId = text
                    root.featureChanged("sysExId", text)
                }
            }
        }
    }
}
