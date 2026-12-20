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
    readonly property color labelColor: dark ? "#e5e5e5" : "#242424"
    readonly property color disabledLabel: dark ? "#686767" : "#b5b5b5"
    readonly property color cbFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbDisFill: dark ? "#302f2f" : "#f5f5f5"
    readonly property color cbCheckedFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color cbCheckColor: dark ? "#e7e7e7" : "#2c2c2c"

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
            ctx.clearRect(0, 0, width, height)
            var colors = root.dark
                ? ["#6d6c6c", "#2f2d2d", "#363434", "#3d3b3b", "#454444", "#4d4b4b", "#565454", "#656464"]
                : ["#c5c5c5", "#f5f5f5", "#f0f0f0", "#eaeaea", "#e3e3e3", "#dcdcdc", "#d5d5d5", "#cdcdcd"]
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
