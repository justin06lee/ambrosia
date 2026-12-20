// macOS 27 Audio MIDI Setup General preferences tab pane (MainMenu-General_t0i0-455x142).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 455
    implicitHeight: 142

    property bool isDark: Theme.dark
    property int launchMode: 0 // 0 = reopen last session, 1 = specific windows
    property bool openAudioDevices: true
    property bool openMidiStudio: false
    property bool openNetworkBrowser: false

    signal launchModeSelected(int mode)
    signal windowOptionToggled(string option, bool checked)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 20.5
        width: 172
        horizontalAlignment: Text.AlignRight
        text: "When application launches:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }

    component RadioOption: Item {
        id: ro
        property string label: ""
        property bool checked: false
        signal selected()
        x: 199
        width: 240
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: ro.checked
                   ? (root.isDark ? "#4c4b4b" : "#e2e2e2")
                   : (root.isDark ? "#403f3f" : "#ebebeb")

            Rectangle {
                visible: ro.checked
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.isDark ? "#e7e7e7" : "#2c2c2c"
            }
        }

        Text {
            x: 22
            y: 0.5
            text: ro.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fbfbfb" : "#000000"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: ro.selected()
        }
    }

    RadioOption {
        y: 20
        label: "Reopen windows from last session"
        checked: root.launchMode === 0
        onSelected: {
            root.launchMode = 0
            root.launchModeSelected(0)
        }
    }

    RadioOption {
        y: 38
        label: "Open only specific windows"
        checked: root.launchMode === 1
        onSelected: {
            root.launchMode = 1
            root.launchModeSelected(1)
        }
    }

    component SubCheck: Item {
        id: sc
        property string label: ""
        property bool checked: false
        property bool active: root.launchMode === 1
        signal toggled(bool next)
        x: 230
        width: 200
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: sc.active
                   ? (sc.checked ? (root.isDark ? "#4c4b4b" : "#e2e2e2") : (root.isDark ? "#403f3f" : "#ebebeb"))
                   : (sc.checked ? (root.isDark ? "#3a3939" : "#f0f0f0") : (root.isDark ? "#343232" : "#f5f5f5"))

            Canvas {
                id: tickC
                anchors.fill: parent
                visible: sc.checked
                property bool dk: root.isDark
                property bool act: sc.active
                onDkChanged: requestPaint()
                onActChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = act
                        ? (dk ? "#efefef" : "#222222")
                        : (dk ? "#888888" : "#c0c0c0")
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
            text: sc.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: sc.active
                   ? (root.isDark ? "#fbfbfb" : "#000000")
                   : (root.isDark ? "#636363" : "#c9c9c9")
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: sc.active
            cursorShape: Qt.PointingHandCursor
            onClicked: sc.toggled(!sc.checked)
        }
    }

    SubCheck {
        y: 62
        label: "Audio Devices"
        checked: root.openAudioDevices
        onToggled: function(next) {
            root.openAudioDevices = next
            root.windowOptionToggled("audioDevices", next)
        }
    }

    SubCheck {
        y: 84
        label: "MIDI Studio"
        checked: root.openMidiStudio
        onToggled: function(next) {
            root.openMidiStudio = next
            root.windowOptionToggled("midiStudio", next)
        }
    }

    SubCheck {
        y: 106
        label: "Network Device Browser"
        checked: root.openNetworkBrowser
        onToggled: function(next) {
            root.openNetworkBrowser = next
            root.windowOptionToggled("networkBrowser", next)
        }
    }
}
