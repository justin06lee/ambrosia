// AudioUnitNetReceivePane.qml — macOS 27 CoreAudio AUNetReceive network audio stream view
// Nib: CoreAudioAUUI.bundle/AUNetReceive-view-338x294 (338x294)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 338
    implicitHeight: 294
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string statusText: ""
    property string senderText: ""
    property var hostsModel: []
    property int selectedIndex: -1

    signal disconnectClicked()
    signal addHostClicked()
    signal removeHostClicked(int index)
    signal selectHostClicked(int index)

    readonly property color labelInk: root.dark ? "#fafafa" : "#060606"
    readonly property color btnInk: root.dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: root.dark ? "#3b3a3a" : "#efefef"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: root.dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color wellOuterBorder: root.dark ? "#3e3e3e" : "#eaeaea"
    readonly property color wellInnerBorder: root.dark ? "#3a3a3a" : "#ededed"
    readonly property color divCol: root.dark ? "#474646" : "#eaeaea"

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

        // 2-ring Retina NSScrollView bezel (outer 0.5pt + inner 0.5pt)
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: 0.5; color: root.wellOuterBorder }
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 0.5; color: root.wellOuterBorder }
        Rectangle { anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 0.5; color: root.wellOuterBorder }
        Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 0.5; color: root.wellOuterBorder }
        Rectangle { x: 0.5; y: 0.5; width: parent.width - 1; height: 0.5; color: root.wellInnerBorder }
        Rectangle { x: 0.5; y: parent.height - 1; width: parent.width - 1; height: 0.5; color: root.wellInnerBorder }
        Rectangle { x: 0.5; y: 0.5; width: 0.5; height: parent.height - 1; color: root.wellInnerBorder }
        Rectangle { x: parent.width - 1; y: 0.5; width: 0.5; height: parent.height - 1; color: root.wellInnerBorder }
    }

    // Small-square + button (21, 248, 23x22)
    Canvas {
        id: addHostCv
        x: 21; y: 248; width: 23; height: 22
        property bool dk: root.dark
        onDkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var rim = dk ? "#676666" : "#b4b4b4"
            var ink = dk ? "#e5e5e5" : "#272727"
            var g = ctx.createLinearGradient(0, 1, 0, 21)
            g.addColorStop(0, dk ? "#4e4d4d" : "#fafafa")
            g.addColorStop(1, dk ? "#474646" : "#f5f5f5")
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
        MouseArea { anchors.fill: parent; onClicked: root.addHostClicked() }
    }

    // Small-square - button (52, 248, 23x22, disabled when selectedIndex < 0)
    Canvas {
        id: remHostCv
        x: 52; y: 248; width: 23; height: 22
        property bool dk: root.dark
        property int sel: root.selectedIndex
        onDkChanged: requestPaint()
        onSelChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var en = sel >= 0
            var rim = en ? (dk ? "#676666" : "#b4b4b4") : (dk ? "#484747" : "#dadada")
            var ink = en ? (dk ? "#e5e5e5" : "#272727") : (dk ? "#6f6e6e" : "#b8b8b8")
            var g = ctx.createLinearGradient(0, 1, 0, 21)
            g.addColorStop(0, en ? (dk ? "#4e4d4d" : "#fafafa") : (dk ? "#3a3939" : "#fcfcfc"))
            g.addColorStop(1, en ? (dk ? "#474646" : "#f5f5f5") : (dk ? "#363535" : "#f9f9f9"))
            ctx.fillStyle = g
            ctx.fillRect(1, 1, 21, 20)
            ctx.strokeStyle = rim; ctx.lineWidth = 1
            ctx.strokeRect(0.5, 0.5, 22, 21)
            ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(6.5, 11.0); ctx.lineTo(16.5, 11.0)
            ctx.stroke()
        }
        MouseArea { anchors.fill: parent; enabled: root.selectedIndex >= 0; onClicked: root.removeHostClicked(root.selectedIndex) }
    }

    Rectangle {
        x: 236; y: 254; width: 81; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Select Host"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.selectHostClicked(root.selectedIndex) }
    }
}
