// macOS 27.3 Golden Gate AVB Audio Configuration header & name section — pixel-matched to
// AACManagementConfigurationInfoViewController-view-793x41 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 793
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool expanded: false
    property string configurationName: ""
    property bool loading: true

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color inputText: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chevColor: dark ? "#808080" : "#9c9c9c"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Disclosure chevron
    Canvas {
        id: discChevron
        x: 0
        y: 0
        width: 13
        height: 13
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = root.chevColor
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            if (root.expanded) {
                ctx.moveTo(3.0, 4.5)
                ctx.lineTo(6.5, 8.2)
                ctx.lineTo(10.0, 4.5)
            } else {
                ctx.moveTo(4.5, 3.0)
                ctx.lineTo(8.2, 6.5)
                ctx.lineTo(4.5, 10.0)
            }
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { discChevron.requestPaint() }
            function onExpandedChanged() { discChevron.requestPaint() }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    Text {
        x: 19
        y: 0
        width: 140
        height: 13
        text: "Configuration: "
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 17
        y: 24
        width: 244
        height: 14
        text: "Configuration Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Configuration Name input (outer 1pt border, y=18..42 clipped at y=41)
    Rectangle {
        x: 266
        y: 19
        width: 502
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.configurationName
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.configurationName = text
        }
    }

    // 8-spoke progress spinner
    Canvas {
        id: spinner
        x: 775
        y: 19
        width: 16
        height: 16
        visible: root.loading
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cx = 8.0, cy = 8.0
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI) / 4.0
                var alpha = 0.20 + 0.55 * (i / 7.0)
                ctx.strokeStyle = root.dark
                    ? "rgba(210,210,210," + alpha.toFixed(2) + ")"
                    : "rgba(90,90,90," + alpha.toFixed(2) + ")"
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.4, cy + Math.sin(a) * 3.4)
                ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { spinner.requestPaint() }
        }
    }
}
