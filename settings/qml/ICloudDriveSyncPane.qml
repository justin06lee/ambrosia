// ICloudDriveSyncPane.qml — iCloud Drive sync status and options pane
// Nib: AOSUI.framework/AOSUICloudDriveViewController-view-480x228 (480x228)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 228
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool enabled: true
    property bool syncing: true

    signal toggleDrive()
    signal optionsClicked()
    signal doneClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color labelBold: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color labelText: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color spinInk: dark ? "#686767" : "#c8c8c8"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 44; y: 26
        text: "iCloud Drive:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelBold
    }
    Text {
        x: 135; y: 26
        text: root.enabled ? "On" : "Off"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelBold
    }

    Rectangle {
        x: 373; y: 20; width: 80; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: root.enabled ? "Turn Off" : "Turn On"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.enabled = !root.enabled
                root.toggleDrive()
            }
        }
    }

    Text {
        x: 44; y: 50; width: 334
        wrapMode: Text.WordWrap
        text: "Keep your files in sync with iCloud. Access and share them on all your devices and on icloud.com"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelText
    }

    Text {
        x: 44; y: 105
        text: "Apps Syncing to iCloud Drive"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelBold
    }
    Text {
        x: 44; y: 132
        text: "Apps that store documents and data in iCloud."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelText
    }

    Rectangle {
        x: 370; y: 102; width: 83; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Options..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.optionsClicked()
        }
    }

    Canvas {
        id: icloudSpin
        x: 232; y: 106; width: 16; height: 16
        visible: root.syncing
        Connections {
            target: root
            function onDarkChanged() { icloudSpin.requestPaint() }
        }
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.save()
            ctx.translate(8, 8)
            ctx.strokeStyle = root.spinInk
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            for (let i = 0; i < 8; i++) {
                ctx.save()
                ctx.rotate(i * Math.PI / 4)
                ctx.beginPath()
                ctx.moveTo(0, -3.5)
                ctx.lineTo(0, -6.8)
                ctx.stroke()
                ctx.restore()
            }
            ctx.restore()
        }
    }

    Rectangle {
        x: 397; y: 184; width: 56; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
