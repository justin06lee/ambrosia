// AvbMaxTransitSettingsPane.qml — macOS 26 AVB Tune Max Transit Settings view
// Nib: AVB Audio Configuration.app/AACTuneMaxTransitSettingsViewController-view-532x192 (532x192)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 532
    implicitHeight: 192
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool sameSettingsForAll: false
    property var streamsModel: []
    property int selectedIndex: -1

    readonly property color ctrlInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"

    // Checkbox: "Use the same settings for all streams"
    Rectangle {
        x: 0; y: 0; width: 16; height: 16; radius: 4.5
        color: root.sameSettingsForAll ? root.cbOnFill : root.cbOffFill
        Canvas {
            id: sameChk
            anchors.fill: parent
            visible: root.sameSettingsForAll
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { sameChk.requestPaint() } }
        }
    }
    Text {
        x: 22; y: 0; height: 16
        text: "Use the same settings for all streams"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 0; y: 0; width: 260; height: 18
        onClicked: { root.sameSettingsForAll = !root.sameSettingsForAll; sameChk.requestPaint() }
    }

    // Stream transit table well
    Rectangle {
        x: 0; y: 24; width: 532; height: 168
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.streamsModel
            delegate: Rectangle {
                width: ListView.view.width
                height: 24
                color: index === root.selectedIndex ? (Theme.dark ? "#2c5aa0" : "#0063e1") : "transparent"
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.ctrlInk
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }
}
