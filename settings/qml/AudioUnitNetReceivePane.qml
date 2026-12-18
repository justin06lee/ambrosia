// AudioUnitNetReceivePane.qml — macOS 26 CoreAudio AUNetReceive network audio stream view
// Nib: CoreAudioAUUI.bundle/AUNetReceive-view-338x294 (338x294)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 338
    implicitHeight: 294
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string statusText: ""
    property string senderText: ""
    property var hostsModel: []
    property int selectedIndex: -1

    signal disconnectClicked()
    signal addHostClicked()
    signal removeHostClicked(int index)
    signal selectHostClicked(int index)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: Theme.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color divCol: Theme.dark ? "#393939" : "#dddddd"

    Text {
        x: 18; y: 23; width: 45; height: 14
        text: "Status:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 67; y: 24; width: 165; height: 14
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 238.5; y: 21; width: 79.5; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Disconnect"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.disconnectClicked() }
    }

    Text {
        x: 18; y: 47; width: 45; height: 14
        text: "Sender:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 67; y: 47; width: 251; height: 14
        text: root.senderText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle { x: 12; y: 72.5; width: 314; height: 1; color: root.divCol }

    Text {
        x: 21; y: 82; width: 120; height: 14
        text: "Directory"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // 16pt alternating-row host directory well (20, 107, 298x135)
    Rectangle {
        x: 20; y: 107; width: 298; height: 135
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1
        clip: true

        Item {
            x: 1; y: 1; width: 296; height: 133
            clip: true
            Repeater {
                model: 9
                Rectangle {
                    x: 0; y: index * 16; width: 296; height: 16
                    color: (index % 2 === 1) ? root.wellAlt : root.wellFill
                }
            }
        }
    }

    // Small-square + button (21, 248, 23x22)
    Canvas {
        id: addHostCv
        x: 21; y: 248; width: 23; height: 22
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var rim = Theme.dark ? "#565656" : "#b4b4b4"
            var ink = Theme.dark ? "#dddddd" : "#272727"
            var g = ctx.createLinearGradient(0, 1, 0, 21)
            g.addColorStop(0, Theme.dark ? "#404040" : "#fafafa")
            g.addColorStop(1, Theme.dark ? "#393939" : "#f5f5f5")
            ctx.fillStyle = g
            ctx.fillRect(1, 1, 21, 20)
            ctx.strokeStyle = rim; ctx.lineWidth = 1
            ctx.strokeRect(0.5, 0.5, 22, 21)
            ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(6.5, 11.0); ctx.lineTo(16.5, 11.0)
            ctx.moveTo(11.5, 6.0); ctx.lineTo(11.5, 16.0)
            ctx.stroke()
        }
        Connections { target: Theme; function onDarkChanged() { addHostCv.requestPaint() } }
        MouseArea { anchors.fill: parent; onClicked: root.addHostClicked() }
    }

    // Small-square - button (52, 248, 23x22, disabled when selectedIndex < 0)
    Canvas {
        id: remHostCv
        x: 52; y: 248; width: 23; height: 22
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var en = root.selectedIndex >= 0
            var rim = en ? (Theme.dark ? "#565656" : "#b4b4b4") : (Theme.dark ? "#3a3a3a" : "#d8d8d8")
            var ink = en ? (Theme.dark ? "#dddddd" : "#272727") : (Theme.dark ? "#666666" : "#b8b8b8")
            var g = ctx.createLinearGradient(0, 1, 0, 21)
            g.addColorStop(0, en ? (Theme.dark ? "#404040" : "#fafafa") : (Theme.dark ? "#2f2f2f" : "#f8f8f8"))
            g.addColorStop(1, en ? (Theme.dark ? "#393939" : "#f5f5f5") : (Theme.dark ? "#2c2c2c" : "#f7f7f7"))
            ctx.fillStyle = g
            ctx.fillRect(1, 1, 21, 20)
            ctx.strokeStyle = rim; ctx.lineWidth = 1
            ctx.strokeRect(0.5, 0.5, 22, 21)
            ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(6.5, 11.0); ctx.lineTo(16.5, 11.0)
            ctx.stroke()
        }
        Connections { target: Theme; function onDarkChanged() { remHostCv.requestPaint() } }
        Connections { target: root; function onSelectedIndexChanged() { remHostCv.requestPaint() } }
        MouseArea { anchors.fill: parent; enabled: root.selectedIndex >= 0; onClicked: root.removeHostClicked(root.selectedIndex) }
    }

    Rectangle {
        x: 236; y: 254; width: 81; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Select Host"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.selectHostClicked(root.selectedIndex) }
    }
}
