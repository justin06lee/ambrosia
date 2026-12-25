// macOS 27.3 Music PCM/WAV/AIFF Encoder configuration dialog (PCMEncoderConfig-win-384x186).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 384
    implicitHeight: 186

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var sampleRates: ["Auto", "44.100 kHz", "48.000 kHz"]
    property int sampleRateIndex: 0
    property var sampleSizes: ["Auto", "8-bit", "16-bit"]
    property int sampleSizeIndex: 0
    property var channelOptions: ["Auto", "Mono", "Stereo"]
    property int channelIndex: 0
    signal defaultsClicked()
    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    component PopupRow: Item {
        property string label: ""
        property var items: []
        property int currentIndex: 0
        signal picked(int idx)
        width: 384; height: 24

        Text {
            x: 20; width: 149.5
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 176; y: 0; width: 118.5; height: 24; radius: 6
            color: root.dark ? "#303030" : "#e3e3e3"

            Text {
                x: 12; width: parent.width - 30
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: parent.parent.items[parent.parent.currentIndex] || ""
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#e0e0e0" : "#242424"
                renderType: Text.NativeRendering
            }

            Canvas {
                id: chev
                x: parent.width - 19; y: 4; width: 13; height: 16
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                    ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: parent.parent.picked((parent.parent.currentIndex + 1) % parent.parent.items.length)
            }
        }
    }

    PopupRow { y: 20; label: "Sample Rate:"; items: root.sampleRates; currentIndex: root.sampleRateIndex; onPicked: function(i) { root.sampleRateIndex = i } }
    PopupRow { y: 60; label: "Sample Size:"; items: root.sampleSizes; currentIndex: root.sampleSizeIndex; onPicked: function(i) { root.sampleSizeIndex = i } }
    PopupRow { y: 101; label: "Channels:"; items: root.channelOptions; currentIndex: root.channelIndex; onPicked: function(i) { root.channelIndex = i } }

    Rectangle {
        x: 20; y: 144; width: 121.5; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Default Settings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.sampleRateIndex = 0; root.sampleSizeIndex = 0; root.channelIndex = 0
                root.defaultsClicked()
            }
        }
    }

    Rectangle {
        x: 224; y: 144; width: 66; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 298; y: 144; width: 66; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
