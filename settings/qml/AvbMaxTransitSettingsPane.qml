// AvbMaxTransitSettingsPane.qml — macOS 27.3 AVB Tune Max Transit Settings view
// Nib: AVB Configuration.app/AACTuneMaxTransitSettingsViewController.nib (532x192)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 532
    implicitHeight: 192
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool sameSettingsForAll: false
    property var streamsModel: []
    property int selectedIndex: -1

    readonly property color ctrlInk: dark ? "#dedddd" : "#272727"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"

    // Checkbox: "Use the same settings for all streams"
    Rectangle {
        x: 0; y: 0; width: 16; height: 16; radius: 4.5
        color: root.sameSettingsForAll ? root.cbOnFill : root.cbOffFill
        Canvas {
            id: sameChk
            anchors.fill: parent
            visible: root.sameSettingsForAll
            property bool dk: root.dark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.checkInk
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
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
