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
    property bool optionEnabled: true
    property bool enableFileVault: true
    property bool allowAppleAccountUnlock: true
    property string recoveryNote: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color headingColor: dark ? "#fbfbfb" : "#050505"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color cbTickColor: dark ? "#e3e2e2" : "#212121"
    readonly property color cbDisTickColor: dark ? "#616060" : "#b6b6b6"
    readonly property color cbLabelColor: dark ? "#e0e0e0" : "#242424"
    readonly property color cbDisLabelColor: dark ? "#616060" : "#b6b6b6"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 20
        width: root.width
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "Would you like to use FileVault to encrypt the disk on your Mac?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.headingColor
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
            color: !root.optionEnabled ? root.cbDisFill : (root.enableFileVault ? root.cbOnFill : root.cbOffFill)

            Canvas {
                id: fdeCheck
                anchors.fill: parent
                visible: root.enableFileVault
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.optionEnabled ? root.cbTickColor : root.cbDisTickColor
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
                    function onDarkChanged() { fdeCheck.requestPaint() }
                    function onOptionEnabledChanged() { fdeCheck.requestPaint() }
                    function onEnableFileVaultChanged() { fdeCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 208
            height: 16
            text: "Turn on FileVault disk encryption"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.optionEnabled ? root.cbLabelColor : root.cbDisLabelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.optionEnabled
            onClicked: root.enableFileVault = !root.enableFileVault
        }
    }

    Item {
        x: 175
        y: 80
        width: 286
        height: 16
        readonly property bool rowEnabled: root.optionEnabled && root.enableFileVault

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: !parent.rowEnabled ? root.cbDisFill : (root.allowAppleAccountUnlock ? root.cbOnFill : root.cbOffFill)

            Canvas {
                id: icloudCheck
                anchors.fill: parent
                visible: root.allowAppleAccountUnlock
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = (root.optionEnabled && root.enableFileVault) ? root.cbTickColor : root.cbDisTickColor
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
                    function onDarkChanged() { icloudCheck.requestPaint() }
                    function onOptionEnabledChanged() { icloudCheck.requestPaint() }
                    function onEnableFileVaultChanged() { icloudCheck.requestPaint() }
                    function onAllowAppleAccountUnlockChanged() { icloudCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 264
            height: 16
            text: "Allow my Apple Account to unlock my disk"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: parent.rowEnabled ? root.cbLabelColor : root.cbDisLabelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: parent.rowEnabled
            onClicked: root.allowAppleAccountUnlock = !root.allowAppleAccountUnlock
        }
    }

    Text {
        visible: root.recoveryNote.length > 0
        x: 40
        y: 168
        width: root.width - 80
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.recoveryNote
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.headingColor
    }
}
