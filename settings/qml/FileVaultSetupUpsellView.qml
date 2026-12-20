// macOS 27.3 Setup Assistant FileVault Disk Encryption upsell pane — pixel-matched to
// iCloudEnableFDEUpsellView.nib (630×230) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 630
    implicitHeight: 230
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool optionEnabled: false
    property bool enableFileVault: false

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cbFill: optionEnabled
        ? (enableFileVault ? (dark ? "#0a84ff" : "#007aff") : (dark ? "#403f3f" : "#ebebeb"))
        : (dark ? "#343232" : "#f5f5f5")
    readonly property color cbLabelColor: optionEnabled
        ? (dark ? "#e5e5e5" : "#222222")
        : (dark ? "#666666" : "#c9c9c9")

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Item {
        x: 175
        y: 58
        width: 230
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.cbFill

            Canvas {
                id: fdeCheck
                anchors.fill: parent
                visible: root.enableFileVault
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 5.0)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onEnableFileVaultChanged() { fdeCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 206
            height: 16
            text: "Turn on FileVault disk encryption"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.cbLabelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.optionEnabled
            onClicked: root.enableFileVault = !root.enableFileVault
        }
    }
}
