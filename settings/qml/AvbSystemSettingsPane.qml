// macOS 27.3 AVB System Settings pane — pixel-matched to
// AVB Configuration.app/Main.storyboardc/AVBSystemSettings (504x152) in Dark & Light at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 504
    implicitHeight: 152
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool showConnectableEntities: false
    property bool autoMinimizeLatency: false

    signal removeAllSavedConnections()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color headingColor: dark ? "#e5e5e5" : "#262626"
    readonly property color labelColor: dark ? "#e5e5e5" : "#262626"
    readonly property color boxOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color boxOn: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkColor: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 464
        height: 17
        text: "Audio MIDI Setup Network Device Browser Settings"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.headingColor
        verticalAlignment: Text.AlignVCenter
    }

    // Checkbox 1
    Item {
        x: 20
        y: 42
        width: 464
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.showConnectableEntities ? root.boxOn : root.boxOff
            Canvas {
                id: chk1
                anchors.fill: parent
                visible: root.showConnectableEntities
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkColor
                    ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { chk1.requestPaint() }
                    function onShowConnectableEntitiesChanged() { chk1.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0; width: 442; height: 16
            text: "Show connectable entities in Audio MIDI Setup Network Device Browser"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: root.showConnectableEntities = !root.showConnectableEntities }
    }

    // Checkbox 2
    Item {
        x: 20
        y: 64
        width: 464
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.autoMinimizeLatency ? root.boxOn : root.boxOff
            Canvas {
                id: chk2
                anchors.fill: parent
                visible: root.autoMinimizeLatency
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkColor
                    ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { chk2.requestPaint() }
                    function onAutoMinimizeLatencyChanged() { chk2.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0; width: 442; height: 16
            text: "Automatically minimize latency"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: root.autoMinimizeLatency = !root.autoMinimizeLatency }
    }

    Text {
        x: 20
        y: 86
        width: 464
        height: 17
        text: "System Saved State"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.headingColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20
        y: 108
        width: 464
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Remove all saved connections"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.removeAllSavedConnections()
        }
    }
}
