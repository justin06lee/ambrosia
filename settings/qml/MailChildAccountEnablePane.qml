// macOS 26 Mail Child Account Enable pane — pixel-matched to
// Mail_PreferencesWindow_NoEmailChildAccountInformationController-view-335x300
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
    property bool accountEnabled: false
    property bool controlActive: false

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color disabledLabel: dark ? "#5c5c5c" : "#afafaf"
    readonly property color cbFill: dark ? "#343434" : "#dedede"
    readonly property color cbDisFill: dark ? "#292929" : "#e9e9e9"
    readonly property color cbCheckedFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbCheckColor: dark ? "#dddddd" : "#262626"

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
}
