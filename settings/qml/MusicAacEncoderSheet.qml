// macOS 27.3 Golden Gate Music AAC Encoder configuration dialog (AACEncoderConfig.nib, 452x275).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 452
    implicitHeight: 275

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var bitRates: ["128 kbps", "160 kbps", "192 kbps", "256 kbps", "320 kbps"]
    property int bitRateIndex: 0
    property var sampleRates: ["Auto", "44.100 kHz", "48.000 kHz"]
    property int sampleRateIndex: 0
    property var channelOptions: ["Mono", "Stereo", "Auto"]
    property int channelIndex: 0
    property bool useVbr: true
    property bool useHe: true
    property bool optimizeVoice: true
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
        width: 452; height: 24

        Text {
            x: 20; width: 149.5
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 175; y: 0; width: 121; height: 24; radius: 6
            color: root.dark ? "#303030" : "#e3e3e3"

            Text {
                x: 12; width: parent.width - 30
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: parent.parent.items[parent.parent.currentIndex] || ""
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.isDark ? "#e0e0e0" : "#242424"
                renderType: Text.NativeRendering
            }

            Canvas {
                id: chev
                x: parent.width - 19; y: 4; width: 13; height: 16
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#e0e0e0" : "#242424"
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

    component CheckRow: Item {
        property string label: ""
        property bool checked: true
        signal toggled()
        x: 172; width: 270; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: parent.checked
                ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                : (root.dark ? "#343434" : "#dedede")

            Canvas {
                id: chk
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    PopupRow { y: 19; label: "Stereo Bit Rate:"; items: root.bitRates; currentIndex: root.bitRateIndex; onPicked: function(i) { root.bitRateIndex = i } }
    PopupRow { y: 58; label: "Sample Rate:"; items: root.sampleRates; currentIndex: root.sampleRateIndex; onPicked: function(i) { root.sampleRateIndex = i } }
    PopupRow { y: 99; label: "Channels:"; items: root.channelOptions; currentIndex: root.channelIndex; onPicked: function(i) { root.channelIndex = i } }

    CheckRow { y: 137; label: "Use Variable Bit Rate Encoding (VBR)"; checked: root.useVbr; onToggled: root.useVbr = !root.useVbr }
    CheckRow { y: 167; label: "Use High Efficiency Encoding (HE)"; checked: root.useHe; onToggled: root.useHe = !root.useHe }
    CheckRow { y: 195; label: "Optimize for voice"; checked: root.optimizeVoice; onToggled: root.optimizeVoice = !root.optimizeVoice }

    // Default Settings
    Rectangle {
        x: 20; y: 238; width: 121.5; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Default Settings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.bitRateIndex = 0; root.sampleRateIndex = 0; root.channelIndex = 0
                root.useVbr = true; root.useHe = true; root.optimizeVoice = true
                root.defaultsClicked()
            }
        }
    }

    // Cancel
    Rectangle {
        x: 292; y: 238; width: 66; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // OK
    Rectangle {
        x: 366; y: 238; width: 66; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
