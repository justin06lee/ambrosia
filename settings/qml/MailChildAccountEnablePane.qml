// macOS 27.3 Golden Gate Mail Child Account Enable pane — pixel-matched to
// Mail.app PreferencesWindow.storyboardc NoEmailChildAccountInformationController (335x300)
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 335
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool accountEnabled: true
    property bool controlActive: true
    property bool busy: true
    property string statusText: "Enabling"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color disabledLabel: dark ? "#616060" : "#b8b8b8"
    readonly property color cbFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbDisFill: dark ? "#2f2d2d" : "#f2f2f2"
    readonly property color cbCheckedFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbCheckColor: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Enable this account checkbox (107,20 121x14, disabled by default)
    Item {
        x: 107
        y: 20
        width: 140
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.controlActive
                ? (root.accountEnabled ? root.cbCheckedFill : root.cbFill)
                : root.cbDisFill

            Canvas {
                id: childAccMark
                anchors.fill: parent
                visible: root.controlActive && root.accountEnabled
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbCheckColor
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.7)
                    ctx.lineTo(10.5, 4.3)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { childAccMark.requestPaint() }
                    function onAccountEnabledChanged() { childAccMark.requestPaint() }
                }
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            text: "Enable this account"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.controlActive ? root.labelColor : root.disabledLabel
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.controlActive
            onClicked: root.accountEnabled = !root.accountEnabled
        }
    }

    // 16x16 8-spoke progress spinner (107, 42) + "Enabling" label (129, 43)
    Canvas {
        id: spinCanvas
        visible: root.busy
        x: 107
        y: 42
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var colors = root.dark
                ? ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
                : ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            ctx.lineWidth = 1.8
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = -Math.PI / 2 + i * Math.PI / 4
                ctx.strokeStyle = colors[i]
                ctx.beginPath()
                ctx.moveTo(8.0 + 4.4 * Math.cos(a), 8.0 + 4.4 * Math.sin(a))
                ctx.lineTo(8.0 + 7.1 * Math.cos(a), 8.0 + 7.1 * Math.sin(a))
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { spinCanvas.requestPaint() }
        }
    }

    Text {
        visible: root.busy
        x: 129
        y: 43
        height: 14
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }
}
